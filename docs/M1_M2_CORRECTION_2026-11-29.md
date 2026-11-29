# Correction and findings note: M1 and M2 checked against the source PDFs

**Filed:** 2026-11-29 (UTC)
**Corrects:** `docs/M2_VALIDATION_REFERENCE_CANDIDATES_2026-11-28.md` (ledger row 27) and, in one
detail, `docs/LIT_NOTES_ETAS_INCOMPLETENESS_2026-11-26.md` (ledger row 26). Both files are locked and
are not edited.
**Status:** written before any fitting, data retrieval or amendment drafting. Nothing is locked here.

---

## 1. Sources read directly

The earlier notes relied on a web retrieval tool that summarised each paper and could not show
image-embedded tables or equations. These PDFs were then supplied and read directly:

| Paper | File SHA-256 as received | How read |
|---|---|---|
| Zhuang (2011), Earth Planets Space 63, 207 to 216, doi:10.5047/eps.2010.12.010 | `09e5ac17945d271c32f1d0a55b5f758a4b0847ae70ce0d0d793309dc07b481d8` | All 10 pages as page images, including every table, equation and figure |
| Tsuruoka et al. (2012), Earth Planets Space 64, 661 to 671, doi:10.5047/eps.2012.06.007 | `c960a30b067387e7885e1fd58dfd30942b55bb9c932debe6c7b58c09b88b9db8` | All 11 pages as page images |
| Mizrahi, Nandan and Wiemer (2021), arXiv:2105.00888v3 | `b29cee4aed8618c483ce8c5c0be640a1b8f6338fa6a381acad01e52bacc737ba` | Text extracted from the PDF. The passages behind each M1 claim were read directly; the paper was not read end to end |

The PDFs are not committed to the repository. The DOIs and the hashes above identify them.

---

## 2. Correction to the M2 note (row 27): Zhuang's parameter values

**The M2 note gave the wrong parameter targets.** It listed the ranges in Zhuang's section 5.1 as
"the published numbers." Those ranges come from a side analysis in which the model was refitted
each day of the forecast window, to show how stable the parameters were. **The parameters actually
used to make the published forecasts are the final estimates in section 4.1.** The two sets
disagree, in some cases substantially:

| Parameter | Section 4.1, used for the forecasts | Section 5.1, daily refits |
|---|---|---|
| mu | 0.563 events/day (region total) | 0.2691 to 0.2743 events/day/deg² |
| A | 0.371 | 0.4112 to 0.4280 |
| c (day) | 0.00786 | 0.00723 to 0.00761 |
| alpha | 0.795 | 1.2349 to 1.2665 |
| p | 1.149 | 1.0684 to 1.0710 |
| D (deg²) | 5.59 × 10⁻⁵ | 1.31 to 1.36 × 10⁻⁴ |
| q | 1.71 | 1.5875 to 1.5976 |
| gamma | 1.61 | 1.3076 to 1.3656 |

The paper says the daily refits vary little, which holds among the refits themselves, but it does
not explain why they differ from the section 4.1 estimates. Possible causes include a different
fitting window, region or setup in section 5.1. **This cannot be resolved from the paper.**

**Consequence:** the draft parameter criterion in the M2 note is withdrawn. Any parameter
criterion must be stated against the section 4.1 estimates. Whether a parameter criterion is
usable at all depends on resolving this inconsistency (section 4).

---

## 3. Other findings from the Zhuang PDF

1. **Table 1, now recovered:**
   - Catalog: JMA from 1 January 1965. Historical catalog: none.
   - Fitting region: a 14-vertex polygon (vertices listed in Table 1). **This is Zhuang's own
     polygon, which differs from the CSEP-Japan All Japan testing region.**
   - Magnitude threshold 4.0.
   - Background bandwidth n_p = 4, ε = 0.1. The text's "say 5 and 0.05" is an example.
   - Forecast smoothing bandwidth 0.3 degrees.
   - Training period (trigger-only events): days 0 to 10,500 from 1 January 1965, which is up to
     1993-10-01.
   - Model fitting period: days 10,500 to 14,712, which is 1993-10-01 to **2005-04-13**.
2. **A second inconsistency.** The fitting period in Table 1 ends on 2005-04-13. Section 4.1 says
   the data end on 23 September 2003, which is day 14,144. Table 1 may describe a different
   configuration, or contain an error. This cannot be resolved from the paper.
3. **The 1926 start-date question is resolved.** The Fig. 2 caption's 1926 date describes the span
   of data plotted in the figure. Table 1 and the text agree that fitting uses data from 1965.
4. **How the 0.974 information gain is defined.** It is a binary score (Eqs. 19 to 22): for each
   1 by 1 degree cell inside the fitting polygon and each day, whether one or more events occurred,
   scored against a Poisson model built from the total-seismicity kernel estimate (Eqs. 10 and 20).
   Daily forecasts run from 24 September to 22 October 2003 (Fig. 6). This score can be implemented
   exactly. It differs from the registered pyCSEP comparative test, which is acceptable for an
   implementation check.
