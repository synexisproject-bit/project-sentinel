# Project Sentinel: Repository History Rewrite and Commit Hash Map

Version 1.0 · Filed 2026-11-29 · Joseph Tulloss, The Synexis Project

## Summary

On 2026-07-05 the history of github.com/synexisproject-bit/project-sentinel was rewritten with `git filter-repo` to remove access credentials that had been committed to the repository. The credentials were revoked and rotated as part of the same remediation. Rewriting history changes the identifier (hash) of every commit at and after the first affected commit. Commit dates, authorship and messages were preserved.

As a result, commit hashes cited in documents written before 2026-07-05, including OSF registration 8hvf6, its amendments, and project result documents, no longer resolve in the public repository. This note maps each cited hash to its current equivalent. The complete map written by `git filter-repo` at the time of the rewrite is filed alongside this note as `commit_map_2026-07-05.txt`.

## Scope

- The repository held 78 commits at the time of the rewrite.
- 16 commits preceded the first affected commit and kept their original hashes. These include the Phase 1 pre-registration (`140f369`, 2026-03-06).
- 62 commits received new hashes.
- On 2026-11-29, all 78 current hashes in the map were confirmed present in the public repository.

## Hashes cited in pre-rewrite documents

Times are commit times in UTC.

| Old hash | Current hash | Committed (UTC) | Commit |
|---|---|---|---|
| `f172953` | `40453a6` | 2026-03-18 05:48 | Phase 2 pre-registration |
| `496ebf1` | `78671a2` | 2026-03-26 05:07 | Phase 2 Amendment #1: walk-forward validation and magnitude stratification |
| `2efa7b6` | `6dc1835` | 2026-03-28 05:12 | H1 walk-forward analysis: null result |
| `e618f87` | `a088af4` | 2026-04-11 04:02 | H2 GPS deformation walk-forward: null result |
| `c4e5a02` | `a5c290c` | 2026-04-11 20:23 | Geomagnetic stream pipeline (H4 input) |
| `a50515b` | `aa607a1` | 2026-04-13 21:49 | HAC Round 3 superposed epoch analysis |
| `6b984eb` | `3b570d6` | 2026-04-20 05:15 | Amendment #3 stratified analysis scripts |
| `2209837` | `f604856` | 2026-04-21 04:46 | Amendment #3 stratified analysis results |
| `bfeca65` | `98ef49c` | 2026-05-14 04:03 | Amendment #7 H4 completion note and filed amendment documents |
| `66dd37f` | `dd1594b` | 2026-05-14 04:59 | Amendment #8: Hayward fault exploratory extension |
| `c8cbf9c` | `1ff2a64` | 2026-05-16 06:26 | Amendment #9 omnibus v3 |
| `0d4f77e` | `64f0eef` | 2026-06-17 23:07 | H3 TEC result filed: resolution-limited null |

Notes:
- The Amendment #3 results document cites `6b984eb` as its commit. That is the analysis scripts commit (now `3b570d6`). The results themselves were committed the following day (old `2209837`, now `f604856`).
- The Amendment #3 pre-registration cites `a50515b` (HAC Round 3, now `aa607a1`).
- The H3 filing (OSF Amendment 11) cites `0d4f77e` (now `64f0eef`).
- Any other pre-rewrite hash can be resolved from the full map.

## Verification

Resolve an old hash and inspect its current commit:

```bash
grep '^<old-hash>' docs/commit_map_2026-07-05.txt
git log -1 --format='%H %cI %s' <current-hash>
```

SHA-256 fingerprints of pre-registration documents as committed, reproducible by anyone with `git show <commit>:<file> | sha256sum`:

| Document | Commit | SHA-256 |
|---|---|---|
| docs/phase1_preregistration_v1.docx | `140f369` | `626e25bbbfba084ee7f2166a77804bae6f5414ac30e40d2df10d068622179a69` |
| sentinel_phase2_preregistration_v1.docx | `40453a6` | `06e7290644b0aec010b7362658ab4053df62c027aef2107b5a43730e8f1c00e8` |
| preregistration/Sentinel_PreReg_Amendment2_HAC_v2.docx | `8c72c70` | `57d3bebc6867401ddbff2cf124166db052c017ba8e130c2c36d0cd84002812c4` |
| preregistration/Sentinel_PreReg_Amendment3_HAC_v1.docx | `5109838` | `be040fb30c36c1d55cdefb2929ca36e524b1c3812435f86a5c715fed6cddcb80` |

Documents and commit messages written before 2026-07-05 may contain old hashes. Use the map to resolve them.
