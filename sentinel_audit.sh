#!/usr/bin/env bash
#
# Project Sentinel / Synexis Field Observatory — Infrastructure Audit
#
# SENTINEL WORKFLOW RULE: run at the START and END of every major
# workflow milestone. Catches idle resources, region drift, missing
# tables, and ingest jobs that have silently stopped running.
#
# Usage:
#   bash sentinel_audit.sh                       # audits all three projects
#   bash sentinel_audit.sh synexis-project-sentinel
#   bash sentinel_audit.sh synexis-sfo
#   AUDIT_LABEL=block2_M4_open bash sentinel_audit.sh   # names the log
#
# Optional: export BILLING_EXPORT_TABLE=project.dataset.table to include
# month-to-date cost. Configure the export at
# Billing > Billing export > BigQuery export.
#
# Revision history:
#   2026-09-05  Scheduler region corrected us-east1 -> multi-region scan.
#               BQ table paths corrected to *_central1 datasets.
#               Added bucket and dataset location checks.
#               Added multi-project support and stale-job detection.
#               Added findings summary.
#   2026-09-06  Artifact Registry location fixed. The API returns no
#               top-level `location` field, so v1 printed blanks and the
#               off-region check silently passed. Location is now parsed
#               from the resource name path segment.
#               Added in-progress execution detection so a running job
#               is not reported as FAILED.
#               ENABLED schedulers now raise a finding, since an enabled
#               schedule firing into a failing job is the failure mode
#               that went unseen for two months.

#   2026-10-17  Cost section rewritten. Reports gross, credits and net
#               separately, since the status document records net and
#               the previous query reported gross. Added a top-SKU
#               breakdown so GEONET archive storage is visible as its
#               own line. Billing export table compiled in as a default.
#               Stopped discarding stderr on query failure.
#
#   2026-11-30  v1.2.
#               gcloud prompts disabled inside the script, so a run no
#               longer hangs on an invisible prompt at synexis-foremark.
#               Every run writes its own timestamped log to audits/ next
#               to this script. Set AUDIT_LABEL to name the run, for
#               example AUDIT_LABEL=block2_M4_open.
#               Projects without the Compute Engine API are reported as
#               "API not enabled" instead of "(unable to list)".
#               Cloud Run services that keep minimum instances running,
#               which bill continuously, are named individually.
#               Artifact Registry location is read from the JSON resource
#               name; repositories whose location still cannot be read
#               are reported as one finding per project instead of one
#               per repository.
#
#   2026-11-30  v1.3.
#               v1.2 read minimum instances from each service's current
#               settings and reported none, while billing showed a
#               continuous Min Instance charge. The cause was an old
#               revision of fusion-orchestrator carrying the tag mvp-fix:
#               a tagged revision keeps its minimum instances running at
#               zero traffic, and neither the service settings nor the
#               latest revision show it. Two checks now close the gap.
#               Every tagged revision is listed with its traffic share and
#               minimum instances, and a tagged revision with minimum
#               instances above zero is a finding. Independently, the
#               billing export is queried for Min Instance charges by
#               resource over the last 3 days, which catches the charge
#               however it is configured. Billing lags by about a day, so
#               a charge stopped today still appears for up to 3 days.

set -uo pipefail

# v1.2: never wait on an interactive gcloud prompt.
export CLOUDSDK_CORE_DISABLE_PROMPTS=1

# v1.2: every run logs itself. The log sits in audits/ beside this
# script, named by label and UTC start time, and receives everything the
# terminal shows.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUDIT_LABEL="${AUDIT_LABEL:-run}"
AUDIT_LABEL="$(printf '%s' "$AUDIT_LABEL" | tr -c 'A-Za-z0-9_.-' '_')"
LOG_DIR="$SCRIPT_DIR/audits"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/audit_${AUDIT_LABEL}_$(date -u +%Y%m%dT%H%M%SZ).log"
exec > >(tee -a "$LOG_FILE") 2>&1

EXPECTED_LOCATION="us-central1"
SCHEDULER_REGIONS=(us-central1 us-east1 us-east4)
STALE_DAYS=7