5. **Model form, confirmed.** Productivity A·exp(α(m − m_c)) with α in natural-log units; Omori-Utsu
   time kernel; power-law spatial kernel whose scale grows as D·exp(γ(m − m_c)), isotropic. The
   background is estimated with a variable-bandwidth kernel weighted by background probabilities.
6. **No triggering from events below 4.0** (section 5.4). The author notes small events matter,
   but excluded them for computational cost.
7. **Code.** Zhuang's homepage lists software for space-time ETAS and stochastic declustering.
   Whether it matches the 2011 CSEP implementation is unknown.

---

## 4. Revised V1 design: two stages

Recommended for the amendment, subject to expert review.

- **Stage 1, forecast pipeline with fixed parameters.** Use Zhuang's section 4.1 estimates and his
  background method, simulate 10,000 catalogs per day, smooth at 0.3 degrees, and score on his
  polygon. Targets: daily expected counts that follow Fig. 5, and information gain per event close
  to 0.974. This checks simulation, smoothing and scoring, independently of fitting. The paper
  itself notes that forecasts made with typical parameters differ little from forecasts made with
  freshly fitted ones (section 5.1).
- **Stage 2, fitting.** Fit on the Table 1 configuration and compare against the section 4.1
  estimates. This checks the inversion. **Stage 2 depends on resolving the two inconsistencies**,
  either with the author's clarification or by an amendment that fixes the configuration and states
  why.

**A narrow technical question to Dr. Zhuang would resolve both inconsistencies.** Which
configuration produced the section 4.1 estimates, and why do the section 5.1 refits differ?
Whether to ask now, or within the wider outreach, is a decision for JT.

---

## 5. Tsuruoka et al. (2012), now read

1. **No 1-day class results.** The paper reports only the first 3-month round (1 November 2009 to
   31 January 2010). Candidate V3 in the M2 note fails requirement 3 for the 1-day class, and is
   dropped.
2. **The learning catalog starts in 1965 for all CSEP-Japan experiments**, because JMA's
   recomputation of magnitudes before 1965 was unfinished. This is a published precedent for the
   start of the learning period (correction note issue 2.1). It explains why Zhuang used 1965.
3. **Neither the testing nor the learning catalog is declustered**, consistent with the
   registration.
4. **Published significance convention for the consistency tests:** a two-sided 5 percent level
   where applicable, or one-sided 2.5 percent, applied to the quantile scores. This is a candidate
   numeric threshold for the validation gate (correction note issue 2.3).
5. **The 1-day class bin convention:** the bin labelled 4.0 covers 3.95 ≤ M < 4.05. JMA reports
   magnitudes to 0.1, so no target event changes. The amendment should still state how the ETAS
   completeness value and the Gutenberg-Richter fit handle the half-bin offset.
6. **Network history.** JMA began integrated processing of other networks' data, including Hi-net,
   in October 1997. Completeness was about M3 or worse in the 1970s and improved over time. This
   supports a step-function completeness history (Mizrahi Method 1) across the learning period.

---

## 6. Mizrahi et al. (2021), M1 claims checked

Every M1 claim was confirmed, except one imprecision:

- **Correction to M1 (row 26), section 3:** significance between models was assessed with a
  one-sided t-test on the per-window information gains. M1 called this "a CSEP-style T-test," which
  conflates it with the CSEP per-earthquake comparative test.

Confirmed directly: 15-year trigger-only auxiliary period; catalog from 1970; completeness 3.1;
244 thirty-day windows from 1 January 2000 to 16 January 2020; 100,000 simulations per forecast;
about 23 single-core hours per PETAI fit, about 80 percent of it on the ETAS parameters; code to be
released at `github.com/lmizrahi/etas` and `github.com/lmizrahi/petai`; spatially uniform detection
judged inaccurate during the large Southern California sequences.

**A finding that bears on the A/B/C choice.** At target thresholds of 3.5 and above, almost no ETAS
variant significantly beat another. At 4.0 the sample was 1,111 events. The authors conclude that the
benefit of small events vanishes when forecasting larger events. Their 30-day windows could not
update after large events, and they expect daily updating to show more benefit. **For our M4.0
target, this weakens the case for Option B and strengthens Option A**, with the 1-day caveat
unresolved.

---

## 7. Status after this note

| Item | Status |
|---|---|
| Validation reference | V1 still recommended, with the two-stage design. Stage 2 depends on resolving the Zhuang inconsistencies |
| V2 (testing-centre archive) | Unchanged. A question for Dr. Tsuruoka |
| V3 | Dropped |
| Learning period start | 1965 has a published CSEP-Japan precedent |
| Consistency-test gate | Candidate threshold: CSEP-Japan's published 2.5 percent one-sided / 5 percent two-sided convention |
| Options A, B, C | Evidence at M4.0 now leans toward A, or toward C with B reported as a secondary |
| Human reading owed | Zhuang and Tsuruoka read in full. Mizrahi read at the passages relied on. The GJI paper is still abstract-only |
