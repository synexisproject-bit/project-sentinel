# TEC predictor shortlist and its station requirement

Project Sentinel, Block 2. Prepared 2026-12-17; revised the same day before first commit, after a database search (OpenAlex, Consensus) added section 2's last two paragraphs and changed section 4 item 3 and section 5.

**Status: working note. Locks nothing.** It narrows the candidate TEC predictor families before the predictor amendment is drafted, for one purpose now: to fix how many GEONET stations the station-subset amendment (4.2) must support. The predictor itself is chosen in its own amendment.

## 1. What the registration requires of the predictor

- **Timing:** the forecast for each 1-day bin uses only information available before the bin starts. Any TEC anomaly that appears inside the bin it would forecast cannot enter that forecast.
- **Construction:** "the two published specifications it will follow", with shell height and elevation cutoff, fixed before the predictor is built.
- **Missing values:** where TEC is undefined, the forecast reverts to the benchmark, with no imputation.
- **Control:** an S2 time-shifted negative control, with the shift interval fixed in the same amendment.
- **Data:** GRJE_3.02, which begins in 2016.

## 2. What the literature offers

The day-scale literature is contested. No study has tested a TEC predictor for information gain against a calibrated seismicity benchmark, which is what this design adds.

**On the positive side**, the anomaly detectors are simple and well specified:

