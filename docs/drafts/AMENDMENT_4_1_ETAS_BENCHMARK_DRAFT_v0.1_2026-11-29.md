# Amendment 4.1 to registration H5MD2: the seismicity benchmark

## DRAFT v0.1, for independent expert review. NOT LOCKED.

**Registration:** OSF 10.17605/OSF.IO/H5MD2, filed 2026-11-09
**Drafted:** 2026-11-29 (UTC), Block 2 milestone M3
**Status:** working proposals for expert review. Nothing in this draft governs any work until a
revised version is locked by commit with its own ledger row. No fitting, catalog retrieval,
forecast generation or evaluation has taken place.
**Committed as a draft** so that the record shows what was proposed before review and what changed
because of it.

---

## 0. How to read this document

Each item gives:
- the registered text it fills, or the registered tension it resolves;
- a **working proposal**;
- the alternatives considered;
- the evidence, with the source read for it;
- whether it is a **question for the expert (EQ)**.

**Scope rule (registered):** every downstream decision must fill a blank in the results table, or
fix a specification the registration defers. Each item states which.

**Source-reading rule (ledger row 29):** every source this draft rests on was read from the
original document, or from code at a recorded commit (section 9).

---

## 1. Summary of working proposals

| # | Item | Working proposal | EQ |
|---|---|---|---|
| 1 | Benchmark combination | The smoothed-seismicity method supplies the ETAS background rate. The ETAS model so defined is the Benchmark | EQ5 |
| 2 | Validation reference and gate | V1: two-stage reproduction of Zhuang (2011). Consistency gate at the CSEP-Japan 2.5 percent convention, on the cumulative window | EQ1, EQ8 |
| 3 | ETAS form | Zhuang (2011) space-time ETAS: isotropic power-law spatial kernel with magnitude-dependent scale | |
| 4 | Learning catalog | JMA Bulletin 1965 to 2015. Trigger-only auxiliary period 1965 to 1989; fitting period 1990 to the day before each forecast | EQ2 |
| 5 | Completeness | Constant threshold M4.0, matching the testing class and the CSEP-Japan ETAS precedent. Verified per decade of the learning catalog | EQ1 |
| 6 | Smoothing kernel | Variable-bandwidth Gaussian kernel, bandwidth = distance to the 4th nearest neighbour, floor 0.1 degrees. b-value from pre-forecast data only | |
| 7 | Background method | Stochastic-declustering weights applied to the same kernel (Zhuang 2011, Eq. 11) | |
| 8 | Versions and environment | Pinned, with the full resolved environment written into every results file | |
| 9 | Refit schedule | Parameters fitted once on data to 2015-12-31 and held fixed. Background updated daily | EQ4 |
| 10 | Rates per bin | Background expectation computed analytically; triggered expectation by 10,000 simulations per day; Gutenberg-Richter magnitude distribution applied across bins | EQ9 |
| 11 | Spatially varying detection | Not applicable under item 5. Short-term aftershock incompleteness reported as a limitation | |
| 12 | Inference | Same registered estimand and 95 percent interval form, with the variance from the Diebold-Mariano method (lag 8). Registered pyCSEP interval reported in full | EQ6 |
| 13 | Implementation | Own Zhuang-form code (I1), validated at both V1 stages | EQ7 |
| 14 | Spatial margin | Events within 1.0 degree outside the region act as triggers only | EQ10 |

---

## 2. Item 1. What "Benchmark" denotes, and how the two components combine

**Registered text.** "Two components, combined into a single benchmark: an epidemic-type aftershock
sequence (ETAS) model, and a smoothed-seismicity model." The primary index compares
benchmark-plus-TEC with "benchmark alone." The combination method is not specified (correction
note, row 25).

**Working proposal: combination through the background rate.**
- The **smoothed-seismicity component** is a variable-bandwidth kernel method (item 6).
- Applied to all events, it gives the time-independent smoothed-seismicity forecast. That forecast
  is reported in the results table's smoothed-seismicity row, as a descriptive result.