# AUDIT_PATCH_FOUR_DEFECTS
# synexis-foremark was absent from this list while appearing in the cost
# section, which queries the billing export across all projects. Its
# spend was visible and its infrastructure was never checked.
PROJECTS=("$@")
if [ ${#PROJECTS[@]} -eq 0 ]; then
  PROJECTS=(synexis-project-sentinel synexis-sfo synexis-foremark)
fi

declare -A CRITICAL_TABLES
# Three tables share the name hac_features_daily across three datasets.
# The canonical H5 table is in sentinel_features_central1: one row per
# fault zone per day, ~37k rows, built by build_hac_features_daily.py.
# This audit previously registered the sentinel_analysis_central1 table,
# which is per-submission wide format and is NOT what H5 depends on, so
# it reported OK against a table the analysis does not use.
CRITICAL_TABLES[synexis-project-sentinel]="sentinel_features_central1.hac_features_daily sentinel_analysis_central1.epoch_results_pathB sentinel_analysis_central1.precog_match_candidates"
CRITICAL_TABLES[synexis-sfo]=""
CRITICAL_TABLES[synexis-foremark]=""

FINDINGS=()

note()  { FINDINGS+=("$1"); }
head1() { printf '\n===============================================\n %s\n===============================================\n' "$1"; }
head2() { printf '\n--- %s ---\n' "$1"; }

lower() { tr '[:upper:]' '[:lower:]'; }

epoch_of() {
  date -u -d "$1" +%s 2>/dev/null || true
}

printf '===============================================\n'
printf ' SENTINEL INFRASTRUCTURE AUDIT\n'
printf ' %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf ' Projects: %s\n' "${PROJECTS[*]}"
printf ' Expected location: %s\n' "$EXPECTED_LOCATION"
printf '===============================================\n'

for P in "${PROJECTS[@]}"; do

  head1 "PROJECT: $P"

  # v1.2: a project without the Compute Engine API has no VMs or disks
  # to check. Saying "(unable to list)" there reads like a failure.
  COMPUTE_ON=$(gcloud services list --enabled --project="$P" \
    --filter="config.name=compute.googleapis.com" \
    --format="value(config.name)" 2>/dev/null)

  if [ -z "$COMPUTE_ON" ]; then
    head2 "Compute VMs and persistent disks"
    echo "  Compute Engine API not enabled in this project; no VMs or disks to check."
  else

  # ---------------------------------------------------------------
  head2 "Compute VMs (idle cost risk)"
  gcloud compute instances list --project="$P" \
    --format="table(name,zone,machineType.basename(),status)" 2>/dev/null \
    || echo "  (unable to list)"

  # A TERMINATED instance is not an idle cost risk, and reporting it as
  # one trains the reader to ignore the finding. Running and stopped are
  # counted separately. Stopped instances still hold their disks, which
  # do cost, so they get their own quieter finding.
  VM_RUNNING=$(gcloud compute instances list --project="$P" \
    --filter="status=RUNNING" --format="value(name)" 2>/dev/null | wc -l)
  VM_TOTAL=$(gcloud compute instances list --project="$P" \
    --format="value(name)" 2>/dev/null | wc -l)
  VM_STOPPED=$(( VM_TOTAL - VM_RUNNING ))
  [ "$VM_RUNNING" -gt 0 ] && \
    note "$P: $VM_RUNNING compute VM(s) RUNNING, confirm each is needed"
  [ "$VM_STOPPED" -gt 0 ] && \
    note "$P: $VM_STOPPED compute VM(s) stopped, not an idle cost risk; their persistent disks are retained and still billed"

  # ---------------------------------------------------------------
  head2 "Persistent disks (orphan risk)"
  gcloud compute disks list --project="$P" \
    --format="table(name,zone,sizeGb,status,users.basename())" 2>/dev/null \
    || echo "  (unable to list)"

  ORPHANS=$(gcloud compute disks list --project="$P" \
    --filter="-users:*" --format="value(name)" 2>/dev/null | wc -l)
  [ "$ORPHANS" -gt 0 ] && note "$P: $ORPHANS orphaned disk(s) with no attached instance"

  fi  # end Compute Engine API check

  # ---------------------------------------------------------------
  head2 "Cloud SQL instances"
  gcloud sql instances list --project="$P" 2>/dev/null || echo "  (none)"

  SQL_COUNT=$(gcloud sql instances list --project="$P" \
    --format="value(name)" 2>/dev/null | wc -l)
  [ "$SQL_COUNT" -gt 0 ] && note "$P: $SQL_COUNT Cloud SQL instance(s) present — these bill continuously"

  # ---------------------------------------------------------------
  head2 "Cloud Run services (all regions)"
  gcloud run services list --project="$P" 2>/dev/null || echo "  (none)"

  OFF_REGION_SVC=$(gcloud run services list --project="$P" \
    --format="value(metadata.labels['cloud.googleapis.com/location'])" 2>/dev/null \
    | lower | grep -v "^${EXPECTED_LOCATION}$" | grep -c . || true)
  [ "${OFF_REGION_SVC:-0}" -gt 0 ] && \
    note "$P: $OFF_REGION_SVC Cloud Run service(s) outside $EXPECTED_LOCATION"

  # v1.2: a service with minimum instances above zero bills whether or
  # not it receives traffic. The billing export showed this charge with
  # no way to tell which service caused it. Both the revision-level and
  # the service-level annotation are read.
  head2 "Cloud Run services keeping minimum instances (bill continuously)"
  MIN_FOUND=0
  while IFS='|' read -r SNAME SLOC SMIN_REV SMIN_SVC; do
    [ -z "${SNAME:-}" ] && continue
    SMIN="${SMIN_REV:-}"
    [ -z "$SMIN" ] && SMIN="${SMIN_SVC:-}"
    case "$SMIN" in ''|*[!0-9]*) continue ;; esac
    if [ "$SMIN" -gt 0 ]; then
      MIN_FOUND=$((MIN_FOUND + 1))
      echo "  $SNAME ($SLOC): min instances = $SMIN"
    fi
  done < <(gcloud run services list --project="$P" \
      --format="value[separator='|'](metadata.name,metadata.labels['cloud.googleapis.com/location'],spec.template.metadata.annotations['autoscaling.knative.dev/minScale'],metadata.annotations['run.googleapis.com/minScale'])" \
      2>/dev/null)
  if [ "$MIN_FOUND" -eq 0 ]; then
    echo "  (none)"
  else
    note "$P: $MIN_FOUND Cloud Run service(s) keep minimum instances running and bill continuously; see list above"
  fi

  # v1.3: tagged revisions. A tag gives a revision its own URL, and Cloud
  # Run keeps that revision's minimum instances running even at 0 percent
  # traffic. This is how fusion-orchestrator billed for 14 months.
  head2 "Cloud Run tagged revisions (a tag keeps a revision's minimum instances running)"
  TAG_FOUND=0
  while IFS=$'\t' read -r SNAME SLOC; do
    [ -z "${SNAME:-}" ] && continue
    [ -z "${SLOC:-}" ] && continue
    TRAFFIC=$(gcloud run services describe "$SNAME" --region="$SLOC" --project="$P" \
        --format=json 2>/dev/null | python3 -c "import sys,json
try:
    d=json.load(sys.stdin)
except Exception:
    d={}
for t in ((d.get('status') or {}).get('traffic') or []):
    if t.get('tag'):
        print('|'.join([str(t.get('tag','')), str(t.get('revisionName','') or ''), str(t.get('percent',0) or 0)]))" 2>/dev/null)
    [ -z "$TRAFFIC" ] && continue
    while IFS='|' read -r TTAG TREV TPCT; do
      [ -z "${TTAG:-}" ] && continue
      TAG_FOUND=$((TAG_FOUND + 1))
      if [ -z "${TREV:-}" ]; then
        echo "  $SNAME ($SLOC): tag '$TTAG' -> latest revision, traffic ${TPCT}%"
        continue
      fi
      TMIN=$(gcloud run revisions describe "$TREV" --region="$SLOC" --project="$P" \
          --format="value(metadata.annotations['autoscaling.knative.dev/minScale'])" 2>/dev/null)
      case "${TMIN:-}" in ''|*[!0-9]*) TMIN=0 ;; esac
      echo "  $SNAME ($SLOC): tag '$TTAG' -> $TREV, traffic ${TPCT}%, min instances $TMIN"
      if [ "$TMIN" -gt 0 ]; then
        note "$P: service $SNAME tag '$TTAG' keeps revision $TREV running (min instances $TMIN, traffic ${TPCT}%); this bills continuously"
      fi
    done <<< "$TRAFFIC"
  done < <(gcloud run services list --project="$P" \
      --format="value(metadata.name,metadata.labels['cloud.googleapis.com/location'])" \
      2>/dev/null)
  [ "$TAG_FOUND" -eq 0 ] && echo "  (none)"

  # ---------------------------------------------------------------
  head2 "Cloud Run jobs (all regions)"
  gcloud run jobs list --project="$P" 2>/dev/null || echo "  (none)"

  # ---------------------------------------------------------------
  head2 "Cloud Run job execution health"
  NOW=$(date -u +%s)
  JOBS_SEEN=0
  while IFS=$'\t' read -r JNAME JLOC; do
    [ -z "${JNAME:-}" ] && continue
    JOBS_SEEN=$((JOBS_SEEN + 1))
    if [ -z "${JLOC:-}" ]; then
      echo "  $JNAME: region unresolved, execution health NOT VERIFIED"
      note "$P: could not resolve region for job $JNAME — execution health unverified"
      continue
    fi

    EXEC=$(gcloud run jobs executions list --job="$JNAME" \
      --region="$JLOC" --project="$P" --limit=1 \
      --format="value(metadata.name,status.succeededCount,status.runningCount,metadata.creationTimestamp)" \
      2>/dev/null)

    if [ -z "$EXEC" ]; then
      echo "  $JNAME ($JLOC): NEVER RUN"
      note "$P: job $JNAME has never been executed"
      continue
    fi

    EXNAME=$(echo "$EXEC" | cut -f1)
    SUCCEEDED=$(echo "$EXEC" | cut -f2)
    RUNNING=$(echo "$EXEC" | cut -f3)
    CREATED=$(echo "$EXEC" | cut -f4)

    if [ -n "${RUNNING:-}" ] && [ "${RUNNING:-0}" -gt 0 ] 2>/dev/null; then
      echo "  $JNAME ($JLOC): execution $EXNAME currently RUNNING"
      continue
    fi

    if [ -z "${SUCCEEDED:-}" ] || [ "${SUCCEEDED:-0}" -eq 0 ] 2>/dev/null; then
      echo "  $JNAME ($JLOC): latest execution $EXNAME has 0 successful tasks — FAILED"
      note "$P: job $JNAME latest execution failed (0 succeeded)"
      continue
    fi

    CREATED_EPOCH=$(epoch_of "$CREATED")
    if [ -n "$CREATED_EPOCH" ]; then
      AGE_DAYS=$(( (NOW - CREATED_EPOCH) / 86400 ))
      if [ "$AGE_DAYS" -gt "$STALE_DAYS" ]; then
        echo "  $JNAME ($JLOC): last successful run ${AGE_DAYS}d ago — STALE"
        note "$P: job $JNAME last ran ${AGE_DAYS} days ago (threshold ${STALE_DAYS}d)"
      else
        echo "  $JNAME ($JLOC): OK, last run ${AGE_DAYS}d ago"
      fi
    else
      echo "  $JNAME ($JLOC): OK, timestamp unparsed"
    fi
  done < <(gcloud run jobs list --project="$P" \
      --format="value(metadata.name,metadata.labels['cloud.googleapis.com/location'])" \
      2>/dev/null)

  [ "$JOBS_SEEN" -eq 0 ] && echo "  (no Cloud Run jobs)"

  # ---------------------------------------------------------------
  head2 "Cloud Scheduler jobs (scanning ${SCHEDULER_REGIONS[*]})"
  SCHED_TOTAL=0
  for R in "${SCHEDULER_REGIONS[@]}"; do
    OUT=$(gcloud scheduler jobs list --project="$P" --location="$R" \
      --format="value(name.basename(),state,schedule)" 2>/dev/null)
    if [ -n "$OUT" ]; then
      echo "  [$R]"
      echo "$OUT" | sed 's/^/    /'
      COUNT=$(echo "$OUT" | grep -c .)
      SCHED_TOTAL=$((SCHED_TOTAL + COUNT))
      ENABLED_CT=$(echo "$OUT" | grep -c "ENABLED" || true)
      [ "${ENABLED_CT:-0}" -gt 0 ] && \
        note "$P: $ENABLED_CT ENABLED scheduler(s) in $R — confirm their target jobs are succeeding"
    fi
  done
  [ "$SCHED_TOTAL" -eq 0 ] && echo "  (none found in scanned regions)"

  # ---------------------------------------------------------------
  head2 "GCS buckets and locations"
  while IFS=$'\t' read -r BNAME BLOC; do
    [ -z "${BNAME:-}" ] && continue
    BLOC_LC=$(echo "$BLOC" | lower)
    if [ "$BLOC_LC" != "$EXPECTED_LOCATION" ]; then
      echo "  $BNAME  [$BLOC]  <-- OFF-REGION"
      note "$P: bucket $BNAME is in $BLOC, expected $EXPECTED_LOCATION"
    else
      echo "  $BNAME  [$BLOC]"
    fi
  done < <(gcloud storage buckets list --project="$P" \
      --format="value(name,location)" 2>/dev/null)

  # ---------------------------------------------------------------
  head2 "BigQuery datasets and locations"
  DATASETS=$(bq ls --project_id="$P" --format=json 2>/dev/null \
    | python3 -c "import sys,json
try:
    d=json.load(sys.stdin)
except Exception:
    d=[]
for x in d:
    print(x['datasetReference']['datasetId'])" 2>/dev/null)

  if [ -z "$DATASETS" ]; then
    echo "  (none)"
  else
    for D in $DATASETS; do
      DLOC=$(bq show --project_id="$P" --format=json "$D" 2>/dev/null \
        | python3 -c "import sys,json
try:
    print(json.load(sys.stdin).get('location',''))
except Exception:
    print('')" 2>/dev/null | lower)
      if [ "$DLOC" != "$EXPECTED_LOCATION" ]; then
        echo "  $D  [${DLOC:-unknown}]  <-- OFF-REGION"
        note "$P: dataset $D is in ${DLOC:-unknown}, expected $EXPECTED_LOCATION"
      else
        echo "  $D  [$DLOC]"
      fi
    done
  fi

  # ---------------------------------------------------------------
  # Artifact Registry.
  # The list API returns no top-level `location` field. The resource
  # name is projects/<P>/locations/<LOC>/repositories/<REPO>, so the
  # location is parsed from path segment 4.
  head2 "Artifact Registry"
  AR_FOUND=0
  AR_UNDET=0
  # The previous version took the location from path segment 4 of the
  # resource name. This gcloud version returns the bare repository id in
  # `name`, and `cut -d/ -f4` on a string with no slash returns the whole
  # string, so the location became the repository name, nothing ever
  # equalled us-central1, and 15 of 32 findings per run were false.
  #
  # The location is now requested explicitly. If gcloud does not supply
  # it and the name carries no path, the location is reported as
  # undetermined rather than guessed. An audit that cannot tell must say
  # so, not assert.
  #
  # An explicit non-whitespace separator is required. Tab is IFS
  # whitespace, so bash collapses a run of tabs and an empty field
  # disappears, shifting every later field left. sizeBytes is empty for
  # several repositories here, which would silently move the location
  # into the size column and lose it.
  # v1.2: the JSON output carries the full resource name, from which
  # the location is read. The value() formats remain as fallbacks.
  AR_RAW=$(gcloud artifacts repositories list --project="$P" --format=json \
      2>/dev/null | python3 -c "import sys,json,re
try:
    d=json.load(sys.stdin)
except Exception:
    d=[]
for r in d:
    n=r.get('name','')
    m=re.search(r'/locations/([^/]+)/',n)
    print('|'.join([n, str(r.get('format','')), str(r.get('sizeBytes','') or ''), m.group(1) if m else '']))" 2>/dev/null)
  if [ -z "$AR_RAW" ]; then
    AR_RAW=$(gcloud artifacts repositories list --project="$P" \
        --format="value[separator='|'](name,format,sizeBytes,location)" \
        2>/dev/null)
  fi
  if [ -z "$AR_RAW" ]; then
    AR_RAW=$(gcloud artifacts repositories list --project="$P" \
        --format="value[separator='|'](name,format,sizeBytes)" 2>/dev/null)
  fi
  while IFS='|' read -r ARNAME ARFMT ARSIZE ARLOCRAW; do
    [ -z "${ARNAME:-}" ] && continue
    AR_FOUND=1
    ARREPO=$(echo "$ARNAME" | awk -F/ '{print $NF}')
    if [ -n "${ARLOCRAW:-}" ]; then
      ARLOC=$(printf '%s' "$ARLOCRAW" | lower)
    elif printf '%s' "$ARNAME" | grep -q '/locations/'; then
      ARLOC=$(printf '%s' "$ARNAME" \
        | sed -n 's#.*/locations/\([^/]*\)/.*#\1#p' | lower)
    else
      ARLOC=""
    fi
    case "${ARSIZE:-}" in
      ''|*[!0-9]*) ARMB="?" ;;
      *)           ARMB=$(( ARSIZE / 1048576 )) ;;
    esac
    if [ -z "$ARLOC" ]; then
      printf '  %-34s %-8s %8s MB  [location undetermined]\n' "$ARREPO" "$ARFMT" "$ARMB"
      AR_UNDET=$((AR_UNDET + 1))
    elif [ "$ARLOC" != "$EXPECTED_LOCATION" ]; then
      printf '  %-34s %-8s %8s MB  [%s]  <-- OFF-REGION\n' "$ARREPO" "$ARFMT" "$ARMB" "$ARLOC"
      note "$P: Artifact Registry repo $ARREPO is in $ARLOC (${ARMB} MB), expected $EXPECTED_LOCATION"
    else
      printf '  %-34s %-8s %8s MB  [%s]\n' "$ARREPO" "$ARFMT" "$ARMB" "$ARLOC"
    fi
  done <<< "$AR_RAW"
  [ "$AR_FOUND" -eq 0 ] && echo "  (none)"
  [ "$AR_UNDET" -gt 0 ] && \
    note "$P: $AR_UNDET Artifact Registry repo(s) with location undetermined by this gcloud version; NOT treated as off-region"

  # ---------------------------------------------------------------
  head2 "Critical BigQuery tables"
  TABLES="${CRITICAL_TABLES[$P]:-}"
  if [ -z "$TABLES" ]; then
    echo "  (none registered for this project)"
  else
    for T in $TABLES; do
      if bq show --project_id="$P" --quiet "${P}:${T}" >/dev/null 2>&1; then
        echo "  OK:      $T"
      else
        echo "  MISSING: $T"
        note "$P: critical table $T not found"
      fi
    done
  fi

done

head1 "MONTH-TO-DATE COST"

# Detailed resource-level billing export. Override by exporting
# BILLING_EXPORT_TABLE before running.
BILLING_EXPORT_TABLE="${BILLING_EXPORT_TABLE:-synexis-project-sentinel.billing_export.gcp_billing_export_resource_v1_0162C4_FBB0D6_60AA7B}"

if [ -n "$BILLING_EXPORT_TABLE" ]; then
  echo "  Source: $BILLING_EXPORT_TABLE"
  echo ""

  # Credits are stored as negative amounts, so net = gross + credits.
  # Every figure in INFRASTRUCTURE_STATUS is net. Both are shown so the
  # number can be reconciled against the console either way.
  COST_SQL="
    SELECT
      project.id AS project,
      ROUND(SUM(cost), 2) AS gross_usd,
      ROUND(SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)), 2)
        AS credits_usd,
      ROUND(SUM(cost)
            + SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)), 2)
        AS net_usd
    FROM \`${BILLING_EXPORT_TABLE}\`
    WHERE DATE(usage_start_time) >= DATE_TRUNC(CURRENT_DATE(), MONTH)
    GROUP BY project
    ORDER BY net_usd DESC
  "

  if ! COST_OUT=$(bq query --nouse_legacy_sql --format=pretty "$COST_SQL" 2>&1); then
    echo "  Cost query failed:"
    echo "$COST_OUT" | sed 's/^/    /'
    note "billing export query failed; cost not verified this run"
  else
    echo "$COST_OUT" | sed 's/^/  /'
  fi

  echo ""
  head2 "Top SKUs month to date (net)"

  # Detailed export was chosen so GEONET archive storage is visible as its
  # own SKU rather than folded into a Cloud Storage total. This reads it.
  # HAVING net_usd > 0 was dropping every credited SKU, because free-tier
  # credits land as negative net. The listed SKUs summed to $12.16 against
  # a project net of $3.90 and could not be reconciled. Gross, credits and
  # net are now all reported, ordered by absolute net so credited rows are
  # visible, with no HAVING filter.
  SKU_SQL="
    SELECT
      project.id AS project,
      service.description AS service,
      sku.description AS sku,
      ROUND(SUM(cost), 2) AS gross_usd,
      ROUND(SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)), 2)
        AS credits_usd,
      ROUND(SUM(cost)
            + SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)), 2)
        AS net_usd
    FROM \`${BILLING_EXPORT_TABLE}\`
    WHERE DATE(usage_start_time) >= DATE_TRUNC(CURRENT_DATE(), MONTH)
    GROUP BY project, service, sku
    ORDER BY ABS(net_usd) DESC
    LIMIT 15
  "

  if ! SKU_OUT=$(bq query --nouse_legacy_sql --format=pretty "$SKU_SQL" 2>&1); then
    echo "  SKU query failed:"
    echo "$SKU_OUT" | sed 's/^/    /'
  else
    echo "$SKU_OUT" | sed 's/^/  /'
  fi

  # The table above is a top-N subset and will not sum to the project
  # totals. This prints the all-SKU figures so the subset can be checked
  # against them instead of being mistaken for the whole.
  RECON_SQL="
    SELECT
      COUNT(*) AS sku_rows,
      ROUND(SUM(gross), 2) AS all_sku_gross_usd,
      ROUND(SUM(cred), 2)  AS all_sku_credits_usd,
      ROUND(SUM(gross) + SUM(cred), 2) AS all_sku_net_usd
    FROM (
      SELECT
        SUM(cost) AS gross,
        SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)) AS cred
      FROM \`${BILLING_EXPORT_TABLE}\`
      WHERE DATE(usage_start_time) >= DATE_TRUNC(CURRENT_DATE(), MONTH)
      GROUP BY project.id, service.description, sku.description
    )
  "
  if RECON_OUT=$(bq query --nouse_legacy_sql --format=pretty "$RECON_SQL" 2>&1); then
    echo ""
    echo "  All SKUs, month to date, for reconciliation against the "\
         "project table above:"
    echo "$RECON_OUT" | sed 's/^/  /'
  fi

  # v1.3: minimum-instance charges by resource, read from billing. This
  # does not depend on where or how the setting is configured.
  echo ""
  head2 "Minimum-instance charges by resource, last 3 days (billing lags about a day)"
  MIN_SQL="
    SELECT
      project.id AS project,
      resource.name AS resource,
      location.region AS region,
      ROUND(SUM(cost), 3) AS gross_usd
    FROM \`${BILLING_EXPORT_TABLE}\`
    WHERE sku.description LIKE 'Services Min Instance%'
      AND DATE(usage_start_time) >= DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY)
    GROUP BY project, resource, region
    HAVING SUM(cost) > 0
    ORDER BY project, resource
  "
  if MIN_OUT=$(bq query --nouse_legacy_sql --format=csv "$MIN_SQL" 2>&1); then
    MIN_ROWS=$(echo "$MIN_OUT" | tail -n +2 | grep -c . || true)
    if [ "${MIN_ROWS:-0}" -eq 0 ]; then
      echo "  (none)"
    else
      echo "$MIN_OUT" | tail -n +2 | while IFS=',' read -r MP MR MREG MG; do
        echo "  $MP / $MR ($MREG): \$$MG gross"
      done
      while IFS=',' read -r MP MR MREG MG; do
        [ -z "${MR:-}" ] && continue
        note "$MP: billing shows Min Instance charges for $MR ($MREG), \$$MG gross over the last 3 days"
      done < <(echo "$MIN_OUT" | tail -n +2)
    fi
  else
    echo "  Min-instance billing query failed:"
    echo "$MIN_OUT" | sed 's/^/    /'
    note "min-instance billing query failed; continuous charges not verified this run"
  fi

  echo ""
  echo "  Note: the export captures forward only from 2026-09-25 and does"
  echo "  not backfill. Months before that are incomplete by construction."
else
  echo "  BILLING_EXPORT_TABLE not set and no default compiled in."
  echo "  Read MTD cost from the console: Billing > Reports,"
  echo "  Group by = Project, Time range = Current month."
fi

# -----------------------------------------------------------------
head1 "FINDINGS SUMMARY"
if [ ${#FINDINGS[@]} -eq 0 ]; then
  echo "  No findings. All checks clean."
else
  printf '  %d finding(s):\n\n' "${#FINDINGS[@]}"
  for F in "${FINDINGS[@]}"; do
    echo "  - $F"
  done
fi

printf '\n=== END AUDIT %s ===\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf 'Log written to: %s\n' "$LOG_FILE"
