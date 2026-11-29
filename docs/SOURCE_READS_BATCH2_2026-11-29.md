# Source reads, batch 2, and the source-reading rule

**Filed:** 2026-11-29 (UTC)
**Block 2 milestones:** M1 and M2 follow-up, ahead of the M3 amendment draft
**Status:** reading notes plus one process rule. No design decision is locked here.

---

## 1. Process rule adopted: read the original source

Agreed by JT on 2026-11-29, after the M2 parameter error recorded at ledger row 28:

> **Any source that a locked decision rests on is read from the original document, including its
> tables, figures and equations. A retrieval-tool summary may be used for scoping only, and every
> note states which kind of reading it relied on. Where the assistant cannot extract required
> content, it asks JT, who retrieves the original from the source.**

Where software is the operative definition (the registration makes pyCSEP's implementation the
definition of the primary index), the original source is the code, read at a recorded commit.

---

## 2. Sources in this batch

| Source | File SHA-256 or commit | How read |
|---|---|---|
| Iturrieta et al. (2026), *floatCSEP*, JOSS 11(118), 9408, doi:10.21105/joss.09408. CC BY 4.0 | `253f212915d426bb274be5bc57590d5c357cc8754d6ea82b562c31e0b242ec7a` | All 7 pages as page images |
| Brehmer, Kraus, Gneiting, Herrmann and Marzocchi, *Enhancing the statistical evaluation of earthquake forecasts: an application to Italy*. Published in Seismological Research Letters 96(3), 1966 to 1988 (2025), doi:10.1785/0220240209. Read as arXiv:2405.10712v2, a post-print dated 2026-02-02 that corrects a typographic error in Algorithm 1 of the published version | `23b1d957a78efb2e2aa113d595498d9f031fe00cfb75d1d5368c97f9ce30d167` | Text extracted. Sections 2.3, 2.4, 5 and Appendix B.3 read in full |
| Kamranzad, Naylor, Lindgren, Bayliss and Main (2025), GJI 242, 1 to 31, doi:10.1093/gji/ggaf156. CC BY 4.0 | `01ffbcd85f5a62e2af5f88a08d2f656634f05e4d0987e2856a4c725c0c9ad066` | Text extracted. Summary, method, run-in and limitations sections read |
| Nanjo et al. (2012), GJI 191, 653 to 658, doi:10.1111/j.1365-246X.2012.05626.x | `fb0209d135c7d5e4b84f1fa42ca0d689376de0e296d5a4f65435d0310a08d57a` | All 6 pages as page images |
| pyCSEP source code, `github.com/cseptesting/pycsep` | Commit `2f9f66b` (tag v0.8.0, 2026-01-30) | `csep/core/poisson_evaluations.py`: `paired_t_test` and `_t_test_ndarray` read in full |
| floatCSEP source code, `github.com/cseptesting/floatcsep` | Commit `6276dbe` (2026-10-12) | `model.py` scanned; tutorials `case_f` and `case_h` configurations read |
| OSF registration H5MD2 | Text as pasted from the registration page: `45770916862beaad4e96ced0d1cf56da7e327ac4c802e73a2be1ed038bc858fd` | JT reports no download option, and no figures or other content beyond the text. The pasted text is the reading of record |

**Not obtained:**
- `BLOCK1_ADDENDUM_testing_class_and_threshold_2026-10-19.docx`, from the repository. Still owed.
- Rhoades et al. (2011) and Savran et al. (2022), both paywalled. The pyCSEP code read above is the
  registered operative definition, which covers what the M3 amendment needs from them.
- Ogata et al. (2013), BSSA, doi:10.1785/0120120063. Paywalled, and the author's publication page
  lists the DOI with no PDF.

---

## 3. The comparative test: the registered interval is the one the critique targets

**pyCSEP v0.8.0 implements Rhoades et al. (2011) equations 17 and 18 exactly.** The variance is
computed from the log rates in the bins where target events occurred, the degrees of freedom are
N − 1 where N is the number of target events, and the 95 percent interval is the information gain
plus or minus t-critical × standard deviation / √N. **That interval is the registered primary
interval.** pyCSEP contains no Diebold-Mariano test.

**Brehmer et al. show that this interval is misstandardised:**
- The variance omits the bins with no target events and the linear terms of the Poisson score, and
  ignores dependence in space and time.
- In 400 simulated replicates where the two models are truly equal, the two-sided test rejected 46.5
  percent of the time against a nominal 10 percent. With non-overlapping windows the rate was
  similar, at about 53 percent. The overlap of the Italian 7-day windows therefore does not explain
  the problem, and our non-overlapping 1-day windows do not escape it.
- They **endorse information gain per earthquake as the measure**, and show it is valid without a
  Poisson assumption. They recommend replacing the T-test's inference with a **Diebold-Mariano
  test** on daily spatially aggregated score differences, with an autocorrelation correction up to
  a lag L. They note the test needs a number of testing times in the low thousands. Our window has
  2,922 days.
- Marzocchi, a CSEP figure, is a co-author. The paper is peer-reviewed. The handoff (row 24)
  described it as a preprint; it was published in 2025.