- Applied with each event weighted by its probability of being a background event (item 7), it
  gives the **background rate of the ETAS model**.
- **The ETAS model with that background is the Benchmark** used in the primary comparison. The
  results table's ETAS row and the Benchmark are therefore the same model.
- No additional row is needed. The amendment states explicitly that "Benchmark" in the primary
  comparison means the ETAS row.

**Why.** This combines the two components into one coherent model with no extra free parameter. A
weighted mixture of two separate forecasts would need a weight, and choosing that weight would be a
new tunable decision. It is also the structure of the Zhuang (2011) model used for validation, so
validation applies to the Benchmark itself.

**Alternatives.**
- (b) A fixed-weight mixture of independent ETAS and smoothed-seismicity forecasts. Rejected for the
  free weight.
- (c) ETAS with a smoothed-seismicity floor. Rejected as an ad hoc construction.

**Results table, as amended:** smoothed seismicity (descriptive); ETAS = Benchmark;
Benchmark + TEC (rows fixed by amendment 4.3). The information-gain "reference" marking on the
smoothed-seismicity row in Part A is superseded: the primary information gain is relative to the
Benchmark. The L-test is reported for every row, as the registration requires.

**EQ5.** Is combination through the background rate an acceptable reading of "combined into a
single benchmark"?

---

## 3. Item 2. The validation reference and the validation gate

**Registered text.** The benchmark is "validated against published CSEP-Japan results for
comparable models"; if it "fails its consistency tests or departs materially from published results
for equivalent models, the TEC comparison is not run." Neither "fails" nor "materially" carries a
number (correction note issue 2.3).

### 3.1 Validation reference: V1, two stages

The reference is **Zhuang (2011)**, the ETAS model run in the CSEP-Japan 1-day class. Its
retrospective experiment covers 23 September to 22 October 2003, across the M8.0 Tokachi-Oki
earthquake. Rows 27 and 28 give the candidate analysis.

**Stage 1: forecast pipeline with fixed parameters.**
- Use Zhuang's section 4.1 parameters: μ = 0.563 events/day, A = 0.371, c = 0.00786 day,
  α = 0.795, p = 1.149, D = 5.59 × 10⁻⁵ deg², q = 1.71, γ = 1.61.
- Use his Table 1 setup: JMA M ≥ 4.0, depth ≤ 100 km, his 14-vertex polygon, background bandwidth
  n_p = 4 and ε = 0.1, forecast smoothing 0.3 degrees, 10,000 simulations per day.
- Score with his binary information score (Eqs. 19 to 22) on 1 by 1 degree cells, against his
  total-seismicity Poisson reference (Eqs. 10 and 20), over the daily forecasts from 24 September to
  22 October 2003.
- **Criterion:** information gain per event within **Y = 0.10** of 0.974. Y is to be checked against
  the spread across five independently seeded replicate runs before the lock. If that spread
  exceeds Y, Y is revised by this amendment before Stage 1 runs.

**Stage 2: fitting.**
- Fit on the Table 1 configuration and compare against the section 4.1 estimates.
- **Criterion:** each parameter within a relative tolerance of **X = 15 percent**.
- **Conditional status.** Zhuang (2011) contains two unresolved inconsistencies: the section 4.1
  estimates against the section 5.1 refits, and a Table 1 fitting period that ends after the data
  end (row 28). If they are resolved before the lock, Stage 2 gates. If not, Stage 2 is run and
  reported, but it does not gate, and the amendment says so.

### 3.2 Consistency gate on the evaluation window

- The N, S, M and L tests are applied to the Benchmark's daily forecasts across 2016 to 2023.
- **Gate:** computed on the cumulative window, using the CSEP-Japan convention (Tsuruoka et al.
  2012). The N-test fails if either one-sided quantile score is below 0.025. The S, M and L tests
  fail if their quantile score is below 0.025.
- Daily pass rates are reported for every test, without gating.
- **Consequence of failure:** per the registration, the TEC comparison does not run. The benchmark
  is corrected, and both the failure and the correction are reported.

