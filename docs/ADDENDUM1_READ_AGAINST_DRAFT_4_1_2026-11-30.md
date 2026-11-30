# Findings note: the D9 completeness protocol read against the Amendment 4.1 draft

**Filed:** 2026-11-30 (UTC)
**Concerns:** `docs/drafts/AMENDMENT_4_1_ETAS_BENCHMARK_DRAFT_v0.1_2026-11-29.md` (ledger row 30), an
unlocked draft. The draft is not edited; these findings go into its next version.
**Source read:** `docs/BLOCK1_ADDENDUM1_mc_protocol_2026-11-14.docx`, SHA-256
`1c2a6cd408b45bfd9071c0e8dfeae0201be73ffc535c7b752e263d3af0bed1eb`, which matches ledger row 15.
A Word file with no images or charts, read in full after conversion to text.
**Status:** findings only. Nothing is locked here.

---

## 1. The benchmark b-value: a second locked document says the opposite of the draft

Draft item 6 resolves a conflict in the registration: it estimates the forecast b-value from
pre-forecast data only, so no forecast uses information from inside the evaluation window.

**The D9 protocol, locked at row 15, states the opposite twice:**
- Section 2: "The b-value entering the benchmark comes from subset P at full size."
- Section 4: "The b-value entering the smoothed-seismicity benchmark is the one fitted above the
  subset P E1 Mc."

Subset P is drawn from the 2016 to 2023 working catalog, which is the evaluation window.

**Consequence for the next draft version:** item 6 must explicitly supersede these two clauses of
the locked D9 protocol, in addition to the registration statement it already addresses, and give
the same reason: a forecast for any day may not use information from that day or later. The D9
b-value remains a reported result in its own right. The brief sent to reviewers (row 31) already
proposes pre-forecast b in its defaults table, so the proposal is unchanged. Only its stated scope
grows.

**The threshold for the forecast b-value** should be stated: fitted above 3.95, the continuous
lower edge of the M4.0 bin, so that it matches the ETAS completeness threshold of draft item 5. The
D9 protocol fits b above the E1 completeness estimate instead, which suits a completeness study,
not a forecast at a fixed threshold.

---

## 2. The learning-catalog completeness check must adapt the D9 protocol explicitly

Draft item 5 says completeness at M4.0 is checked per decade of the 1965 to 2015 learning catalog
"using the Block 1 protocol." The protocol is specified for 2016 to 2023 (eight annual windows,
subsets defined on that working catalog), so "using" it is ambiguous. The next draft version should
state the adaptation:

- **Estimators:** E1, E2 and E3 from SeismoStats 1.0.1, with the protocol's parameters, unchanged.
- **Decision rule:** the protocol's conservative rule, which reads the highest of the three
  estimators. M4.0 counts as complete in a decade only if all three agree that Mc is below 4.0.
- **Windows:** decades (1965 to 1974, through 2005 to 2015). The protocol's moving-window and
  spatial-node analyses are not repeated for the learning catalog, because the question is whether
  a decade is usable at M4.0 for fitting, not a full completeness characterisation.
- **Subset:** see section 3.
- **Trial grid:** M1.0 to M4.5, as in the protocol. A decade with no passing value at or below 4.5
  counts as incomplete at 4.0.
- **Consequence:** the start-date rule already in draft item 5. The auxiliary or fitting period
  begins at the first decade that passes.

---

## 3. Two catalog-quality regimes that matter more before 2016

**Determination flag (column 96).** The protocol shows the 2016 to 2023 target catalog is 100
percent manually determined, while 54.4 percent of the sub-threshold catalog is automatic. Filter 7
as registered excludes only codes N and F, so automatic solutions (codes A and a) pass it. When
JMA's automatic processing began is not established here. **The next draft version should require
the count of automatic solutions at M ≥ 4.0 to be reported per decade of the learning catalog**,
and should state whether they are retained. The working proposal is to retain them, as filter 7 is
written, and report the count.

**Location precision code 7 ("poor," used before March 2016).** The protocol found 31 such records
in the 2016 working catalog and none in the target catalog. Filter 7 excludes only code 8. **For
1965 to 2015, the whole learning span falls inside the period when code 7 was in use, so its share
could be material.** The next draft version should require the count of code-7 events at M ≥ 4.0
to be reported per decade, and should state whether they are retained. The working proposal is to
retain them, as filter 7 is written, and report the count.

Neither decision needs an expert. Both follow the registered filters as written, and both are
reported.

---

## 4. Points of agreement

- The protocol's preference for SeismoStats as the implementation of record matches the draft's
  item 8 approach to pinned, reproducible tooling.
- The protocol records the CSEP-Japan M4.0 standard and the published JMA completeness history
  (1970s at or above M3, improving since) from Tsuruoka et al. (2012). That agrees with the draft's
  1965 start and its per-decade check.
- The protocol's rule that a gate is not resolved by choosing a friendlier subset, estimator or
  grid carries over to the learning-catalog check above.

---

## 5. Changes queued for draft v0.2

1. Item 6: supersede D9 protocol sections 2 and 4 on the benchmark b-value, and fit forecast b
   above 3.95.
2. Item 5: state the adaptation of the D9 protocol for the learning catalog (section 2 above).
3. Item 4: report automatic-solution and location-precision-code-7 counts per decade, both
   retained as filter 7 is written (section 3 above).
4. Section 9 (sources): add the D9 protocol with its hash.

These wait for the expert's reply, so that v0.2 incorporates both together.
