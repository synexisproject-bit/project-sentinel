# Amendment 4.2 source inventory: GEONET station subset

Project Sentinel, Block 2. Prepared 2026-12-11, revised 2026-12-12 before first commit to add the GEONET page terms, the citation DOI and the approval correspondence (G1, G5, G7; finding F4 rewritten; F5 added).

**Status: working note. Locks nothing.** It records which sources the station-subset amendment will rest on, and what each must settle, before any subset rule is drafted. Under the source-reading rule (ledger row 29), every source marked "read in full: no" is read from the original before the draft cites it.

## 1. What the registration requires of 4.2

The OSF registration (10.17605/OSF.IO/H5MD2) and Block 1 Addendum section 8 fix the scope:

- **Three items:** subset size, spatial distribution criterion, selection method.
- **Timing:** filed before any bulk retrieval begins, "so that the selection is recorded rather than reconstructed afterwards."
- **Pool:** 1,313 of the 1,322 located GEONET stations fall inside the testing region.
- **Archive:** GRJE_3.02, full-day files, Compact RINEX 3.0 wrapping RINEX 3.02, GPS observables C1C, L1C, C2W and L2W (D13).
- **Volume:** the full network over the window is about 7.4 TB. Block 1 D13 records a working estimate of 100 to 200 stations, 570 GB to 1.1 TB, and roughly 50 to 100 km mean spacing. That estimate is a planning figure and has not been registered as the rule.
- **Related registered rules 4.2 must respect:** bins where TEC is undefined revert to the benchmark rate, with no imputation; station outages are identified from the maintenance records supplied with the archive; station coverage and the share of bins and target events with undefined TEC are reported.
- **Access window:** authorized 2026-09-14, valid through 2027-03-31. Retrieval is paced, from a single registered IP address, under GSI terms on automated collection.

## 2. Five findings that shape the draft

**F1. The subset limits which TEC specifications remain possible, and those are chosen later (the predictor amendment).** Published GEONET methods differ sharply in the station density they need:

- Otsuka et al. 2002 builds 0.15 by 0.15 degree absolute TEC maps from more than 1,000 receivers at about 25 km spacing, with a 30 degree elevation cutoff and a 400 km shell. It states that only a dense network yields such a map. It also treats each receiver as covering roughly a 1,000 km surrounding area for bias estimation.
- Ma and Maruyama estimated satellite and receiver biases from about 209 GEONET receivers, with TEC assumed uniform within 2 by 2 degree cells and a 400 km shell. On one test day, a single-receiver variant matched the network biases within plus or minus 2 ns for 93 percent of receivers, with errors growing toward lower latitudes. This is a published precedent that bias estimation works at roughly the subset size in D13.
- Correlation-based GEONET precursor methods (the Iwata and Umeno line of work) compare each station against its nearest neighbours, reportedly the 30 nearest. A 100 to 200 station subset would rule them out.
- Day-scale methods such as Kon et al. 2011 (Japan) and Liu et al. 2004 (Taiwan) were built on global ionosphere maps or sparse receivers, so they place little demand on station count.

Consequence: the predictor amendment's candidate shortlist, at least each candidate's station requirement, has to be known before 4.2 locks. Options:

- **A.** Shortlist the two predictor specifications first, then size the subset to support both. Recommended: it is the only order that keeps the later choice open on purpose.
- **B.** Size the subset for the most density-hungry plausible method. Safer, but may breach the GSI volume terms.
- **C.** Lock a sparse subset now and accept that dense-neighbourhood methods are excluded. Fastest, and the exclusion is stated in 4.2.

**F2. Selection must use no information that correlates with 2016 to 2023 seismicity.** Placing stations by proximity to target epicentres is the obvious leak. A subtler leak is choosing stations by data completeness or outage history inside the window, because damaging earthquakes can cause outages near the events being scored. Proposed whitelist of selection inputs:

- station coordinates and the official region file;
- station presence on a single reference day at the start of the archive, before any target event;
- a random seed recorded in the amendment, if the method is randomised.

The maintenance list stays out of selection and is used only for the registered outage handling. A fixed subset with no adaptive substitution follows from the same logic. Any replacement rule must be fixed in 4.2 and use only whitelisted inputs.

**F3. The retrieval span needs a decision.** A running-baseline predictor (Kon et al. 2011 uses a 15-day backward running mean) has no baseline for the first days of 2016 unless earlier data is retrieved. GRJE_3.02 begins in 2016, and stitching in GR_2.11 for late 2015 would reintroduce the tree-boundary artefact that D13 was chosen to avoid. 4.2 should state the exact first and last dates retrieved, how a baseline warm-up is handled, and every product retrieved: observation files, the daily navigation archives, the PCV directory, and the maintenance list.