**Known problem (Nanjo et al. 2012; Ogata et al. 2013).** The consistency tests treat bin counts as
independent Poisson variables. That biases them against clustered models during sequences.
Kumamoto 2016 falls inside the window. A cumulative N-test could fail through this bias with a
correctly implemented benchmark.

**EQ8.** Should the gate use a test that allows for overdispersion (for example, a negative-binomial
N-test), or exclude the L test as too dependent on the N test, as Nanjo et al. (2012) did?

**EQ1.** Is V1 an adequate validation reference, and are X and Y appropriate?

---

## 4. Item 3. ETAS form

**Registered text.** ETAS "flavour" is deferred (handoff 4.1 item 3).

**Working proposal: the Zhuang (2011) form.** Background μ(x, y) plus triggered contributions
κ(m)·g(t)·f(x, y; m), where:
- productivity κ(m) = A·exp(α(m − m_c));
- the time kernel g(t) is Omori-Utsu, with parameters c and p;
- the spatial kernel f is an isotropic power law with parameter q, whose scale grows with magnitude
  as D·exp(γ(m − m_c)).

Parameters are estimated by maximum likelihood, using Zhuang's Algorithm A.

**Why.** It is the published CSEP-Japan 1-day ETAS. It makes parameter-level validation possible
(item 2). Its form is shared by the Zhuang, Ogata and Vere-Jones (2002) family of models.

**Alternative.** An anisotropic kernel (as in HIST-ETAS, Ogata 2011). Rejected for this study:
Ogata et al. (2013) and Nanjo et al. (2012) report mixed results for it, and it would break the
link to V1.

---

## 5. Item 4. The learning catalog

**Registered tension.** The models use "only data preceding each forecast bin," and the
registration also says "no further catalog acquisition is planned." With a catalog starting
2016-01-01, early forecasts would have no learning data (correction note issue 2.1).

**Working proposal.**
- **Source:** JMA Seismological Bulletin yearly hypocenter archives, the same source and format as
  the 2016 to 2023 catalog. The addendum records coverage from 1919.
- **Span:** 1965-01-01 to 2015-12-31, retrieved and SHA-256 hashed under a retrieval
  specification locked with this amendment. **This amendment explicitly supersedes the registered
  statement that no further catalog acquisition is planned.** The reason is that the registered
  design cannot produce forecasts for the early part of the window without a learning period.
- **Trigger-only auxiliary period:** 1965-01-01 to 1989-12-31. Events in this period trigger later
  events, but do not enter the likelihood as events to be explained.
- **Fitting period:** 1990-01-01 to 2015-12-31 for the parameter fit (item 9). Each forecast also
  uses all data up to the end of the previous day, through its background and triggering terms.
- **Filters:** the nine registered filters, with filter 3 (window) replaced by the learning span,
  filter 4 (region) extended by the margin of item 14, and filter 9 (threshold) set to the ETAS
  threshold of item 5. The number removed by each filter is reported.

**Evidence.**
- **1965 start:** all CSEP-Japan experiments start learning catalogs in 1965, because JMA's
  recomputation of magnitudes before 1965 was unfinished (Tsuruoka et al. 2012). Zhuang's ETAS
  learned from 1965 in the prospective experiment (Ogata et al. 2013, Table 4).
- **Long span, including quiet periods:** Ogata et al. (2013) attribute poor HIST-ETAS forecasts in
  March 2011 partly to a learning period dominated by a quiet decade, cured by longer data.
  Kamranzad et al. (2025) and Naylor et al. (2023) find that conditioning on a run-in history
  reduces bias.
- **Auxiliary period length:** Zhuang used about 28.75 years trigger-only ahead of a 10-year fitting
  window. Mizrahi et al. (2021) used 15 years. The proposal sits between the two.

**EQ2.** Are the learning span, the auxiliary period and the 1990 fitting start defensible across
JMA's network changes (integrated processing from October 1997)?

---

## 6. Item 5. Completeness treatment

**Working proposal: Option A, a constant threshold of M4.0, applied as 3.95 in the continuous
Gutenberg-Richter density** (the lower edge of the 4.0 bin, per the addendum).

