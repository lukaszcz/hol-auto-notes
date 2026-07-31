# Phase 5 task progress

## 1. Task status

- TASK_01 — done (verified against TASK_01; build and h4pedant pass)
- TASK_02 — done (verified against TASK_02; build and unit selftests pass)
- TASK_03 — done (re-verified against TASK_03; upto-auto build, theory tests, selftests, and h4pedant pass)
- TASK_04 — done (verified against TASK_04; build, decomp selftests, and h4pedant pass)
- TASK_05 — done (re-verified against TASK_05/source files on 2026-07-31; all num seeds, split-shape checks, norm tests, build, selftests, and h4pedant pass)
- TASK_06 — done (verified against TASK_06; replay golden tests, upto-auto build, and h4pedant pass; injection fallback explicitly deferred as allowed)
- TASK_07 — done (verified against TASK_07; forward/tactic replay tests, upto-auto build, and h4pedant pass)
- TASK_08 — done (verified against TASK_08/source files; upto-auto build, public-surface selftests, and h4pedant pass)
- TASK_09 — done (verified against TASK_09; upto-auto build, full num battery, bounded pipeline tests, and h4pedant pass)
- TASK_10 — done (verified against TASK_10; reducer/cache selftests and upto-auto build pass)
- TASK_11 — done (verified against TASK_11; clasimp/aesop wiring, arithmetic selftests, upto-auto build, and h4pedant pass)
- TASK_12 — done (re-verified against TASK_12 and sources on 2026-07-31; all int/real/rat seed slots and split-shape checks pass, standalone Holmake/selftest, parallel-builds core, upto-auto build, and h4pedant pass)
- TASK_13 — done (verified against TASK_13/source files; instance selftests, upto-auto build, parallel-core build, and h4pedant pass)
- TASK_14 — unblocked (not started)
- TASK_15 — blocked (needs 11, 14)

## 2. Next unblocked task

TASK_13.md

## 3. Completion log

- TASK_01 — landed 2026-07-30: core linarith scaffold and build wiring; TASK_01 acceptance criteria verified, including the upto-auto build and h4pedant.
- TASK_02 — landed 2026-07-30: linarithSolve FM core, certificates, decomposition, and unit tests; TASK_02 acceptance criteria verified, including the upto-auto build, all unit selftests, and style checks.
- TASK_03 — landed 2026-07-30: linarithData registry, theorem sets, trace/config plumbing, and persistence tests; re-verified against TASK_03 and code sources, with upto-auto build, theory round-trip tests, selftests, and h4pedant passing.
- TASK_04 — landed 2026-07-30: registry-driven decomposition, polynomial normalization, injection handling, and selftests; TASK_04 acceptance criteria verified, including the upto-auto build and h4pedant.
- TASK_05 — landed 2026-07-31: num seed lemmas, arith-split rules, num instance kit, normalization/divmod tests, and registration wiring; acceptance criteria re-verified against sources, with upto-auto build, selftests, and h4pedant passing.
- TASK_06 — landed 2026-07-31: atom generalization, kernel replay, and golden coverage for all constructors; acceptance criteria verified against sources, with the allowed injection-fallback deferral explicitly recorded, upto-auto build, selftests, and h4pedant passing.
- TASK_07 — landed 2026-07-31: forward and tactic replay with shared by-type disequality splitting; acceptance criteria verified against sources, with permutation and Tactical.VALID tests, upto-auto build, and h4pedant passing.
- TASK_08 — landed 2026-07-31: core public linarith surface and num registration; TASK_08 acceptance criteria verified against source files, with public-surface selftests, upto-auto build, and h4pedant passing.
- TASK_09 — landed 2026-07-31: D59 preprocessing pipeline, configurable/full tactics, and num battery; acceptance criteria verified against source files, with forward no-preprocessing checks, bounded split/divmod tests, upto-auto build, and h4pedant passing.
- TASK_10 — landed 2026-07-31: LINARITH_ss, cached reducer, and lin_arith solver; TASK_10 acceptance criteria verified against source files, reducer/cache selftests, and upto-auto build.
- TASK_11 — landed 2026-07-31: clasimp and aesop unsafe-solver wiring with arithmetic-context selftests; TASK_11 acceptance criteria verified against source files, upto-auto build, and h4pedant.
- TASK_12 — landed 2026-07-31: instances build wiring and int/real/rat seed lemmas and split rules; TASK_12 acceptance criteria re-verified against task/source files, including exact kit shapes, split validation, standalone selftest, parallel-builds core, upto-auto build, and h4pedant.
- TASK_13 — landed 2026-07-31: int/real/rat instance modules, norm-conv contracts, mixed-type batteries, registration checks, and reducer checks; TASK_13 acceptance criteria verified against source files, with instance selftests, upto-auto build, parallel-core build, and h4pedant passing.