**What this means for the registered design.** The point estimate stands. The interval, and
therefore the classification of the result as positive, null or negative, rests on a procedure that
rejects equality far too often. This affects the headline result in either direction. Options for
the amendment, for expert review:

| Option | Inference | Note |
|---|---|---|
| **T1** | Registered pyCSEP interval stays primary; Diebold-Mariano reported as a pre-specified secondary | Least change, but the headline rests on the weaker procedure |
| **T2** | By amendment before any evaluation, Diebold-Mariano becomes primary; the registered pyCSEP interval is reported in full | Follows the published recommendation. Needs an argued, dated deviation from the registration |
| **T3** | Both are reported, and a positive or negative result is claimed only where both agree | Conservative. Complicates the three-outcome rule |

The lag L for Diebold-Mariano would need fixing in advance. One-day windows do not overlap, but
aftershock clustering does make daily scores dependent.

---

## 4. floatCSEP: a ready-made ETAS integration exists

- The JOSS paper describes time-dependent experiments, models built from their own source code in
  containers, and both gridded and catalog-based forecasts. It gives no Japan example.
- **The code supports catalog-based forecasts** for time-dependent models, with the simulation count
  passed as `n_sims`.
- **Tutorial `case_h` runs an ETAS model from `github.com/swiss-seismological-service/etas`**,
  pinned at `csep/v1.0.0`, with `n_sims`, `mc` and `seed` set in the configuration. This is the
  Mizrahi ETAS package, now maintained by the Swiss Seismological Service. The JOSS references also
  cite it as Zenodo doi:10.5281/zenodo.7584575 (version 3.2).
- **The registration scores expected rates per bin.** A catalog-based ETAS forecast would be
  converted to expected rates by averaging over the simulated catalogs (amendment item 10).

**This sharpens the A/B/C choice into an implementation choice:**

| | Implementation | Validation by V1 |
|---|---|---|
| **I1** | Write a Zhuang-form ETAS (power-law spatial kernel, his parameterisation) | Stage 1 and Stage 2 apply directly: Zhuang's parameters plug in |
| **I2** | Adopt the Swiss Seismological Service ETAS through floatCSEP | Well tested, already integrated with CSEP tooling and pinnable. **But its kernels are parameterised differently, so Zhuang's parameters do not transfer.** V1 could only be applied at the level of performance: fit on Zhuang's setup and compare the information gain over the same month against 0.974. Parameter-level validation would not be possible |

This is an expert question in its own right.

---

## 5. Kamranzad et al. (GJI 2025), now read

- **Temporal ETAS only** (parameters μ, K, α, c, p). Extension to spatio-temporal models is listed as
  future work. **It is not directly usable for an All Japan spatio-temporal 1-day benchmark.**
- Incompleteness is handled with a censorship function based on the Helmstetter et al. (2006)
  completeness model, completeness after a mainshock = M_mainshock − G − H·log10(time since
  mainshock), within a Bayesian inlabru inversion.
- **Its useful finding for us:** including the historic run-in period, and conditioning the fit on
  it, substantially reduces parameter bias. That supports a trigger-only auxiliary period ahead of
  the fitting window, as Zhuang (2011) and Mizrahi et al. (2021) both use.
- Code is published on GitHub by the first author.

---

## 6. Nanjo et al. (GJI 2012), now read

- Five 1-day models, including **Zhuang's ETAS, which ran in CSEP-Japan with fixed parameters for
  the whole experiment**, although it has an option to refit every few days and that option was used
  in California. This is a published precedent for a fixed-parameter refit schedule (amendment
  item 9). It also bears on V2: whatever the testing centre archived for this model used one fixed
  parameter set.
- The study tested M ≥ 5.0 over 8 to 27 March 2011 with the N, S and M tests at 2.5 percent. The L
  test was omitted as too dependent on the N test.
- **All models had little forecasting power immediately after the mainshock**, and underpredicted
  the event count for days. The authors identify the 1-day protocol itself as a limitation, because
  secondary aftershocks on the same day are not forecast.
- **The authors note that the consistency tests assume Poisson-distributed counts in each bin, which
  biases them for clustered, non-Poisson models.** This bears directly on the validation gate: a
  rule that the benchmark must pass every consistency test may fail through the test's own
  assumptions during sequences such as Kumamoto 2016. The gate's numeric definition must allow for
  this. This is an expert question.

---

## 7. Additions to the M3 amendment and the expert questions

**Amendment items:**
- **Item 2 (validation gate):** the CSEP-Japan 2.5 percent convention as the candidate threshold,
  with an explicit rule on whether the gate applies to the whole window or to sub-periods, given the
  known Poisson bias.
- **Item 9 (refit schedule):** a published precedent for fixed parameters (Nanjo 2012, Zhuang 2011).
- **Item 10 (rates per bin):** catalog-based simulation averaged to expected rates. floatCSEP
  supports the simulation side.
- **New item 12 (inference):** options T1, T2 and T3 for the comparative test.
- **New item 13 (implementation):** options I1 and I2.

**New expert questions:**
6. T1, T2 or T3, and the Diebold-Mariano lag L?
7. I1 or I2, and if I2, is performance-level validation against Zhuang (2011) sufficient?
8. How should the consistency-test gate handle the known Poisson bias for clustered models?