**Why.**
1. It matches the registered testing class and Zhuang's CSEP-Japan ETAS, which keeps the Benchmark
   validatable (item 2).
2. Block 1 found whole-region completeness of 3.7 over 2016 to 2023 (row 16), so 4.0 is above it.
3. Mizrahi et al. (2021): at target thresholds of 3.5 and above, almost no ETAS variant beat
   another, and the benefit of small events vanishes for larger targets. Their 30-day windows
   leave a stated caveat for daily forecasts.

**Verification required before fitting.** Completeness at 4.0 is checked separately for each decade
of the learning catalog, using the Block 1 protocol (SeismoStats 1.0.1, the same three
estimators). If any decade is incomplete at 4.0, the auxiliary or fitting period start moves
forward to the first complete decade. That rule is fixed here, before any value is computed.

**Magnitude-scale composition.** The addendum's measurements (velocity versus displacement share,
and the paired offset) cover 2023 only. They are repeated per decade of the learning catalog and
reported, without gating.

**Option B (Mizrahi PETAI, triggering from events below 4.0)** is not part of this study's
Benchmark. Under the scope rule it fills no results-table blank. If run at all, it is labelled
exploratory.

**Known limitation.** Short-term aftershock incompleteness biases ETAS parameters (handoff section
5). Under Option A it is acknowledged and reported, without correction.

**EQ1 (continued).** Is Option A defensible for a 1-day M4.0 benchmark, given that Option B's
benefit at this threshold is unestablished for daily forecasts?

---

## 7. Item 6. The smoothing kernel and the b-value

**Working proposal.**
- **Kernel:** variable-bandwidth Gaussian (Zhuang 2011, Eq. 10). Each event's bandwidth is its
  distance to the n_p-th nearest neighbour, with n_p = 4 and a floor ε = 0.1 degrees (Zhuang Table
  1).
- **Time-independent forecast:** the kernel density of all learning events (filtered as in item 4),
  scaled to the learning-period rate, times the Gutenberg-Richter magnitude distribution. Updated
  each 1 January with data to the previous 31 December.
- **b-value: estimated from the learning catalog only**, above the item 5 threshold, and updated
  each 1 January.

**A conflict between two registered statements, resolved here.** The registration says the
completeness and b-value "for the region and window" are estimated before the smoothed-seismicity
model is fitted, and that "the b-value feeds the smoothed-seismicity model directly." The Block 1
b-value (0.880043 ± 0.009397, row 17) was computed from 2016 to 2023, the evaluation window. Feeding
it into forecasts for that window would use information from after each forecast's own day, which
the registration forbids elsewhere ("only information available before the start of the bin").
**This amendment resolves the conflict against using future information.** The Block 1 b-value
stays a reported result in its own right, and the forecasts use b from pre-forecast data only.

---

## 8. Items 7 to 14

**Item 7. Background method.** Zhuang's Algorithm A: iterate between fitting the parameters and
re-estimating the background as the kernel density of events weighted by their background
probabilities (Eq. 11), with the relaxing coefficient and the convergence tolerance recorded. Daily,
Algorithm A′ updates the background with fixed parameters.

**Item 8. Versions and environment.** Every package is pinned. Every results file contains the full
resolved environment, captured at run time: Python version, every installed package version, and
the git commit of the analysis code. This applies the Block 1 lesson (handoff limitation 4).

**Item 9. Refit schedule.**
- Parameters are fitted once, on data to 2015-12-31, and held fixed for 2016 to 2023. The
  background is updated daily with fixed parameters.
- *Precedent:* Zhuang's ETAS ran in CSEP-Japan with fixed parameters for the whole experiment
  (Nanjo et al. 2012), and Zhuang (2011) uses the same offline/online scheme.
- *Alternative:* annual refits.
- **EQ4.** Fixed parameters across eight years that include Kumamoto 2016. Ogata et al. (2013)
  report a change in the spatial scaling parameter after Tohoku. Is annual refitting preferable?

