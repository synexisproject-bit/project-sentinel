# GEONET retrieval record to date, and station-pool boundary

Project Sentinel, Block 2, Amendment 4.2 preparation. Prepared 2026-12-12.

**Status: record and decision note. Locks nothing.** It states everything retrieved from GSI's GEONET server up to 2026-12-12, before the station-subset amendment (4.2) is drafted, and records the decision on the station pool's boundary. It also corrects two statements in the 4.2 source inventory (ledger row 33).

## 1. Summary

- **No GEONET observation data has been bulk-retrieved.** Two single station-days of observations exist, both format checks from 2026-09-14.
- **Everything else retrieved is documentation or station metadata:**
  - three station maps;
  - the station maintenance list;
  - 1,322 daily-coordinate (POS) files for 2020, about 11 MB, used to build the station roster.
- **One departure from the GSI application, disclosed here.** The form of 2026-09-07 said "GEONET daily coordinate results are not required." The POS files are daily-coordinate results. They were retrieved on 2026-09-29 to build the station roster.
- **Pool decision: all 1,313 in-region stations stay in the pool (option A).** Eight of them lie outside the latitude and longitude box stated in the application form. Section 4 gives the reasoning.

## 2. Retrieval host

- **Host:** Compute Engine VM `geonet-pull`, us-central1-a, e2-micro, 30 GB disk. It connects from the reserved external address registered with GSI (approval Document No. 83, 2026-09-11). The address itself is held in the private correspondence record, not here.
- **Run history:** created and started 2026-09-06; stopped 2026-11-13. On 2026-12-12 it was started three times, only to carry out this inventory, and stopped after each.
- **Scheduled jobs: none.** No crontab exists for the user or for root, and the only systemd timers are routine system ones.
- **Shell history:**
  - manual SFTP sessions;
  - test runs and one full run of `build_geonet_roster.py`;
  - two uploads to Cloud Storage (section 3);
  - no other scripted or bulk transfer commands.
- **One history line held a credential and was removed on 2026-12-12.** No credential appears in this record.

## 3. Inventory of GSI material

### On the VM disk (`/home/synexisproject`)

| File | Bytes | Date (VM clock, UTC) | SHA-256 | What it is |
|---|---|---|---|---|
| `00010320.20d.gz` | 1,990,651 | 2026-09-14T04:43 | `b5393e1ec7a5d16d6ddf6b5ce0933a423cfc864fe3dcff7d391aaed54a494427` | Station 0001, 2020 day 032. Format check (Block 1 D13) |
| `06040320.20d.gz` | 363,283 | 2026-09-14T04:39 | `dcd5a455c91010a6ae736cb455ecc8f14ebd0cc895cd11f96f7f3f1c62c6414d` | Station 0604, 2020 day 032. Format check |
| `central_2026_English.pdf` | 14,816,226 | 2026-09-14T04:32 | `9e9e7ae2ecfb74c37813e556459b6c54dc1d96f494a3c7cac5c186c084ca2668` | Single-page station map, "GNSS_Station, Central_JAPAN (2026-04)" |
| `north_2026_English.pdf` | 9,252,887 | 2026-09-26T05:03 | `05528f2dc58529ea6c6295cff9c6e8f0ebfc574da7c890701cde391a0e8a67da` | Station map, northern Japan |
| `south_2026_English.pdf` | 13,142,666 | 2026-09-26T05:03 | `6e351f87997f6f7962e38ea2a8f20002411028f91045a8364f6637c8a8397d3e` | Station map, southern Japan |
| `maintenance_list.xlsx` | 578,377 | 2026-09-14T04:32 | `a769f08e5baa982cb2dfd1661a7b7a429e945992c547eb1a83dc811b6ae512f4` | Station maintenance events |
| `history_F51.txt` | 4,809 | 2026-09-26T05:18 | `878340ef14dc73fb6d871d75eeef9ab4833182cbb99481e67b803fda772ef184` | Update history of GSI's F5.1 coordinate analysis (reprocessing dates per period). A product version log, not station equipment history |
| `940077.20.pos.gz` | 7,929 | 2026-09-26T05:23 | `821821cf737d0f2fd0b99eb8c7f9060a5077acdb11e523e2974f2695b8c4f7c9` | One POS file, manual test fetch |
| `pos_cache/` (1,322 files) | about 11 MB | 2026-09-29 | per-file hashes not taken | All `*.20.pos.gz` files in `/data/coordinates_F5.1/2020` |
| `geonet_station_roster.csv` | 305,405 | 2026-09-29T05:44 | `8caf3dd2a153b88611cde403925675ea1f4670833410bd3a7d21616b7e50e9ea` | Roster built from `pos_cache/`. Identical to `data/geonet_station_roster.csv` in the repository |
| `build_geonet_roster.py` | 10,581 | 2026-09-29T05:14 | `0197824e6dc1ad6d32f7c52daf91c5e0b6eb040cbf5a9514e7d0f8b843288fd6` | Roster generator (compared with the committed copy at commit time) |
| `roster_run.log` | 1,159 | 2026-09-29T05:44 | `5b5b4d876851f8bd91b3f0b64d6471d5539bd397e0528807290db2b5f70b9c79` | Log of the full roster run |

