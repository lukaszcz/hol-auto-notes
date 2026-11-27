# Phase C baseline

The honest baseline, measured 2026-08-21 at level 2, one process per
family, `HOLBENCHNOBATTERY=1`, 30-second budget, with the three Phase C
decisions (D-C1, D-C2, D-C3) in place.  Committed as `44fa809ac`.

| Family | Executable | Solved | Unsolved |
|---|---:|---:|---:|
| Classical | 25 | 25 | 0 |
| Sets | 353 | 275 | 78 |
| List/map | 604 | 346 | 258 |
| Linarith | 46 | 46 | 0 |
| Presburger | 34 | 34 | 0 |
| Algebra | 10 | 8 | 2 |
| **Total** | **1072** | **734** | **338** |

734 of 1,072, and 701 of 1,072 under the strict ambient set -- against
the 1,072 of 1,072 the corpus reported before Phase B derived each
recipe from the recorded Isabelle method string.  The old number
measured the fact list rather than HOL4.

The time and search-work distributions per family are the "Cost of the
solutions" table of `src/auto/PARITY.md`, regenerated with the counts
by `genparity`; that table is the committed form of this measurement
and moves with each re-measurement commit.  Every one of the 338
shortfalls carries a dated record naming a root cause, in
`benchmarks/benchSetShortfalls.sml`,
`benchmarks/benchLibraryShortfalls.sml` or `benchmarks/benchAlgebra.sml`.

The working record of the survey -- what was found, in the order it was
found, including the three defects it exposed and the two open
questions it raised -- is `parity1_phaseC_measurement.md`.  Phase D's
root causes and what each moved are in `parity1_rootcauses.md`.