**Item 10. How expected rates per bin are produced.**
- The **background expectation** is computed analytically for each day.
- The **triggered expectation** is estimated from 10,000 simulated cascades per day (Zhuang
  Algorithm B), smoothed at 0.3 degrees (Zhuang Eq. 17).
- The rates are separable in magnitude, so the Gutenberg-Richter distribution assigns them across
  the 51 bins analytically.
- **Why:** this guarantees a positive rate in every bin. A purely simulated forecast leaves bins at
  zero, and an event falling in a zero-rate bin makes the log-likelihood undefined.
- Seeds and counts are recorded, as the registration requires.
- **Cost:** a timing run on the 2003 V1 data, which lies outside the evaluation window, sets the
  computational budget before the lock.
- **EQ9.** Is the analytic-background, simulated-triggering split acceptable?

**Item 11. Spatially varying detection.** Not applicable under item 5, which uses no
below-threshold incompleteness model.

**Item 12. Inference on the primary index.**
- *The problem:* the registered interval is pyCSEP's paired T-test interval (code read at v0.8.0,
  row 29). Brehmer et al. (SRL 2025) show that interval is misstandardised: 46.5 percent rejection
  against a nominal 10 percent under equal models, and about 53 percent with non-overlapping
  windows.
- **Working proposal:** keep the registered estimand (information gain per earthquake) and the
  registered decision rule (a 95 percent interval excluding zero above or below, or including
  zero). Compute the interval's variance by the **Diebold-Mariano method**: the long-run variance of
  the daily, spatially aggregated Poisson score differences, with autocovariances to lag
  **L = 8**. L comes from the Newey-West rule floor(4·(T/100)^(2/9)) with T = 2,922, fixed here.
  The interval converts to information gain per earthquake through Brehmer et al. Eq. 15.
- **The registered pyCSEP interval is reported in full beside it.** If the two classifications
  differ, both are reported, and the difference is discussed as a finding.
- *This is a deviation from the registration, made before any evaluation and dated.* It changes how
  the interval is computed, not what is estimated or how the result is classified.
- *Alternatives:* T1 (keep pyCSEP primary, Diebold-Mariano secondary); T3 (claim a direction only
  where both agree).
- **EQ6.** Is this proposal (T2) acceptable, and is L = 8 appropriate?

**Item 13. Implementation.**
- **Working proposal: I1.** Write the Zhuang-form model directly, run inside floatCSEP as a
  time-dependent model, and validate it at both V1 stages. If Zhuang's published space-time ETAS
  software can be obtained, it serves as an independent cross-check of Stage 2.
- *Alternative:* I2, the Swiss Seismological Service ETAS package through floatCSEP (tutorial
  `case_h`). Rejected for the Benchmark: the model as published (Mizrahi et al. 2021) uses a constant
  background, which cannot carry item 1's combination (whether the current package version supports
  a spatially varying background is unverified), and Zhuang's parameters do not transfer, so V1
  Stage 2 could not apply. It may be run as an
  exploratory cross-check.
- **EQ7.** I1 or I2?

**Item 14. Spatial margin.**
- Learning-catalog events with epicentres within 1.0 degree outside the region (depth ≤ 100 km)
  act as triggers only. Zhuang (2011) uses events outside the fitting polygon in the same way
  ("complementary events").
- Target events are unaffected: filter 4 still defines them.
- **EQ10.** Is a 1.0 degree margin appropriate?

---

## 9. Sources read for this draft

All read from the original, or from code at a recorded commit.