- [Liu et al. 2004](https://doi.org/10.5194/angeo-22-1585-2004) used one GPS receiver in northern Taiwan. Each local time was compared with the median of the previous 15 days, plus or minus one interquartile range. A day was anomalous when vertical TEC stayed below the lower bound for at least 2 hours between 18:00 and 22:00 local time.
  - They reported such anomalies within 5 days before 16 of 20 M6+ events.
  - There was no formal significance or false-alarm test, and the reported base rates are internally inconsistent.
- [Kon et al. 2011](https://doi.org/10.1016/j.jseaes.2010.10.005) (not read in full) normalized global-map TEC over Japan against a 15-day backward running mean. Superposed epoch analysis showed significant positive anomalies 1 to 5 days before M6+ earthquakes within 1,000 km, for 1998 to 2010.
  - Conference reports from the same group apply storm screening and Molchan error diagrams to this record. They say it holds potentially useful forecast information. No journal paper of that evaluation was found.
- [Le et al. 2011](https://doi.org/10.1029/2010JA015781) (not read in full) report a global positive result for 736 M6+ events.

**On the negative side:**

- [Thomas et al. 2017](https://doi.org/10.1002/2016JA023652) (not read in full) found no significant pre-event change across 1,279 declustered M6+ events worldwide.
- [Dautermann et al. 2007](https://doi.org/10.1029/2006JB004447) is the closest analogue to a dense-network design, using 265 continuous stations in southern California for 2003 to 2004.
  - They subtracted the network-average TEC from each station.
  - They defined anomalies with a ±10-day same-time envelope at two standard deviations.
  - They found anomalies but no significant temporal or spatial association with the San Simeon and Parkfield earthquakes, and about a third of the strongest detections coincided with space-weather activity.

**At shorter lead times:**

- A recent preprint ([Cullen et al. 2024](https://arxiv.org/abs/2401.01773)) differenced 1-degree, 5-minute TEC maps against the previous day. It reports a regional negative anomaly over Japan a few hours before M7+ events, with no global signal and no forecast-skill test.
- The minutes-scale GEONET results of the Heki and Iwata-Umeno lines fall even closer to the event.

Precursors this short mostly fall inside the bin they would forecast, so they cannot drive a forecast issued before the bin. A recent dense-network re-examination of such hours-scale anomalies ([Koyama and Kaneko 2026](https://doi.org/10.1186/s40623-026-02446-3), not read in full) attributes them to travelling ionospheric disturbances and to artefacts of curve fitting.

**Converting an anomaly into a forecast rate also has published specifications.** None of the detector papers above says how much an anomaly should raise the forecast rate. Two recent papers do this for other precursors:

- [Zhang et al. 2025](https://doi.org/10.1029/2025gl117972) (not read in full; corresponding authors include J. Zhuang) add ULF magnetic and CO anomalies to a temporal ETAS model as external excitation terms, near Kakioka, Japan, for 2001 to 2010. Their abstract reports a large probability gain over ETAS alone, and tests significance by refitting with randomized anomaly times, the same logic as this study's S2 control.
- [Biondini et al. 2025](https://doi.org/10.1093/gji/ggaf521) (not read in full) convert alarm-based models to probabilities. They use the observed frequency of target earthquakes inside and outside alarm intervals in a learning period (1990 to 2011), then apply CSEP tests pseudo-prospectively over 2012 to 2023.

Both calibrate on a learning period that precedes the test period.

## 3. Shortlist

Three families fit a 1-day forecast issued before the bin:

| Family | Lineage | Station requirement | Pre-2016 data needed |
|---|---|---|---|
| T-A. Local-time running-median bounds | Liu et al. 2004 | One receiver per area. Any spatially spread subset suffices | 15-day warm-up only |
| T-B. Running-mean normalized TEC, positive anomalies, 1 to 5 day window | Kon et al. 2011, Japan | Originally global maps. A GEONET grid needs only enough stations to fill the grid | 15-day warm-up only |
| T-C. Network-residual envelope | Dautermann et al. 2007 | Enough stations that each station has a regional average to subtract. 265 stations served a single region | About 10 days, two-sided in the original; a forecast version must be one-sided |

Excluded: minutes-scale and hours-scale precursors (section 2), and the nearest-neighbour correlation methods that need full network density.

## 4. Consequences for 4.2

1. **About 200 stations supports every shortlisted family.** None needs full GEONET density. T-C is the most demanding: at about 200 stations spread over the region, a 500 km neighbourhood holds a few tens of stations, so a regional average can be formed. This settles finding F1 of the row 33 note in favour of a subset near the D13 working estimate.
2. **No pre-2016 retrieval is needed for the warm-up.** All three families use a backward window of 15 days or less. Under the registered rule, the TEC predictor is undefined during that window and the forecast reverts to the benchmark. This resolves finding F3 without stitching archive trees. The cost, the first 15 days of 2016 scored on the benchmark alone, is reported.
3. **Calibration is the open question that does reach 4.2.** A published anomaly detector says when an anomaly occurs. It does not say how much to raise the forecast rate. That mapping must be fixed in the predictor amendment, and one of three routes taken:
   - **A.** A fixed gain taken from a published study, which needs no fitting data. No published TEC study supplies one for Japan at M4.0.
   - **B.** Parameters estimated walk-forward inside the window from past bins only, which is pseudo-prospective but starts near the benchmark.
   - **C.** Parameters fitted to a learning period before 2016, as both published conversion methods do (section 2). This needs GEONET data from before 2016, from the older archive tree, and an amendment to the registered data source. The GSI application already declares data from April 2010, so access is not the obstacle. The case against it is the archive change that Block 1 D13 was written to avoid, although here the change would separate learning from testing rather than fall inside the evaluation window.

   Routes A and B keep the registered GRJE_3.02 span. Route C adds a pre-2016 retrieval that 4.2 would have to cover. Because the published conversion methods both use route C, this choice must be settled before 4.2 locks.

## 5. Questions this note adds for reviewers

1. Which of routes A to C is defensible for converting a published anomaly detector into a forecast rate? Is the ETAS external-excitation form of Zhang et al. 2025 suitable in a space-time 1-day setting, and with what learning period?
2. The registration says the predictor follows "the two published specifications", but it has one primary test, a tension recorded at ledger row 25. One reading resolves it: one published anomaly detector plus one published conversion method, making a single predictor. Is that reading defensible, or should it be two detectors?
3. For T-C over All Japan, what neighbourhood radius should define the regional average?
