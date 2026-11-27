# Six engine fixes — final validation in progress

The integrated deferred implementation recovers all 15 targets in all
12 full corpus repetitions. All four families have no accounting drift.
The independent battery covers 1027 assigned goals and 1650 tactic/goal
pairs: 968 assigned solutions and the 59 existing limitations.

The owner approved deferred view construction and dependency-based
ablation acceptance on 2026-10-03. Completed raw proofs avoid ambient
table construction. Open passes continue residual goals with the same
proof validation, context, invocation budget and remaining rewrite quotas.

Primary parity regeneration remains live; this is a draft.


## Per-phase measurements

| Phase | Recovered | Sets s | List/map s | Classical s | Linarith s |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 52.696 | 155.686 | 4.459 | 6.341 |
| 2 | 4 | 53.703 | 155.995 | 4.431 | 6.374 |
| 3 | 5 | 54.626 | 155.918 | 4.610 | 6.565 |
| 4 | 7 | 53.307 | 157.136 | 4.415 | 6.255 |
| 5/6 final | 15 | 64.710 | 175.735 | 4.673 | 6.646 |

Family values sum per-goal medians over baseline-solved goals;
they are not collection wall times. Phases 3 and 4 retained three
and four accepted advisory timing alerts respectively.

## Final performance against the immutable baseline

References are advisory. M1 is milliseconds per call, obtained from
100-call batches; M2 and M3 are milliseconds per operation.

| Metric | Baseline ms | Final ms | Advisory ms |
| --- | --- | --- | --- |
| M1/asm | 16.611 | 0.489 | 30.723 |
| M1/asm_50 | 16.377 | 0.734 | 31.214 |
| M1/auto_mem | 13.084 | 16.037 | 25.143 |
| M1/auto_mem_50 | 54.495 | 28.649 | 71.683 |
| M1/auto_trivial | 12.445 | 2.587 | 16.327 |
| M1/auto_trivial_50 | 49.245 | 22.378 | 64.473 |
| M1/clarsimp | 0.578 | 0.487 | 1.659 |
| M1/clarsimp_50 | 42.787 | 19.250 | 56.270 |
| M1/filtered_asm | 11.450 | 0.473 | 16.356 |
| M1/filtered_asm_50 | 11.552 | 0.720 | 15.194 |
| M1/filtered_cs_auto | 16.066 | 1.814 | 21.008 |
| M1/force | 6.782 | 2.569 | 14.146 |
| M1/force_50 | 54.367 | 27.357 | 71.488 |
| M2/first_asm | 16.471 | 19.781 | 26.626 |
| M2/first_auto | 23.206 | 30.643 | 34.354 |
| M3/conversion/augment | 0.020 | 0.042 | 0.121 |
| M3/conversion/derive | 31.250 | 39.094 | 40.648 |
| M3/conversion/next_auto | 22.648 | 23.168 | 30.020 |
| M3/rewrite/augment | 0.022 | 0.061 | 0.124 |
| M3/rewrite/derive | 31.268 | 38.704 | 41.341 |
| M3/rewrite/next_auto | 23.477 | 23.380 | 112.527 |

The measured eager alternative added about 0.79 seconds and 267527
normalization charges per process. Deferred construction avoids paying
that work for completed raw calls and still builds the complete table
when unresolved work needs it.

Selftest totals include all added checks; no added-check time is subtracted.

| Suite | Baseline s | Final s | Advisory s | Outcome |
| --- | --- | --- | --- | --- |
| auto-aesop | 30.356 | 45.325 | 41.530 | 3/3 pass |
| auto-benchmarks | 397.294 | 421.686 | 526.647 | 3/3 pass |
| auto-blast | 26.054 | 30.516 | 36.600 | 3/3 pass |
| auto-clasimp | 19.958 | 34.695 | 27.817 | 3/3 pass |
| auto-classical | 29.807 | 32.993 | 40.159 | 3/3 pass |
| auto-linarith | 12.607 | 15.383 | 18.482 | 3/3 pass |
| auto-linarith-instances | 9.652 | 10.954 | 14.790 | 3/3 pass |
| auto-order | 5.552 | 6.826 | 10.865 | 3/3 pass |
| auto-rules | 13.302 | 16.412 | 19.305 | 3/3 pass |
| auto-seeds | 23.413 | 29.936 | 33.176 | 3/3 pass |
| simp-src | 5.339 | 8.541 | 10.472 | 3/3 pass |

Required builds all pass. Changed-source build time has no deadline
derived from a cached baseline. Writable HOL4_SCRATCH supports the
documentation build in this sandbox.

| Build | Observed s | Outcome |
| --- | --- | --- |
| routine | 110.351 | pass |
| upto-auto | 923.068 | pass |
| full | 56.667 | pass |

## All recovered targets

| Goal | Final median s | Final maximum s |
| --- | --- | --- |
| set_L1952_pairwise_insert | 0.505 | 1.663 |
| set_L1967_pairwise_image | 0.585 | 0.622 |
| set_L70_CollectI | 0.093 | 0.095 |
| set_L73_CollectD | 0.090 | 0.091 |
| set_L988_ball_imageD | 1.057 | 1.080 |
| list_L2412_hd_drop_conv_nth | 0.178 | 0.209 |
| list_L2810_zip_map2 | 0.199 | 0.200 |
| list_L3093_list_all2_conv_all_nth | 0.491 | 1.043 |
| list_L3485_upt_conv_Cons | 1.158 | 1.159 |
| list_L3506_hd_upt | 1.096 | 1.128 |
| list_L3509_tl_upt | 1.138 | 1.159 |
| list_L8187_list_all_Cons_iff | 2.015 | 2.038 |
| list_L8195_list_ex_Cons_iff | 2.080 | 2.522 |
| map_L730_ran_map_upd_Some | 1.585 | 1.603 |
| map_L776_ran_map_of_zip | 1.131 | 1.161 |