| Source | Read of record |
|---|---|
| Registration H5MD2, page text | SHA-256 `45770916862beaad4e96ced0d1cf56da7e327ac4c802e73a2be1ed038bc858fd` |
| Block 1 Part A docx | `69ca09ace5768599ee8111f2f1d9775a8afb868aa0ada7a9d8350e419660cbf9` (matches row 7) |
| Block 1 Addendum docx | `5251152d5d4cec398e7e6113c9e6ec06c87fedf7ed20fe5e10780c83e0f46d12` as received; to be checked against its ledger row |
| Zhuang (2011) | `09e5ac17945d271c32f1d0a55b5f758a4b0847ae70ce0d0d793309dc07b481d8` |
| Tsuruoka et al. (2012) | `c960a30b067387e7885e1fd58dfd30942b55bb9c932debe6c7b58c09b88b9db8` |
| Nanjo et al. (2012) | `fb0209d135c7d5e4b84f1fa42ca0d689376de0e296d5a4f65435d0310a08d57a` |
| Ogata et al. (2013), BSSA 103(3), 1692 to 1708, doi:10.1785/0120120063 | `215094e8df0044846c41f85697745fadfe3e8f795fd12cf29c39d2d6dd22fb32`; MD5 `3aed4ec4fc198fd08ed29ebc4eeb52b1` matches the Earth-prints listing. Abstract, real-time forecasting section, Table 4 and conclusions read |
| Mizrahi, Nandan and Wiemer (2021), arXiv v3 | `b29cee4aed8618c483ce8c5c0be640a1b8f6338fa6a381acad01e52bacc737ba` |
| Kamranzad et al. (2025) | `01ffbcd85f5a62e2af5f88a08d2f656634f05e4d0987e2856a4c725c0c9ad066` |
| Brehmer et al. (2025), post-print | `23b1d957a78efb2e2aa113d595498d9f031fe00cfb75d1d5368c97f9ce30d167` |
| floatCSEP, JOSS paper and code | `253f212915d426bb274be5bc57590d5c357cc8754d6ea82b562c31e0b242ec7a`; code at commit `6276dbe` |
| pyCSEP code | commit `2f9f66b` (v0.8.0) |

---

## 10. Order of work after the lock

1. Retrieve the JMA Bulletin archives for 1965 to 2015, hash them, and commit the manifest.
2. Per-decade completeness and magnitude-scale checks (item 5). Apply the start-date rule if
   needed.
3. Run V1 Stage 1. **Stop if it fails.**
4. Run V1 Stage 2 (gating or reported, per item 2).
5. Fit the Benchmark on data to 2015-12-31.
6. Generate the Benchmark's daily forecasts for 2016 to 2023, and the smoothed-seismicity forecasts.
7. Run the consistency gate (item 2). **Stop if it fails.**
8. Only then proceed to amendments 4.2 to 4.4 (the TEC predictor).

Each step runs `sentinel_audit.sh` at its start and end, and each result file is committed with its
ledger row.

---

## 11. Questions for the expert reviewer

| EQ | Question |
|---|---|
| EQ1 | Is V1 (Zhuang 2011, two stages) an adequate validation reference, with X = 15 percent and Y = 0.10? Is Option A (constant M4.0) defensible for a 1-day benchmark? |
| EQ2 | Learning span 1965 to 2015, auxiliary period 1965 to 1989, fitting from 1990: defensible across JMA's network history? |
| EQ3 | Anything missing from this amendment that an ETAS benchmark for All Japan needs? |
| EQ4 | Fixed parameters for 2016 to 2023, or annual refits? |
| EQ5 | Is combination through the background rate an acceptable reading of "combined into a single benchmark"? |
| EQ6 | Diebold-Mariano interval (L = 8) as the primary interval, with the pyCSEP interval reported? |
| EQ7 | Own Zhuang-form implementation (I1), or the Swiss Seismological Service package (I2)? |
| EQ8 | How should the consistency gate handle Poisson-assumption bias for a clustered model? |
| EQ9 | Analytic background with simulated triggering, for the per-bin rates? |
| EQ10 | A 1.0 degree trigger-only margin? |

---

## 12. What this amendment does not decide

- **Amendment 4.2 (GEONET station subset), 4.3 (TEC construction, including which of the two TEC
  specifications carries the primary inference, per correction note issue 2.2) and 4.4 (S2
  time-shift).** Not part of this amendment.
- **Whether to ask Dr. Zhuang to resolve the two inconsistencies in his paper.** JT's decision.
  It affects whether V1 Stage 2 gates.
- **Whether the testing centre holds archived 1-day forecasts for Zhuang's ETAS (V2).** A question
  for Dr. Tsuruoka.