**Observation-file search.** A search of `/home`, `/root`, `/data`, `/mnt`, `/opt`, `/srv` and `/tmp` covered every RINEX and Compact RINEX file pattern, GRJE and PCV paths, and navigation archives. It found only the two 2020 day-032 files. The disk holds 3.0 GB in total, and the home folder 143 MB.

**Open point.** A whole-disk search for names containing `.pos` matched 1,581 paths. Of these, 1,322 are in `pos_cache/` and one is in the home folder; the remaining 258 were not inspected. They are outside the home folder, and no observation data carries that suffix, so they do not bear on the statement that no bulk retrieval has occurred. They will be identified at the next VM visit.

### The roster run

The roster run of 2026-09-29 is recorded in `roster_run.log` and the generator source:

- It ran sequentially over one SFTP connection, with a 0.3 s pause between file requests.
- It read the password from Secret Manager.
- It fetched 1,297 files; 25 were already cached from test runs, and none failed.
- It took about 27 minutes, from 05:17:55 to 05:44:52 UTC.

### In Cloud Storage (`gs://synexis-project-sentinel-raw-central1/geonet/`)

| Object | Bytes | Created (UTC) |
|---|---|---|
| `docs/central_2026_English.pdf` | 14,816,226 | 2026-09-26T05:04:01Z |
| `docs/north_2026_English.pdf` | 9,252,887 | 2026-09-26T05:04:01Z |
| `docs/south_2026_English.pdf` | 13,142,666 | 2026-09-26T05:04:01Z |
| `roster/geonet_station_roster_2020_20260929T055346Z.csv` | 305,405 | 2026-09-29T05:53:48Z |

Four objects, 35.78 MiB, and no observation data. The top level of the raw, staging and exports buckets holds no other GEONET folder.

## 4. Station pool and the declared area

**Reproduction of the pool.** The pool was recomputed from the committed roster (1,322 stations) and the authoritative region file, `japan.forecast.nodes`, whose SHA-256 `94f94b19...` matches its manifest. A station is in the region when the 0.1 degree cell containing it is a region cell (cell origin = midpoint minus 0.05 degrees). Result: 1,313 in region, matching the registration. The nine outside are Minamitorishima, Okinotorishima, Chichijima-A, P-Chichijima-A, Hahajima, Ioto1, Ioto2, Minamidaitou and Kitadaitou.

**Declared area.** The application form (2026-09-07) states: "Japan and surrounding sea area, approximately latitude 25 N to 50 N and longitude 125 E to 150 E, corresponding to the CSEP-Japan testing region." The region's cell midpoints span 122.45 to 147.55 E and 23.05 to 46.55 N. Eight in-region stations lie outside the numeric box:

| Site ID | Name | Lat | Lon |
|---|---|---|---|
| 151211 | YONAGUNI-B | 24.447 | 122.939 |
| 950500 | IRIOMOTEJIMA | 24.426 | 123.792 |
| 960751 | HATERUMAJIMA | 24.061 | 123.796 |
| 960750 | ISHIGAKI2 | 24.339 | 124.173 |
| 960749 | ISHIGAKI1 | 24.537 | 124.301 |
| 960748 | TARAMA | 24.642 | 124.692 |
| 960747 | IRABU | 24.828 | 125.171 |
| 950498 | GUSUKUBE | 24.753 | 125.374 |

**Decision (option A): the pool stays at 1,313.** The form defines the area as the CSEP-Japan testing region and gives the coordinates as approximate, so these stations fall within the area as declared. Excluding them would remove every station south-west of Okinawa's main island, in a seismically active part of the region. Two alternatives were considered and not taken: limiting the pool to the numeric box (1,305 stations), and a clarifying note to GSI.

## 5. Corrections and consequences

1. **Row 33 note, source G3.** `central_2026_English.pdf` is a single-page map with no coordinates. The pool's actual source is `data/geonet_station_roster.csv`, built from the 2020 F5.1 POS files (section 3).
2. **Row 33 note, open point on station history.** `history_F51.txt` is a product-version log. Station equipment and relocation history for 2016 to 2023 still has to come from the archive itself and `maintenance_list.xlsx`.
3. **Citation.** The roster's coordinates come from F5.1 daily coordinates, so the data availability statement cites their DOI, 10.57499/GSI_GNSS_2026_001, alongside the GNSS data DOI 10.57499/GSI_GNSS_2025_001.
4. **Selection inputs.** Every roster field describes 2020, a year inside the evaluation window: position, start epoch, and the count of daily solutions (`n_data_rows`). The roster defines the pool only. Under finding F2 of the row 33 note, none of its fields may be used to choose the subset.
