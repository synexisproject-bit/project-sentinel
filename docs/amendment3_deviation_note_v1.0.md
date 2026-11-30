# Project Sentinel HAC Stream: Amendment #3 Protocol Deviation Note

Version 1.0 · Filed 2026-11-29 · Joseph Tulloss, The Synexis Project

## Purpose

This note records where the Amendment #3 stratified analysis, run 2026-04-19 to 2026-04-21, departed from the analysis plan pre-registered in Amendment #3, and states the resulting classification of its findings. It follows a review of the pre-registration, the results document, the completion note and the git history. It changes no prior document; those remain as filed.

Commit hashes below are current. Hashes cited in documents written before 2026-07-05 are mapped in `history_rewrite_hash_map_2026-07-05.md`.

## Records reviewed

| Record | Commit | Committed (UTC) |
|---|---|---|
| Amendment #3 pre-registration, `Sentinel_PreReg_Amendment3_HAC_v1.docx` (SHA-256 `be040fb30c36c1d55cdefb2929ca36e524b1c3812435f86a5c715fed6cddcb80`) | `5109838` | 2026-04-14 04:48 |
| Stratified analysis scripts | `3b570d6` | 2026-04-20 05:15 |
| Stratified analysis results (results document on OSF: osf.io/f2xw6) | `f604856` | 2026-04-21 04:46 |
| Amendment #3 Completion Note (SHA-256 `138e261506ee9a35554e2648d670f7909804bade2437f04b18b7cbb316494828`) | `e226566` | 2026-04-25 02:53 |
| Amendment #4 pipeline correction (eligibility definition) | `d175a4d` | 2026-04-25 04:22 |
| Amendment #5 pipeline correction (within-source normalization) | `af46ffc` | 2026-04-28 04:00 |

## Deviations from the pre-registered plan

1. **Primary outcome.** Section 5.1 specifies the primary outcome as the mean `hac_count_zscore` over the pre-event window [−5, −1] days, one-tailed permutation test, Bonferroni-corrected across the hazard types tested. The results document reports single-day tests at days −1, −3, −5 and −7 and does not report the window mean. The flood day −1 result (z = 2.94, p = 0.006) is therefore a day-level result. Section 5.4 states that day-level results are reported individually and interpreted in the context of the pre-specified window summaries.

2. **Secondary outcomes.** Sections 5.2 and 5.4 specify `high_urgency`, `high_emotion` and related measures as exploratory secondary outcomes, evaluated over windows [−3, −1], [−5, −1] and [−7, −1], and not subject to family-wise correction. The results document tests them at single days and describes flood `high_urgency` (day −1) and landslide `high_emotion` (days −5 and −1) as Bonferroni significant.

3. **Sequencing.** Section 6 states that the stratified analysis would not be run until six infrastructure items were complete, including the `geographic_reference` enrichment field and the geocoding utility. The analysis ran 2026-04-19 to 2026-04-21. The Completion Note records `geographic_reference` as completed 2026-04-24. The spatial correspondence analysis (Sections 4 and 5.3) has not been run.

4. **Subsequent pipeline corrections.** Amendments #4 and #5 corrected the eligibility definition and the normalization method used by the HAC pipeline. The stratified results have not been recomputed under those corrections, so it is not established whether they hold.

Consistent with the plan: the avalanche stratum had no qualifying events and fell below the Section 3.3 minimum of 50, so five strata were tested and the Bonferroni threshold of α = 0.05 / 5 = 0.01 matches Section 5.1 ("the number of hazard types tested").

## Classification

All findings of the 2026-04-21 run are classified as **exploratory**. The results document's description of the flood and landslide results as Bonferroni-significant pre-registered findings is superseded by this note. The null results for the earthquake, tsunami and volcanic strata are reported as observed and carry the same caveats.

## Confounds identified in the project's own records

- Seasonal co-occurrence of flood and landslide events with dream content (results document, Section 3.3). The sensitivity test has not been run.
- Retrospective reporting inflation in the dream corpus, documented in the Amendment #6 Path B completion note. The results document notes that the flood signal is driven primarily by Reddit records.

## Next step

A protocol-conformant re-run is planned. It will use the Section 5.1 window-mean primary outcome and the corrected pipeline, will address the confounds above, and will be registered as a new amendment before execution.