**F4. The GSI terms set no numeric volume limit.** The terms of service on the GEONET English page (read in full 2026-12-12, G1) say, at clause 4(2): "it is prohibited to download large amount of data just for collecting data, or to use a data crawler to download data." No size ceiling or rate is stated. Consequences for 4.2:

- The registration's statement that 7.4 TB "exceeds ... the GSI terms regarding data volume" is an interpretation of this clause. 4.2 should quote the clause and state the operative reading: retrieve only the stations, dates and products the registered analysis uses, at a pace set by us and recorded.
- The access request of 2026-09-07 told GSI that retrieval would be "limited to the stations and date range specified in the form." The application form is therefore a binding input. 4.2 must be consistent with what the form declared, or GSI must be told of any change before retrieval. The form and the approval document (`Reply_JosephC.Tulloss.pdf`) are not yet in this record (G1).
- The page states RINEX data are provided at a 30-second interval, which settles the sampling-interval question in G2.

**F5. Dates and hosts need reconciling before the draft.**

- GSI's approval email is dated 2026-09-10 (US Eastern), 2026-09-11 in Japan. The registration says access "was authorized 2026-09-14"; Block 1 D2 records 2026-09-14 as the date SFTP access was verified. The registration conflates the two. The locked text stays as it is; the 4.2 draft states both dates. The "valid through 2027-03-31" term does not appear in the email and is presumably in the approval document, which needs to be located.
- The 2026-12-12 audit lists a Compute Engine VM `geonet-pull` (e2-micro, us-central1-a, stopped, 30 GB disk retained). Its own record shows it was created and started 2026-09-06 and stopped 2026-11-13, so it ran for about ten weeks, and it holds the reserved external address registered with GSI. It is the retrieval host. Block 1 D13 records the station list and maintenance list as "held locally", and neither is in Cloud Shell, so they are most likely on this VM's disk. Before 4.2 can state that no bulk retrieval has occurred, what this VM downloaded, and what sits on its disk and in any bucket, must be inventoried and recorded (G7).

## 3. Source inventory

### Tier 1. GSI primary documents (4.2 rests on these)

| ID | Source | Settles | Status | Read in full |
|---|---|---|---|---|
| G1 | GEONET page terms of service (clauses 1 to 4); the linked GSI Website Terms of Use; the approval email of 2026-09-10; the approval document `Reply_JosephC.Tulloss.pdf`; the application form as submitted 2026-09-07 | Volume and crawler rule (F4); what stations and dates were declared to GSI; validity period; citation condition | Page terms and approval email supplied by JT 2026-12-12. Website Terms of Use, approval document and application form still to locate | page terms and email: yes. Others: no |
| G2 | GRJE_3.02 archive documentation, plus a listing of `/data/` and of the first day of GRJE_3.02 (names only) | Exact archive start date, file naming, sampling interval, station ID convention, the reference-day station list for F2 | JT to supply | no |
| G3 | Station coordinate list (`central_2026_English.pdf`, held locally) and the computation behind "1,313 of 1,322" | The pool, reproducibly. Provenance of the 1,313 figure needs to be located and hashed | Held; provenance to locate | no |
| G4 | `maintenance_list.xlsx` (held locally) | Outage handling only (F2) | Held; hash to record | no |
| G5 | GEONET English page (gsi.go.jp/ENGLISH/geonet_english.html), text supplied by JT 2026-12-12 | Citation DOI for GEONET GNSS data: 10.57499/GSI_GNSS_2025_001. Daily-coordinate products carry separate DOIs (F5: 10.57499/GSI_GNSS_2025_002; F5.1: 10.57499/GSI_GNSS_2026_001) and are cited only if used. D18 closes when this DOI enters the data availability statement in 4.2 | yes |
| G6 | PCV product documentation (`/data/PCV`) | Whether PCV is needed for TEC, which bears on what is retrieved | JT to supply if a README exists | no |
| G7 | `geonet-pull` VM record: creation and last start and stop times, external IP, attached disk contents, any snapshots; any GEONET-named objects in project buckets | Whether the VM is the registered-IP host; a dated statement of everything retrieved from GEONET to date (F5) | VM metadata read 2026-12-12; disk inventory pending | n/a |

### Tier 2. Network description