## Timing and work observations

The final comparison has 25 advisory timing alerts
and 33 separately attributed work-counter differences.
Shared load, occupied cores, different concurrency and inconclusive
timing attribution are accepted. No quiet rerun, timing sign-off or
extra sample collection is required solely to clear these alerts.

- P4 set_L595_UNIV_def: 1.051 > 0.20700000000000002
- P4 set_L687_Int_def: 2.103 > 0.241
- P4 set_L714_Un_def: 1.184 > 0.24000000000000002
- P4 set_L76_Collect_cong: 1.163 > 0.225
- P4 set_L968_image_cong: 1.09 > 0.263
- P4 set_theory_L168: 5.41 > 3.219
- P4 list_L2834_set_zip: 1.196 > 0.4005
- P4 list_L4628_extract_None_iff: 6.295 > 6.205499999999999
- P4 list_L5191_rotate0: 1.089 > 0.232
- P4 list_L5197_rotate_add: 1.119 > 0.266
- P4 list_L8223_list_all_length: 0.844 > 0.3045
- P4 list_L8638_filter_set: 1.199 > 0.3165
- P4 list_L8705_set_relcomp: 1.372 > 0.6435
- P4 map_L420_restrict_map_empty: 1.13 > 0.29300000000000004
- P4 map_L638_dom_minus: 1.154 > 0.3855
- P4 product_type_L1184_sing_Times_sing: 1.143 > 0.384
- P4 product_type_L803_curry_K: 0.214 > 0.20400000000000001
- P4 product_type_L823_scomp_unfold: 0.36 > 0.269
- P4 product_type_L826_scomp_apply: 0.272 > 0.227
- P4 product_type_L921_snd_comp_apfst: 0.263 > 0.229
- P4 product_type_L927_snd_comp_apsnd: 0.258 > 0.23700000000000002
- P4 product_type_L988_bij_swap: 1.037 > 0.23600000000000002
- P6 selftest-src-auto-aesop: 45.32486188504845 > 41.530470181582494
- P6 selftest-src-auto-clasimp: 34.69521040096879 > 27.816654232051224
- P6 upto-auto: 923.0680426303297 > 21.212504217866808

Per-goal samples and counter explanations are retained in
`fixes_perf/phase7-final-validation/performance/per-goal.tsv` and
`fixes_perf/phase7-final-validation/performance/report.json`.

## Mechanism validation and interactions

Each of the six mechanisms has an independent fresh semantic regression
that fails with that mechanism removed and passes when restored.
Eight complete four-family controls/variants cover 8216 assigned
attempts. All use unchanged recipes, exclusions and kernel validation.

| Removed | Observed losses | Observed gains |
| --- | --- | --- |
| F1 | set_L988_ball_imageD, list_L3485_upt_conv_Cons, list_L3506_hd_upt, list_L3509_tl_upt, list_L8187_list_all_Cons_iff, list_L8195_list_ex_Cons_iff, map_L776_ran_map_of_zip | none |
| F2 | set_L988_ball_imageD, list_L8187_list_all_Cons_iff, list_L8195_list_ex_Cons_iff, list_L4628_extract_None_iff, list_L4645_extract_Cons_code, map_L776_ran_map_of_zip | none |
| F3 | set_L1952_pairwise_insert, list_L3093_list_all2_conv_all_nth, map_L723_ran_map_upd, map_L730_ran_map_upd_Some | none |
| F4 | map_L730_ran_map_upd_Some | none |
| F5 | list_L2810_zip_map2 | none |
| F6 | list_L2412_hd_drop_conv_nth | none |

F1 can compensate for F2 on CollectI/D. Paired diagnostics remove that
compensation and make both fail. F2 also supports several F1 views;
F3 and F4 both support ran_map_upd_Some. The final acceptance criterion
records these dependencies rather than requiring an exclusive partition.

Outside the 15, F3-off loses ran_map_upd at a typed candidate limit.
F2-off fails extract_None_iff; extract_Cons_code remains a timeout
observation at both the original 30-second attempt and a separate
120-second diagnostic. Repeated timeouts do not prove a deterministic
dependency. The complete implementation solves these goals.

The inactive F3 shim has 2 work-record differences
and preserves all solved outcomes. Any differences are retained in
the audit; no universal work-counter equality is claimed. The final
private controls differ on two registered limitations: list_all_transfer
records different progress before the same wall-timeout; set_Cons_transfer
reaches the same 1,000,000-unit normalization limit with 249 versus 243
expansions. The main M4 readings are 233 and are a separate input history.

## Coverage, resources and documentation

| Family | Assigned goals | Assigned solved | Battery pairs | Additional AUTO/BLAST/AESOP |
| --- | --- | --- | --- | --- |
| Classical | 25 | 25 | 50 | 0/0/0 |
| Sets | 353 | 345 | 536 | 0/0/1 |
| ListMap | 602 | 551 | 970 | 2/0/2 |
| Linarith | 47 | 47 | 94 | 0/0/0 |

Runs use at most 28 workers with adjustable 24 GB headroom on the shared
machine. Each process has a heap cap, RSS guard and generous operational
watchdog; proof-attempt timers and deterministic work budgets are preserved.

The topical review covers 8125 tracked text files and
371 normalized matching blocks. Selected-placement documentation
describes the raw/residual continuation and preserves the distinct
original-goal fact/rule transport. h4pedant and git diff --check pass;
the examples diff is empty. Corpus statements, recipes, shortfalls,
fact lists, pins and exclusions remain unchanged.