| ID | Source | Settles | Read in full |
|---|---|---|---|
| N1 | [Takamatsu et al. 2023](https://doi.org/10.1186/s40623-023-01787-7), EPS 75:49 | Over 1,300 stations at about 20 km average spacing. Reports that some stations were relocated over the last 20 years, without dates, and gives no per-year station counts or GEONET equipment-change dates. Station history for 2016 to 2023 therefore has to come from G2 and G4 | yes (publisher page, via fetch tool) |
| N2 | [Tsuji and Yamaguchi 2013](https://doi.org/10.4287/jsprs.52.114), JSPRS 52:114 (Japanese, English abstract) | Abstract states all receivers and antennas of about 1,300 stations were replaced, with GLONASS and QZSS data from 2013-05-10. Supports constant constellation content across the window | no (not read in full) |

### Tier 3. TEC methods: station requirements now, full reads at the predictor amendment

| ID | Source | Station requirement it implies | Read in full |
|---|---|---|---|
| T1 | [Otsuka et al. 2002](https://doi.org/10.1186/BF03352422), EPS 54:63 | Dense network for 0.15 degree maps; 30 degree cutoff; 400 km shell | yes, for the methods points listed in F1 (via fetch tool) |
| T2 | Ma and Maruyama, [Annales Geophysicae 21:2083, 2003](https://doi.org/10.5194/angeo-21-2083-2003) | About 209 receivers suffice for bias estimation | Read the 2002 *Journal of the CRL* version (Vol. 49 No. 4) via fetch tool; the Annales version is not read in full and must be confirmed as the same work |
| T3 | [Saito, Fukao and Miyazaki 1998](https://doi.org/10.1029/98gl52361), GRL 25:3079 | Dense network for TEC perturbation mapping | no (not read in full) |
| T4 | [Tsugawa et al. 2018](https://doi.org/10.20965/jdr.2018.p0535), J. Disaster Res. 13(3):535 | NICT GEONET TEC map products and their network basis | no (not read in full) |
| T5 | [Iwata and Umeno 2016](https://doi.org/10.1002/2016ja023036), JGR Space Physics | Nearest-neighbour correlation; reportedly 30 surrounding stations per centre | no (not read in full) |
| T6 | [Heki 2011](https://doi.org/10.1029/2011GL047908); [Kamogawa and Kakinami 2013](https://doi.org/10.1002/jgra.50118); [Heki and Enomoto 2013](https://doi.org/10.1002/jgra.50578); [He and Heki 2017](https://doi.org/10.1002/2017JA024012) | Station-satellite pairs near the epicentre. The reported anomalies start tens of minutes before the event, inside a 1-day bin, so they are background for the predictor choice and unlikely candidates for a forecast issued before the bin | no (none read in full) |
| T7 | [Kon, Nishihashi and Hattori 2011](https://doi.org/10.1016/j.jseaes.2010.10.005), J. Asian Earth Sci. 41:410 | Global ionosphere maps, 15-day backward running mean, anomalies 1 to 5 days before M6 events in Japan. Low station demand; raises F3 | no (not read in full) |
| T8 | [Liu et al. 2004](https://doi.org/10.5194/angeo-22-1585-2004), Annales Geophysicae 22:1585 | Running-median bounds on GPS TEC, Taiwan. Low station demand | no (not read in full) |
| T9 | [Mannucci et al. 1998](https://doi.org/10.1029/97RS02707), Radio Science 33:565 | Thin-shell mapping reference, for the predictor amendment | no (not read in full) |

### Tier 4. Selection method

| ID | Source | Use | Read in full |
|---|---|---|---|
| M1 | [Stevens and Olsen 2004](https://doi.org/10.1198/016214504000000250), JASA 99:262 | Spatially balanced random sampling (GRTS), one candidate selection method | no (not read in full) |

Deterministic alternatives (one station per lattice cell nearest the cell centre; farthest-point selection) need no literature source, only a precise written rule and a tie-break.

## 4. Decisions the 4.2 draft must make

1. **Size.** Candidates: about 100, about 200 (the Ma and Maruyama precedent), or a number derived from the G1 volume ceiling. Depends on F1.
2. **Spatial criterion.** A: regular lattice, one station per cell. B: spatially balanced random selection with a registered seed. C: farthest-point selection from a registered start station.
3. **Inputs whitelist** (F2), written into the amendment.
4. **Replacement rule.** Default: none, with outages handled by the registered reversion rule.
5. **Retrieval span and products** (F3), checked against what the application form declared (F4).
6. **Pacing and integrity.** Per-file SHA-256 manifest committed as retrieval proceeds. GSI states no rate (F4), so the pace is ours to fix and record, sequential from the single registered IP, with no parallel crawler.
7. **Coupling statement** naming which predictor families the subset does and does not support (F1).

## 5. Questions for the TEC/GNSS reviewer

1. Is a subset of about 200 stations adequate for receiver-bias estimation and a day-scale TEC predictor over the All Japan region, and does the lattice or random design matter for that?
2. Which published day-scale GEONET TEC predictors would a 100 to 200 station subset exclude?
3. How should the baseline warm-up at the start of 2016 be handled without stitching archive trees?
