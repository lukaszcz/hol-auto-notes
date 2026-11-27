# Phase D root causes

One section per root cause addressed in Phase D of `PLAN_parity_1.md`:
the diagnosis, the change, the evidence that the change is what moved
the number, the goals it moved, and the goals it did not.

Phase D begins after the Phase C baseline (`44fa809ac`): 734 of 1,072
executable goals solved by the assigned tactic, 701 under the strict
ambient set, with 338 shortfalls each carrying a dated record.  The corpus is
run one family per process at `HOLSELFTESTLEVEL=2`; the whole-corpus
run wedges before it finishes.

---

## 1. A blast goal was negated in place and lost its assumption token

`63d95552f`, re-measured in `4664a94bf`.

**Diagnosis.**  A *Goal* formula is a branch's conclusion, not one of
its assumptions, so it carries no assumption token.  When a rule whose
premises carry a goal fired, the goals the branch already held were
negated in place and the negation inherited the missing token.  Every
close that needed its assumption position was refused, and the branch
stayed open on a complementary pair.

**Change.**  Contrapose at that point instead: emit the `ccontr` step,
give the negation a fresh token and an entry at the front of the
assumption model, and restart on the contraposed branch, where the
same rule re-selects.  Both the safe and unsafe rule paths do it.

**Regression test.**  `blast/selftest.sml`, "a parked goal's negation
can close a branch" -- a non-benchmark goal whose only route to a
closed branch is contradicting a goal the branch had parked.

**Moved.**  26 registered shortfalls close: 23 in Sets, 3 in
Product_Type.  760 solved, 727 under Isabelle's own ambient set.

**Not moved.**  The Sets "blast set rule forms" class survives in
three parts, and the split is what the measurement showed: four goals
whose goal is itself the withheld characterisation, six needing a
set-comprehension rule the pred_set seeds do not declare, and a
remainder whose note now says the earlier reading does not apply.

---

## 2. Six Sets shortfalls were diagnosed against a rule form the goals
   do not contain

`6648d1eb6`.  A diagnosis correction, not an engine change, and
recorded here because a wrong shortfall note is a detector-integrity
failure under 1.4.

The goals recorded as needing a set-comprehension rule contain no
comprehension: the translation renders Isabelle's `Collect` as a bare
HOL4 predicate.  What they need is the `x IN P` / `P x` crossing,
which the neighbouring record already names.  No count moves.

---

## 3. Depth-first classical search re-entered a state it had left

`1e27a4777`.

**Diagnosis.**  `DEPTH_SOLVE` consulted `member_node` only when a node
was a solution, so a node repeating one of its own ancestors was
expanded again.  A `FAST` search with the unsafe simp wrapper reaches
that in two steps -- classical negation introduction turns `~t` into
the assumption `t` with goal `F`, `asm_full_simp` rebuilds the
assumption into the goal as `~t` -- and since neither step is idle,
`NCHANGED` is satisfied and the pair alternates for ever.

**Change.**  Drop a state equal to one of its own ancestors.  The
frame stack is already the ancestor chain, and `clasetGoal.equal` is a
stored size and a cached rendering, so the check is a walk of integer
comparisons.  No proof is lost: `expand` is a function of the node, so
the subtree below the repetition is the subtree below the ancestor.

**Regression tests.**  `classical/selftest.sml`, "FASTFORCE closes a
subset between two abstractions" and "FASTFORCE terminates on a
negated equation with a stored implication" -- both non-benchmark, the
second being the state the first's search passes through.

**Moved.**  No count by itself; it is what made the membership
crossing measurable, having been found by the classical trace on the
one goal that crossing regressed.

---

## 4. `x IN P` and `P x` were two atoms

`0c960a9c8`, re-measured in `dabdca0c1`.

**Diagnosis.**  `IN` is a `boolTheory` constant, `IN = \x f. f x`, so
`x IN P` and `P x` are one proposition written two ways.  The
classical normaliser knew beta and eta only, and blast carried `IN`
into the pterm as an ordinary constant.  Isabelle has no such gap: a
set there is a distinct type and `Collect` is a syntactic marker its
`mem_Collect_eq [iff]` keys on.

**Change.**  Membership is the normal form.  `clasetNorm` crosses at
formula positions only, so term positions keep beta-eta.  A variable in
head position is a hole, not a set, so `membership_conv_with` takes the
caller's test for its own holes.  The crossing is split from reduction
by purpose: `reduce_conv` shapes the engine's terms, so a residual goal
comes back written as posed; `normalize_conv` adds the crossing and is
used where two forms are compared.  blast cannot re-derive the crossing
during search, so goal and rule are crossed before they become pterms.

**Regression tests.**  `classical/selftest.sml`, "a rule stated with IN
reaches an applied goal atom" and "an applied rule reaches a goal atom
stated with IN".

**Moved.**  13 goals, all Sets: the ten recorded as membership against
predicate application -- the whole of that class -- two `vimage` goals
downstream of it, and one that had been over budget.  773 solved, 740
under Isabelle's own ambient set.

---

## 5. A1 compared a rule and a goal as written, not under the
   translation's wrappers

`76e921f94`, re-measured in `af11c27df`, pin corrected in `1ca237001`.

**Diagnosis.**  A corpus goal wears the translation's constants and a
library rule wears HOL4's, and `source_lenlex` is `SHORTLEX` by
definition, so a rule that stated a goal through its wrapper was
invisible to A1.  The sweep was also narrower than its own question: it
ran over a recipe's arguments and never over the ambient context, which
every goal is handed and which a seed declaration enters.

**Change.**  `benchLib.theorem_is_goal` compares under the
translation's one-constant definitions, bounded at five unfolding
passes, discarding a reading that collapses to `t = t`.  `benchGuards`
runs the same detector over claset and simpset against a control that
already has the definitions the goal's wrapper needs.

**Moved.**  Six List citations stated their own goals under that
reading and were repaired against the pinned Isabelle commit.  Two
`code_unfold` results leave the executable corpus as translation gaps
(1,072 -> 1,070 goals).  780 solved, 744 under Isabelle's ambient set.

**Not moved.**  This is a detector repair; it tightens what may count,
and the count it yields is the honest one.

---

## 6. Lexicographic transitivity was declared in Isabelle and nowhere
   in HOL4

`27d76a8f6`.

Isabelle gives `lenlex_transI [intro]` at `List.thy:7279`; HOL4 states
`SHORTLEX_transitive` and declares it to no claset, so the seed layer
now does.  Measured neutral in all six families.  It is kept because
Isabelle declares it: a seed earns its place by transplanting a
declaration, and the corpus is a sample of that parity rather than its
definition.

`wf_lenlex [intro!]` is deliberately not transplanted -- a safe
declaration owes `seedAudit` the obligation `WF (SHORTLEX R) ==> WF R`,
which its fixed prover stack does not close.

**Note.**  This rule was in fact inert from the day it landed, for the
reason in section 7, and the neutral measurement above could not have
distinguished a live neutral rule from a dead one.

---

## 7. A rule parameter stated free was rigid

`a9a07caa6`.  Full record in `BUG_rigid_free_parameters.md`.

**Diagnosis.**  HOL4 states a rule's parameters free where Isabelle
stores them schematic: `LENGTH_LT_SHORTLEX` quantifies its two lists
and leaves the relation `R` free.  `clasetRules.form_of` draws pattern
variables from the outer binders alone, so a free parameter was rigid
and the rule matched nothing but a goal spelling that parameter `R`.
Six of the 302 ambient rules were inert for this reason.

**Change.**  `generalise_parameters` binds every free variable of the
conclusion that no hypothesis pins, at the head of
`canonical_rule_with` -- the single point both the claset (`ext_info`)
and blast (`canonical_form_of_measured`) canonicalise through.

**Regression tests.**  `rules/selftest.sml`, "canonical_rule binds a
rule's free parameters" and "a free parameter matches a goal that names
it otherwise".  Both verified ablation-sensitive: with `GENL rigid th`
replaced by `th`, each fails.

**Moved.**  Nothing, by itself: a six-family level-2 sweep with the fix
and without the seeds gives 780, the same count in every family, and
loses nothing.  It is what lets a declared rule match at all, so
section 8 depends on it.

---

## 8. SHORTLEX's length bridge was a theorem in HOL4 and a definition
   in Isabelle

`7b4873340`, re-measured in `7842be7f1`.

**Diagnosis.**  Isabelle defines `lenlex` as the length-then-lex
disjunction, so `lenlex_conv` is free by unfolding and the length facts
never need an attribute.  HOL4's `SHORTLEX_def` is primitive-recursive,
so the same facts are theorems no claset carries, and a search that
unfolds `SHORTLEX` gets the recursion rather than the length
comparison.

**Change.**  Declare both halves in the seed layer, unsafe:
`LENGTH_LT_SHORTLEX` as `intro`, `SHORTLEX_LENGTH_LE` as `dest`.  Read
backwards the first loses the equal-length solutions, so it is no safe
introduction rule.

**Ablation.**  Two full six-family sweeps, engine fix in both: 780
without the seeds, 782 with them.

**Moved.**  `list_L7300_Nil_lenlex_iff1` and
`list_L7304_Cons_lenlex_iff`; nothing lost.

**Not moved.**  `list_L7256_lenlex_conv` needs the lexicographic half
-- `SHORTLEX R xs ys |- LLEX R xs ys` under equal lengths and its
converse -- which nothing in `listTheory` states in a form a claset can
carry.  `list_L7318_lenlex_length` *is* `SHORTLEX_LENGTH_LE`, so A1
withholds from it the rule that would close it; it is recorded under
"characterisation is the goal".  `list_L7570_asym_lenlex` wants the
full characterisation and asymmetry lifted through it.

---

## 9. A set former an instantiation put behind a membership was an atom

`01e5b65b7`.  Full record in `BUG_membership_behind_set_former.md`.

**Diagnosis.**  `IN` is a `boolTheory` constant, `IN = \x f. f x`, so
`item IN (\y. b)` is the beta redex `(\y. b) item` written through
that definition.  Root cause 4 made membership the normal form and
blast crosses everything on the way into a pterm, so a redex *present
in the goal* is reduced on the way in.  A redex an *instantiation*
creates is not: `SET_SUBSET_I` binds its `?s` to a set former and the
premise `x IN ?s` becomes a redex inside the search, where blast's
normalisers reduce a redex spelled `Abs $ x` and nothing else --
`norm`'s application case sees a `Const` head, and `wkNorm` returns any
`Const`-headed term as already in weak head normal form.  The crossing
had moved a class of beta redexes out of reach of blast's own beta
normaliser.  The classical engine never had the gap: `reduction`
carries `member_beta_conv` alongside `BETA_CONV` and runs wherever two
forms are compared.

**Change.**  `blastTerm.membership` recognises `bool$IN`, and the four
normalisers -- `norm`, `normMeasured`, `wkNorm`, `wkNormMeasured` --
reduce a membership in an abstraction exactly where they reduce
`Abs $ x`.  `aconv` is untouched: it reduces neither spelling, and that
symmetry is what keeps the two forms interchangeable everywhere the
search compares them.

**Regression test.**  `blast/selftest.sml`, "blast reduces a membership
an instantiation put behind a set former", on three `SUBSET` goals that
are not benchmark entries.  Ablation-verified: with `membership` stubbed
to `false` and the directory rebuilt, the suite exits 1 and that test is
the only failure.

**Evidence.**  Same probe, same built state, before and after:

    (a) lambda-set on the left of SUBSET   FAILED -> PROVED
    (a) lambda-set on the right of SUBSET  FAILED -> PROVED
    (a) lambda-sets on both sides          FAILED -> PROVED
    (a) control: no lambda                 PROVED -> PROVED
    product_type_L1052_Sigma_mono          FAILED -> PROVED

**Moved.**  `product_type_L1052_Sigma_mono`, and only that goal.  The
fc8 six-family level-2 sweep (2026-08-28) reports drift in `listmap`
alone -- solved 359 against 358 expected, the difference being that
one identifier -- and exits 0 on the other five families.

**Not moved.**  The rest of the "Sigma and Times rule forms" class.
Isabelle states those about the constant `Sigma`, whose claset carries
`SigmaI [intro!]`, `SigmaE [elim!]` and `mem_Sigma_iff [iff]`; the
translation inlines the definition, so the goal that reaches HOL4 is
about `FST` and `SND` of an explicit pair, and several of them need
surjective pairing as well.  A claset rule is about a formula and a
projection is a term, so no rule can bridge it -- and Isabelle's own
`blast`, handed the inlined goal, would not close it either.  That is a
difference in the goal, not in the engine, and the class note says so.

## 10. The decision procedure decided a smaller question when a
simplifier asked it than when a tactic did

**Diagnosis.**  `LINARITH_TAC` reaches the procedure through
`CFG_LINARITH_TAC`, which runs the on-demand search: refute, and on
failure split `-`, `MIN` or `MAX` and try again, augmenting `DIV`/`MOD`
atoms with `DIVISION` facts.  Every other consumer -- the side-condition
solver `linarith_solver` that `clasimp`, `aesop` and the ambient
simpsets install, the `LINARITH_ss` reducer, `CACHED_LINARITH`,
`LINARITH_CONV` and `LINARITH_PROVE` -- reaches it through
`linarithLib.forward_prove`, which did neither.  It generalized first --
`linarithReplay.generalize` replaces every atom that is not a variable
or a literal by a fresh variable, so `x - y`, `MIN x y` and `x DIV 3`
arrived at the refutation as opaque variables -- and then made a single
`linarithReplay.refute` attempt.  The two weaknesses compound: even with
the search restored, generalization leaves it nothing to split.
Isabelle shares `Lin_Arith`'s preprocessing, `nat_diff_split` included,
between the `arith` method and the simproc, so the asymmetry has no
counterpart there.

Measured before the change, on `x < m, n < x |- x < SUC n + (m - SUC n)`:
`LINARITH_TAC` PROVED, `CFG_LINARITH_TAC {split_limit = 0}` failed,
`LINARITH_PROVE` failed; on the subtraction-free `x < m, n < x |-
SUC n <= x` all three PROVED.

**Change.**  `forward_prove` runs the same search the tactic runs, on
the terms as given.  Only an exhausted search -- which raises under the
search's own name, `linarithLib.forward_search` -- becomes a refusal;
every other exception, a malformed instance or a replay that will not
rebuild, propagates, which is what the three "preserves
malformed-instance replay failures" pins and the interrupt pin require.
`linarithReplay.generalize` had no other caller and is deleted with its
unit pin: leaving it exported would claim a role in a path that no
longer has one.

**Regression test.**  `linarith/selftest.sml`, "the forward entries
split MIN like the tactic" and "the simplifier-facing entries split
subtraction like the tactic", the second reaching the reducer and the
solver as a simplifier does.  Neither goal is a benchmark entry.
Ablation-verified in two rounds, because `check` dies on the first
failure: with the generalize-then-refute path restored, round one fails
"the forward entries split MIN" and round two, with that pin held back,
fails "the simplifier-facing entries split subtraction".  Nothing else
failed in either round, and the marker is gone from both files.

**Moved.**  Nothing.  The fc10 six-family level-2 sweep (2026-08-28),
against fc8 on the same corpus, differs in no goal in any family:
classical 24/24, sets 308/350, listmap 335/572, linarith 45/45,
presburger 33/33, algebra 1/7, and every per-goal outcome identical.
Family runtimes are unchanged too (listmap 35m39s against 35m42s), so
the search costs nothing where it now runs.  The four interval-membership
goals whose residual mentions truncated subtraction were the reason to
look here; they are still blocked, so their blocker is upstream of the
arithmetic, not in it.  The defect is real and pinned regardless: one
procedure answering different questions depending on which caller
reached it is a defect whether or not a corpus goal happens to sit on
the difference.

---

## 11. Isabelle's ambient interval, zip and sortedness rules were
undeclared, and the two spellings of an interval never met

**Diagnosis.**  Two causes reached the same class.  The first is a
missing library declaration: `set_upt` (`List.thy:1381`),
`map_fst_zip`/`map_snd_zip` (`1222-1228`), `nth_zip` (`2826-2827`) and
`sorted_upt` (`6208`) are all `[simp]` in Isabelle, and their HOL4
analogues -- `MEM_GENLIST`, `MAP_ZIP`, `EL_ZIP`, `SORTED_GENLIST_PLUS`
-- are declared to no simpset.  The second is a matcher gap.  Isabelle
matches higher-order patterns modulo eta, so one rule reaches a term in
either spelling; HOL4 matches up to alpha and beta only, and the
translation writes a half-open interval as `GENLIST (\offset. start +
offset) count` while the simplifier contracts it to `GENLIST ($+ start)
count` only sometimes.  A rule stated in either spelling therefore
misses half the goals that need it.  The shortfall class "predicate and
set representation" had already named the same gap from the other side:
"the assigned tactic does not identify ... `(\x. t x)` with `t`".

**Change.**  Five seeds -- `MEM_GENLIST_INTERVAL_AUTO`,
`MEM_GENLIST_FROM_ZERO_AUTO`, `MAP_ZIP_AUTO`, `EL_ZIP_AUTO`,
`SORTED_GENLIST_INTERVAL_AUTO` -- each citing the Isabelle line that
declares it, and `boolSimps.ETA_ss` in both derived simpsets,
`clasimpLib.derive_clasimp_ss` and `aesopData.derive_aesop_ss`.  The
pre-existing `GENLIST_RANGE_SUC_AUTO` is restated in the contracted
spelling its goals now arrive in.

**Regression tests.**  `seeds/selftest.sml`, "interval and zip seed
views are usable", six synthetic goals covering both interval
spellings, `MAP SND` and `EL` through a `ZIP`, and `SORTED` of an index
column; `clasimp/selftest.sml` and `aesop/selftest.sml`, "the
clasimpset/aesop simpset matches a rule across an eta step".  The two
matcher pins assert `SIMP_CONV` on the derived simpset rather than a
tactic: measured, the classical search closes an eta-mismatched goal on
its own, so a tactic-level pin does not discriminate.  No goal is a
benchmark entry.

**Ablation.**  ETA_ss commented out in both simpsets: clasimp and aesop
each fail at their new pin and nothing earlier.  All five seeds off:
the seeds pin fails.  Each seed off alone, five separate builds: the
pin fails every time, so no seed is inert.  Restored, markers gone from
sources, all three suites green.

**Moved.**  The fc11 six-family level-2 sweep (2026-08-28) against
fc10: listmap +15 with nothing lost -- the six interval goals
`list_L1384/1388/1392/1396/1400/1404`, the three indexed-list goals
`list_L5140/5144/5163`, `list_L6433_sorted_indexed_from`,
`list_L2904_zip_eq_conv`, `list_L6211_sorted_upto`,
`list_L7954_listrel_iff_nth`, `map_L346_map_add_empty` and
`product_type_L800_case_prod_curry`.  classical, linarith, presburger
and algebra are identical goal for goal.

**Lost.**  `set_L76_Collect_cong`, and only that goal: sets 307 against
308, every other outcome identical.  Its method is `by simp`, which
compiles to a bare `FULL_SIMP_TAC`, and the goal is `(!x. P x <=> Q x)
==> (\x. P x) = (\x. Q x)`.  The simplifier used to rewrite `P x` to
`Q x` under the binder from the antecedent; ETA_ss contracts both sides
to `P` and `Q` first, and a pointwise rewrite then has no application
to act on, leaving `(!x. P x <=> Q x) ==> P = Q`.  Isabelle has no such
loss because its matcher eta-*expands* as readily as it contracts, and
ETA_ss gives HOL4 only the contracting half.  Measured: the ambient
simpset stops at that residual and the same simpset plus `FUN_EQ_THM`
takes the goal to `T`.  Attributed by ablation (fc12, 2026-08-28):
ETA_ss commented out of both derived simpsets with all five seeds left
in place, the whole sets family re-swept -- `set_L76_Collect_cong`
solves again and every other sets goal is unchanged.  The loss is
ETA_ss's alone, not the seeds'.

**Attribution.**  fc12 (2026-08-28) re-swept sets and listmap with
ETA_ss ablated and the five seeds left in place, so fc10 -> fc12 is the
seeds alone and fc12 -> fc11 is ETA_ss on top of them.

| | listmap gained | listmap lost | sets lost |
|---|---|---|---|
| seeds alone | 12 | `list_L3481_upt_Suc_append` | -- |
| ETA_ss on top | 4 | -- | `set_L76_Collect_cong` |

The seeds' twelve are the six interval goals `list_L1384/1388/1392/
1396/1400/1404`, the three indexed-list goals `list_L5140/5144/5163`,
`list_L2904_zip_eq_conv`, `list_L6211_sorted_upto` and
`list_L7954_listrel_iff_nth`.  ETA_ss's four are
`list_L6433_sorted_indexed_from`, `map_L346_map_add_empty`,
`product_type_L800_case_prod_curry` and `list_L3481_upt_Suc_append`.

The last of those is not a gain: `list_L3481_upt_Suc_append` was solved
before this root cause was touched, is lost by the seeds and is
restored by ETA_ss.  The cause is the restatement of the pre-existing
`GENLIST_RANGE_SUC_AUTO` into the contracted spelling.  With ETA_ss
absent the goal keeps its expanded spelling and the residual is exactly
the goal, `GENLIST (\offset. i + offset) (SUC j - i) = GENLIST
(\offset. i + offset) (j - i) ++ [j]`, which the contracted rule does
not meet.  The restatement and ETA_ss are therefore a pair: neither is
sound without the other, and dropping ETA_ss means stating
`GENLIST_RANGE_SUC_AUTO` in both spellings.  ETA_ss's own contribution,
net of that repair, is three listmap goals against one sets goal.

**Detectors.**  `guards` over the seventeen goals whose outcome
changed, all four detectors, against the Phase A baseline: one A1
(`map_L346_map_add_empty`, ambient `option$option_case_def` via
METIS_TAC), four A2 (`parityTranslation$source_indexed_from_bridge` on
`list_L5140/5144/5163/6433`), one A3 (`list_L1388_atLeast_upt` closed
with zero search work) and no A4.  Every one of the six is in the
Phase A baseline already, at the same goal and with the same detail;
`list_L6433_sorted_indexed_from`'s baseline A2 finding was the larger
of the two, since it also named `source_sorted_upt_operator`, which is
gone.  This root cause adds no finding.

`HOLGUARDSGOAL` was added to `guards.sml` to make that affordable: A1
costs upwards of eighty seconds a goal, so a List/map sweep is around
fourteen hours.  It is a selection switch of the same kind as
`HOLGUARDSFAMILY` and `HOLGUARDSLIMIT`, recorded in the report header
like they are; no detector logic is touched.

**Not seeded by recognition.**  `sorted_upt` is `List.thy:6208`, which
the corpus also mines as goal `list_L6208_sorted_upt`.  That goal did
not move: it reaches HOL4 as `sorted_wrt (<=)` where the seed states
`SORTED $<=`, so the seed does not meet it.  The derived exclusion in
`benchLib.prepare_goal` would not have caught it either --
`theorem_is_goal` compares up to alpha and definition unfolding, and
these two spellings differ by more than that.

`list_L6211_sorted_upto` is the near miss and is worth recording.  It
does move, and after `source_sorted_def` and `source_num_upto_def` are
unfolded it reads `SORTED $<= (if upper < lower then [] else GENLIST
($+ lower) (SUC (upper - lower)))`, which is the seed plus an empty
case.  `theorem_is_goal` cannot bridge the `if`, so the derived
exclusion does not withhold the seed, and A1 does not fire either --
but only because A1 asks whether one ambient rule closes the goal
alone, and the empty branch additionally needs `SORTED $<= []`, which
`bool_ss` does not carry.  The seed and one library rule do close it.
Two rules is what the owner-signed detector accepts, so this is
recorded rather than acted on; the margin is one rule wide.  Note also
that the goal's baseline findings were an A2 and two A4s naming
`source_sorted_upt_section`, a lemma minted for this goal alone and
since removed -- the seed is ambient and is used by
`list_L6433_sorted_indexed_from` as well, so it is not that lemma
returning under another name.

---

## Where the number stands

782 of 1,070 executable goals solved by the assigned tactic, 746 under
Isabelle's own ambient set (`src/auto/PARITY.md`, generated
2026-08-27).  288 assigned-tactic limitations, each with a dated
record; 0 accepted scope exclusions; 0 unaccounted source results.

### D-3 selftest goals re-picked to be non-corpus

The first draft of the `seeds/selftest.sml` check asserted
`MAP SND (ZIP (GENLIST ($+ start) (LENGTH xs), xs)) = xs` and two
neighbours.  Those are corpus entries — `list_L5144`, `list_L5163`,
`list_L6433` — with `parityTranslation$source_indexed_from` unfolded, so
under §5 ("a goal that is not a benchmark entry") they were not tests.
Replaced with six consequences that compose a seed with arithmetic, each
measured twice from `src/auto/seeds`:

| goal | with seeds | with the five seeds `Excl`-ed |
|---|---|---|
| zero-start interval membership | solved | residual 2 |
| shifted interval membership | solved | residual 1 |
| membership through the second column | solved | residual 1 |
| indexed first column lands in the interval | solved | residual 1 |
| interval extended past its end stays sorted | solved | residual 2 |
| the same second column, eta-expanded | solved | residual 1 |

Three earlier candidates were rejected by the same measurement because
they are solved with or without the seeds, or by neither:
`SORTED $<= (TAKE k (GENLIST ($+ start) count))` and the SNOC spelling
are unreachable in both worlds, and
`PERM (GENLIST ($+ start) count) ys /\ SORTED $<= ys ==> ys = ...`
leaves `ys = GENLIST ($+ start) count` in both.

`Excl` works through `clasimpLib.AUTO_TAC`, which is what made the
per-goal ablation cheap enough to run on every candidate.

## D-4 "over budget with no residual" is a bucket, not a cause

The class holds 39 ids with the note "the assigned tactic did not
return within the budget".  Re-run at 4x the budget (120 s): 36
TIMEOUT, 2 SOLVED, 1 FAILED.  The description is false for at least
three of them, and uninformative for the rest.

### The two that are genuinely budget-bound

`string_L34_of_char_Char` (97.4 s) and `string_L357_integer_of_char_code`
(97.0 s) return under a 120 s budget.  For these the existing note is
accurate.

### The one that is not over budget at all

`product_type_L1100_Collect_split_mono_strong` FAILS in 0.298 s with

    Exception raised at clasetNorm.align_conclusion:
    the theorem does not prove the target in normal form

Three of `align_conclusion`'s call sites are rule *validation*
functions -- `clasetStep.rule_validation` (:580),
`clasetStep.exact_rule_validation` (:602) and the `try_forward`
validation (:877) -- which run after the search has already committed
to a step.  The two rejectable sites (`assumption_thm` :48,
`supplied_major_thm` :70) both wrap the call in `handle HOL_ERR _` and
re-raise a domain failure, so a bare `align_conclusion` error escaping
to the top means search and replay disagreed about a step, not that a
step was declined.  A bare `FASTFORCE_TAC []` on the same term fails
with plain NO_TAC, so the disagreement needs the ambient context.

### The upto cluster: HOL4's conditional congruence is the strong one

`list_L3635_upto_empty`, `L3638_upto_single`, `L3641_upto_Nil` and
`L3646_upto_rec1` all rest on `source_upto`, a self-recursive
conditional definition, supplied by the recipe `by(simp add:
upto.simps)`.  `SIMP_CONV` on the real goal terms with the definition
as the only rule:

| simpset | `j < i ==> source_upto i j = []` |
|---|---|
| `bool_ss` | diverges (420 s timeout) |
| `bool_ss ++ split_ss` | diverges |
| `clasimp_ss` | diverges |
| `bool_ss`, CONG dropped, weak cond congruence, no IMP_CONG | returns unclosed |
| `bool_ss`, CONG dropped, weak cond congruence + IMP_CONG | `T` |
| `clasimp_ss`, same swap | `T` |

So `split_ss` is exonerated and the clasimpset is not special: plain
`bool_ss` loops.  The variable is the congruence.  `boolSimps.CONG_ss`
carries `COND_CONG`, the strong form, which rewrites the else-branch
under the negated condition; on a self-recursive conditional that
re-exposes the recursive call under an ever-growing assumption set and
the descent never stops.  Isabelle declares `if_weak_cong` as the
default congruence and leaves `if_cong` opt-in, which is why `simp add:
upto.simps` terminates there.

Dropping the whole CONG fragment also drops `IMP_CONG`, which is why
the fourth row terminates without closing: no context, so the guard is
never decided.  Keeping `IMP_CONG` and weakening only the conditional
congruence closes the goal outright.

The other two goals in the cluster do not close under the swap alone:

    L3646_rec1 -> i <= j ==> (if j < i then [] else i::source_upto (i+1) j)
                             = i :: if j < i + 1 then ...
    L3641_nil  -> (if j < i then [] else i::source_upto (i+1) j) = [] <=> j < i

They terminate but need arithmetic reaching inside a branch, which the
weak congruence by construction does not deliver.  So the swap is a
termination fix that costs branch simplification; whether the corpus
pays for that is a measurement, and whether src/auto should adopt
Isabelle's arrangement (weak congruence in the simpset, branch context
recovered by if-splitting) is an owner decision.

### D-5 the crossing was not confluent, and the index is a second defect

`align_conclusion` compares a proved theorem against its target under
`normalize_conv`.  Instrumenting its error branch on
`product_type_L1100_Collect_split_mono_strong` printed

    ALIGNDIAG target'  = UNCURRY v_P0 (x',y)
    ALIGNDIAG concl'   = (x',y) IN UNCURRY v_P0

so the two sides were one proposition in two spellings and the normal
form did not identify them.  The partition in `clasetNorm.formula` was
incomplete:

  - `atom` crosses `s t` into `t IN s` only when `s` is a variable that
    is not a hole;
  - `shape`'s `IN` case uncrosses `t IN s` into `s t` only when `s` is
    an abstraction.

For every other `s` -- a compound like `UNCURRY P`, or a hole -- both
spellings are fixed points, so one term has two normal forms.  Making
the `IN` case the exact inverse of `atom` (keep membership only where
`atom` would produce it, unfold everywhere else) completes the
partition.  `product_type_L1100_Collect_split_mono_strong` goes from
FAILED in 0.298 s to solved in 0.323 s.

That is one root cause.  The probe turned up a second, in a different
mechanism, which is *not* fixed here.  `clasetStep` looks a goal atom
up in an index keyed on the rules as stated, and tries three spellings
(`clasetStep.sml:386-393`): as posed, `membership_conv`, and
`applied_conv`.  For a compound set none of the three ever produces
`t IN s`, so a rule *stated* with `IN` over a compound set is
unreachable by index:

    rule: !x. member_q x ==> member_x IN member_f member_p
    goal: member_f member_p member_a
    safe_step -> NONE

while the mirror image (rule stated applied, goal stated with `IN`)
does reach it, because `applied_conv` supplies the applied spelling.
The lookup comment says each lookup is made "in both spellings"; it is
not, because `membership_conv` is a canonicaliser and not a total
crossing.  The fix is a total crossing dual to `applied_conv` -- a
spelling nothing normalises to -- used by the lookup.  Next root cause.

### D-5 outcome

Fixed as `57fe0b6a3`.  The first attempt was wrong twice, and the way
it was wrong is the useful part of the record.

Attempt 1 made the `IN` case the exact inverse of `atom`: keep
membership where `atom` produces it, unfold everywhere else.  That
completed the partition and fixed `align_conclusion`, but it also
uncrossed `t IN ?S`, and blast keeps that spelling on purpose for
pattern unification -- `blast reduces a membership an instantiation put
behind a set former` failed.

Attempt 2 narrowed it to compound sets only, leaving both variable
cases alone.  Blast then failed on `BLAST_DEPTH_TAC Union-image`,
because the set rules -- `SET_BIGUNION_IMAGE_I` and the rest -- are
*stated* with `IN` over compound sets like `BIGUNION (IMAGE f C)`.
Canonicalising compound-set membership to the application destroys the
spelling the whole set rule base is written in.  So the membership
spelling over a compound set is load-bearing and cannot be normalised
away in either direction: it has to stay ambiguous.

What shipped therefore changes no normal form at all.
`align_conclusion` tries the normal form first and falls back to
`applied_conv`, which unfolds `IN` at every position and so decides the
case the normal form leaves open.  `applied_conv` was already exported
for callers that have to try both spellings; this is one.  Ablated, the
new test is the only failure in the suite, and the `upto-auto` gate is
green.

### D-4 plan, after reading how the class is actually assembled

`over_budget` (benchLibraryShortfalls.sml:31, 45 ids) is not a class.
It is an orthogonal annotation: `record` appends "(the search did not
return within the budget rather than reporting no proof)" to whatever
class note a listed goal carries.  `over_budget_with_no_residual` (39
ids) is the class for the goals that have no other class.  Six ids are
annotated but classified elsewhere, and were not in the 4x sweep.

The measured facts, against a 4x budget over the 39:

  - 36 do not return.  "Within the budget" is therefore the wrong
    qualification: the budget is not the binding constraint.
  - 2 return -- `string_L34_of_char_Char` and
    `string_L357_integer_of_char_code` -- for which it is exactly right.
  - 1, `product_type_L1100_Collect_split_mono_strong`, did not run out
    of anything; fixed in 57fe0b6a3.

Grouping the 39 by the Isabelle method is suggestive.  Almost every one
hands the simplifier a defining or converting equation:

    upto.simps, upt_rec, upt_conv_Cons     self-recursive conditionals
    foldl_conv_fold + foldr_conv_fold      both directions in one method
    set_conv_nth, in_set_conv_nth          introduce an existential
    disjnt_def, extract_def, ran_def,      plain unfolds
    distinct_adj_def, of_char_def, set_nths

Only the first line is established, and only for `upto`.  `upt_rec` is
the same shape -- `[i..<j] = (if i < j then i # [Suc i..<j] else [])` --
so the three `upt` goals are the cheap next measurement: run them
through the congruence variants of the probe and see whether they
diverge under the strong congruence and terminate under the weak one.

So the edit is:

  1. drop `product_type_L1100_Collect_split_mono_strong` (solved);
  2. split the verified congruence divergences out of
     `over_budget_with_no_residual` into their own class naming the
     mechanism;
  3. re-word the `over_budget` annotation so it says what was measured,
     and keep it for the two string goals it is true of.  The other six
     annotated ids need measuring before they can be re-worded.

Nothing here is a threshold or a pin; it is what the report says about
goals it already counts as unsolved.

### D-4 correction: the `upt` goals are not the `upto` shape

The recorded plan proposed the three `upt` goals
(`list_L3485_upt_conv_Cons`, `list_L3506_hd_upt`, `list_L3509_tl_upt`)
as the cheap next congruence measurement, on the reasoning that
Isabelle's `upt_rec` has the same self-recursive conditional shape as
`upto.simps`.  That is true of the *Isabelle* definition and false of
the HOL4 goal.  `upto` is translated as a constant,
`parityTranslation$source_upto` (benchListNumeric.sml:33), so its
defining equation is a self-recursive conditional and `COND_CONG`
descends into it.  `upt` is not a constant at all: the translation
inlines it as

    (\b_upt_start b_upt_end.
       GENLIST (\b_upt_offset. b_upt_start + b_upt_offset)
         (b_upt_end - b_upt_start))

(benchListCorpus.sml:845), which has no conditional and no recursion.
Whatever stalls those three, it is not the congruence.  They need
measuring as their own cause, and step 2 of the D-4 plan has no cheap
gate left: the congruence class can only be split on divergences that
are actually verified through the probe, which so far is `source_upto`
alone.

### D-4 correction: the annotation overlaps seven ids, not six

`over_budget` holds 45 ids, `over_budget_with_no_residual` 39, and the
overlap is 38 — so **seven** ids carry the annotation while being
classified elsewhere (the earlier note said six):

| id | class it is in |
|---|---|
| `list_L1460_split_list_propE` | `instantiated_fact_citation` |
| `list_L1484_split_list_first_propE` | `instantiated_fact_citation` |
| `list_L1511_split_list_last_propE` | `instantiated_fact_citation` |
| `list_L2576_dropWhile_id` | `instantiated_fact_citation` |
| `list_L3417_foldl_cong` | `congruence_rules` |
| `product_type_L1031_SigmaE` | `sigma_and_times_rule_forms` |
| `product_type_L1109_split_paired_Ball_Sigma` | `sigma_and_times_rule_forms` |

For these the annotation is a second claim about a goal that already
has a named cause, and it is the claim measurement contradicted for 36
of the 39 in the residual class.  Each has to be timed before its
sentence can be kept or dropped; none of the seven has been.

### Sequencing: the record edit has to precede the report run

`parityLib` counts shortfalls by cause when it writes the report
(`count_cause`, parityLib.sml:7 and :196-201), so `PARITY.md` is a
function of the shortfall lists as well as of the measurements.
Measuring first and editing afterwards therefore costs a second
three-hour run.  `product_type_L1100_Collect_split_mono_strong` is
verified solved (0.301 s), so its record has to go regardless of what
else the run turns up; removing it first makes one run enough unless
the fix rippled further, and if it did, that run reports it anyway.

### D-5 defect 2 applied, untested

`crossed_conv` is in the tree but nothing has been compiled: the
corpus run holds the build.  What changed:

- `clasetNorm.sml` — the traversal takes a `total` flag.  Only `atom`
  reads it: non-total crosses an application of a non-hole *variable*,
  total crosses any boolean application whose *head* is not a hole, so
  a compound head like `f p` crosses too.  `shape` and `binder` only
  pass it down, which keeps `x IN (\y. b)` reducing in both modes --
  that is a beta redex written through `IN`, not a spelling choice.
- `clasetNorm.sig` — `crossed_conv` exported next to `applied_conv`.
- `clasetStep.sml` — the lookup's `forms` gains it, and the comment's
  "both spellings" claim is qualified with why two total spellings are
  needed to make it true.
- `classical/selftest.sml` — the mirror of the test committed with
  defect 1: rule stated `!x. member_q x ==> x IN member_fp`, goal
  `member_fp member_a`.

`membership_conv_with` keeps the non-total traversal, so blast is
untouched -- which matters, because its set battery fails if the
compound-set membership spelling is canonicalised away.

To do once the build is free: `Holmake` + `./selftest.exe` in
`classical/`, then the §1.5 ablation, then the `upto-auto` gate.

### D-5 ripple: three goals, one shape

The corpus run reached the end of the List/map battery and then raised
`listmap: solved/shortfall drift` rather than writing the report, so
`genparity` is the integrity gate as well as the generator: it refuses
to produce a report whose records contradict the measurement.  The
drift was two goals beyond the one already removed:

| id | class it was recorded in |
|---|---|
| `product_type_L1094_Collect_case_prodD` | predicate and set representation |
| `product_type_L1097_Collect_case_prod_mono` | simplification and search reports no proof |
| `product_type_L1100_Collect_split_mono_strong` | over budget with no residual (removed earlier) |

All three are `UNCURRY`-set goals — `v_x0 IN UNCURRY v_A0`,
`UNCURRY v_A0 SUBSET UNCURRY v_B0` — which is the compound set the
crossing left as a fixed point in both spellings.  The classes they sat
in disagreed with each other about why, and one of them
(`predicate and set representation`) names the mechanism exactly: "the
assigned tactic does not identify ... `x IN P` with `P x`".  Nothing
outside that shape moved: the solved set grew by exactly these two and
lost nothing.

### D-5 closed

`57fe0b6a3` (align), `ea55a250c` (lookup), `e305b354a` (measurement).
Corpus: List/map 374 -> 377, total 797 -> 800, EngineLimitation
273 -> 270.  The full run is clean -- `drift=0`, no goal lost.

The three goals' records had sat in three different classes with three
different explanations, and only `predicate and set representation`
named the mechanism.  That is a caution about the other classes: a
class is a hypothesis about a cause, and the two "over budget" and
"reports no proof" wordings are the ones that can absorb a goal whose
real cause is elsewhere.

## D-6: the claset's set equality was introduction-only

RC-1's first isolated cause.  `pred_setAutoSeed` exports Isabelle's
`equalityI` as `pred_set.SUBSET_ANTISYM` (safe intro) and nothing for the
elimination direction.  Isabelle's `Set.thy` also carries
`equalityCE [elim]` -- `A = B ==> (c IN A ==> c IN B ==> P) ==>
(c NOTIN A ==> c NOTIN B ==> P) ==> P` -- in its *default* claset
(`equalityE` is `[elim?]`, which is why three corpus methods name it
explicitly).  Without the elimination form the claset can only ever
*prove* a set equality, so one among the hypotheses is inert.

Measured, `bin/hol` in `seeds/` with the ambient claset (106 rules):

| goal | baseline | with the rule |
|---|---|---|
| `A UNION B = {} ==> A = {}` | no (0.006s) | PROVED (0.004s) |
| `A INTER B = A ==> A SUBSET B` | no (0.003s) | PROVED (0.004s) |
| `POW X = {Y} <=> X = {} /\ Y = {}` | no (0.004s) | no (3.524s) |
| `DISJOINT A B ==> DISJOINT B A` | no (0.000s) | no (0.001s) |

The millisecond baselines are the diagnosis: blast was not running out of
budget, it had nothing to do.  `Pow_singleton_iff` going 4ms -> 3.5s is the
search engaging for the first time and then failing on a further cause;
`disjnt_sym` is untouched because `DISJOINT` has no ambient
characterisation at all (a separate cause, and the `disjnt` shortfall
class already names it).

Two shapes were tried.  The dest form `s = t ==> !x. x IN s <=> x IN t`
diverged: it fires on every set equality anywhere and the search does not
come back.  The CE form is directed -- `item` is left to unification with
the branch -- and is also the rule Isabelle actually ships.

Landed as `SET_EQUALITY_CASES_AUTO[elim]` in
`seeds/pred_setAutoSeedScript.sml`.  `set_L551_equalityCE` is itself a
corpus goal (already solved), so rule A1 will withhold the seed from it;
it does not depend on it.

Ablation: dropping the `[elim]` attribute (theorem kept) leaves the seeds
selftest at 20 OK / 1 FAILED, the new test and only it; restored, 21 OK /
0 FAILED.

### Probe pitfall worth keeping

A probe that does `load "pred_setAutoSeedTheory"` before `load "clasimpLib"`
sees **none** of the seed's claset rules -- 47 rules instead of 106.  The
`[iff]` claset views are installed by a hook `clasimpLib` registers at its
own load time, so a seed theory loaded first replays its deltas into
nothing.  An earlier probe read that as "the seed does not reach blast"
and contradicted the Phase C measurement; the load order was the whole
difference.

### D-6 ripple: three of the seven disjnt goals

The re-measurement moved exactly three goals and lost none:
`set_L1979_disjnt_iff`, `set_L1994_disjnt_subset1`,
`set_L1997_disjnt_subset2` -- all from the `disjnt` class, none from
`blast set rule forms`, which is where the rule was aimed.  `DISJOINT`
unfolds to `X INTER Y = {}`, so every goal in that class ends up
reasoning about a set equality, and three of them needed only to read
one.

The four that stayed were re-measured through the harness's own driver
(`focus.exe`, `HOLBENCHOVERRIDE` set to the goal's own method) rather
than through a hand-built tactic:

| goal | method | outcome |
|---|---|---|
| `set_L1988_disjnt_insert1` | simp | residual `{x \| (x = a \| x IN X) /\ x IN Y} = {} <=> a NOTIN Y /\ {x \| x IN X /\ x IN Y} = {}` |
| `set_L1991_disjnt_insert2` | simp | residual of the same shape |
| `set_L1976_disjnt_commute` | auto | timeout |
| `set_L2003_disjnt_Un2` | auto | timeout |

A hand-built probe over `clasimp_ss()` had reported a quite different
residual for the first two -- `X INTER Y = {} /\ a NOTIN Y <=>
a NOTIN Y /\ X INTER Y = {}`, which would have made this a conjunction
ordering shortfall.  The harness's `clean_simpset` reverses fragment
order and installs its own solvers, and under it the intersection is
never rebuilt from the former at all.  The probe's residual was wrong
and the note it would have justified would have been wrong with it.

The two `auto` goals close under a plain ambient `AUTO_TAC [DISJOINT_DEF]`
in seconds but time out under the harness's bounded `CS_AUTO_TAC
{blast = 4, depth = 2}` with its preparation chain.  That gap is a cause
of its own and is not this one; it is not claimed in the class note.

## D-7: the "blast set rule forms" class is three causes, not one

Six of the seventeen report rather than time out; measured through
`focus.exe` with each goal's own method, they split three ways.

**Two never receive the fact their method names.**  `set_L1499_Diff_triv`
and `set_L869_doubleton_eq_iff` are `by (blast elim: equalityE)`, and the
run ends at

    Exception raised at clasetRules.ext_info: Ill-formed elimination rule

`benchNames.sml:65` maps `equalityE` to `pred_set.SET_EQ_SUBSET`, which is
the iff `(s = t) <=> s SUBSET t /\ t SUBSET s`, not an elimination rule.
Isabelle's `equalityE` is `A = B ==> (A SUBSET B ==> B SUBSET A ==> P) ==>
P`.  Four corpus goals cite `elim: equalityE`; three of them end there.
The fourth, `set_L624_UNIV_not_empty`, solves either way, because
`tactic_for Blast` runs its `MATCH_ACCEPT_TAC`/`SET_EQ_TAC`/simplify
preparation before BLAST_TAC builds the augmented claset, and that
preparation already closes it -- the ill-formed rule is only reached when
the search actually starts.  The three that reach it were recorded as
EngineLimitation; the engine was never entered.

**One is a search that comes back empty.**  `set_L1982_disjnt_sym`, blast,
no reconstructible proof.

**Three leave a universally quantified equivalence they cannot use.**
`set_L796_insert_ident`, `set_L872_Un_singleton_iff` and
`set_L875_singleton_Un_iff` all end on residuals of the shape

    x'' IN A, !x. x IN A \/ x IN B <=> x = c  |-  c IN A

Reduced to a goal that is not a corpus entry:

    (!y. y IN A \/ y IN B <=> y = c) ==> z IN A ==> c IN A

    AUTO_TAC   1 residual
    BLAST_TAC  diverges (no answer in 120s)

which settles that this is not the harness's `{blast = 4, depth = 2}`
bound: unbounded, the engine still does not get there.  Instantiating the
universal at `z` and splitting the equivalence is the whole proof.  This
is the next engine root cause and belongs to `blast/`.

## D-8: the name table gave four Isabelle facts an unusable rule shape

The `equalityE` mapping was not alone.  Making it an audit rather than a
single repair -- every corpus recipe argument that carries a claset role
must be installable in that role, checked with `clasetLib.add_rule` over
`empty_cs` -- turned up three more:

| Isabelle name | mapped to | role the method gives it |
|---|---|---|
| `equalityE` | `pred_set$SET_EQ_SUBSET` | `elim:` |
| `set_takeWhileD` | `list$EVERY_takeWhile` | `dest:` |
| `listrel1E` | `parityTranslation$source_listrel1_def` | `elim!:` |
| `le_funE` | `pred_set$SUBSET_DEF` | `elim!:` |

Every one is an equivalence or a premise-free fact where an elimination
or destruction rule was asked for, and `clasetRules.ext_info` rejects the
shape.  Each is now a translation lemma in the rule shape Isabelle
states: `source_equalityE`, `source_set_takeWhileD`, `source_listrel1E`,
`source_le_funE`.  `set_takeWhileD`'s entry was a two-theorem bundle
justified by HOL4 stating the conjunction apart; the single lemma states
it as Isabelle does and the bundle is gone.

The audit lives in the harness's own `selftest.sml` and fails on the
whole set when the mappings are reverted, so it is the regression test
for all four.  It is the general form of the defect: a shortfall record
cannot distinguish "the search could not do it" from "the search was
never handed the fact", and only the second is a name-table error.

## D-9: which branch of an equivalence split is tried first decides the proof

The three `blast set rule forms` goals that leave a residual all leave the
same shape.  Reduced to a goal that is not a corpus entry:

    (!y. y IN A \/ y IN B <=> y = c) ==> z IN A ==> c IN A

`BLAST_DEPTH_TAC` reports no proof at every depth from 1 to 12, in
milliseconds; `BLAST_TAC` runs out of time deepening.  Shape variants
locate the obstruction exactly -- each of these is solved:

    (!y. y IN A \/ y IN B <=> P y) ==> P z ==> z IN A \/ z IN B
    (!y. y IN A <=> y = c) ==> z IN A ==> c IN A
    (!y. y IN A \/ y IN B ==> y = c) ==> z IN A ==> c IN A
    (y IN A \/ y IN B <=> y = c)[z] ==> z IN A ==> c IN A
    (!y. y NOTIN A /\ y NOTIN B <=> y <> c) ==> z IN A ==> c IN A

so it takes all three of an equivalence, a disjunction on one side and an
equality on the other, under a universal, to fail; pre-instantiating the
universal at `z` is enough to solve it.

The binding is the whole difficulty.  `IFF_CELIM_THM` splits the
equivalence into a positive and a negative branch that share the
metavariable the universal introduced.  In the positive branch the only
closure available binds it to `c`, and that leaves a sibling with a
membership in `B` and nothing to close it against.  The binding that
works, `z`, is only offered by the negative branch, which is reached
after the positive one has already committed.

Flipping the two branches of `IFF_CELIM_THM` -- same rule, same safety,
premises exchanged -- solves the goal at depth 4.  It also loses the
mirror-image goal above, which the shipped order proves.  So the engine's
reach here is decided by the order the rule happens to list its branches
in, and neither order dominates.

Two rule-level repairs were measured and both fail:

| claset | hard | mirror | E | insert-ident shape |
|---|---|---|---|---|
| shipped | no proof | solved | no proof | no proof |
| flipped only | solved | no proof | solved | solved |
| both, second one safe | solved | no proof | solved | solved |
| shipped safe + flipped unsafe | no proof | solved | no proof | no proof |

A second safe elimination replaces the first rather than adding an
alternative, and an unsafe one never runs because the safe rule has
already consumed the equivalence.  The choice point is not expressible as
a rule, so the repair belongs to the search: the order in which a safe
rule's sibling branches are attempted is not itself a safe decision when
those branches share a metavariable, and the engine currently treats it
as one.

## D-10: the branch order of a safe split is a choice point (fix)

Owner decision: make the branch order a choice point.  Implemented in
three pieces.

* `clasetRules.PERMUTE_PREMISES_RULE kind order th` restates a rule with
  its canonical premises permuted.  Sound by construction: the premises
  are discharged assumptions, so `apply_assumed` and `discharge_prems`
  in the new order give the same theorem with a different spine.
* `blastRule.rotatePremises k rule` rotates a tableau rule's premises,
  its `hidden_assumptions`, and -- through `PERMUTE_PREMISES_RULE` -- its
  stored theorem.  Permuting the theorem is what makes the change
  replayable at all: `blastReconstruct.perform_with` applies every
  recorded step at goal position 1, so a search that explores siblings in
  a different order must apply a rule that *produces* them in that order.
  There is no goal-rotation step to record (`blast_move_back_step` moves
  an assumption inside one goal, not a goal inside the node), and adding
  one would mean a new step kind in three modules.  Rotating the rule
  needs none: `blastSearch.SafeRule` already carries the rule it applied.
* `blastSearch`'s safe-rule clause retries the split with each sibling in
  the lead when the default order fails and the premises share an unbound
  variable (`sharedLeads`).  Only unbound variables count, so a split
  whose siblings are independent has no order to reconsider.

### Pricing

The first cut left the retry free.  That is measurably wrong: Pelletier
45 stopped solving inside its 30 s budget, because the retry compounds
down the tree -- every `disjE` on a disjunction mentioning a
metavariable doubles, and the doublings multiply.

Reordering is the one part of a safe rule that commits, so it is priced
exactly like an instantiating safe rule: the alternative orders descend
with `lim' - instantiationPenalty rule_count`, and are not attempted when
that goes negative.  A branch can then afford only as many reorderings as
its remaining depth pays for.  With the price in place the whole blast
suite is green again (184 OK, unchanged from the baseline) and both new
goals solve at depth 2.

### Regression test and ablation

`src/auto/blast/selftest.sml` gains two non-corpus goals:

    (!y:'a. y IN A \/ y IN B <=> y = c) ==> z IN A ==> c IN A
    (!y:'a. y NOTIN A /\ y NOTIN B <=> y <> c) ==> z IN A ==> c IN A

both at `BLAST_DEPTH_TAC 2`.  They are mirror images: each is closed only
by the order that loses the other, so a fix that merely swapped the
shipped order would fail the pair.

Ablation (retry call site commented out behind an `ABLATION` marker, rows
temporarily made non-fatal so the sweep could finish): the first goal
reports `solved=false`, the mirror `solved=true`, and every other test in
the suite passes -- 184 OK, no failures, run reaching the last test.
Restored: 186 OK, no failures.

### Corpus impact

Measured at `HOLSELFTESTLEVEL=2` over the whole corpus.  Six registered
shortfalls now solve:

| goal | class it left | elapsed |
|---|---|---:|
| `set_L796_insert_ident` | blast set rule forms | 0.316 s |
| `set_L869_doubleton_eq_iff` | blast set rule forms | 0.188 s |
| `set_L872_Un_singleton_iff` | blast set rule forms | 1.332 s |
| `set_L875_singleton_Un_iff` | blast set rule forms | 1.212 s |
| `set_L1604_Pow_singleton_iff` | blast set rule forms | 0.243 s |
| `list_L3925_set_update_distinct` | indexing through list constructors | 0.400 s |

`blast set rule forms` drops from 16 to 11, `indexing through list
constructors` from 13 to 12.  The remaining eleven set goals are ten
timeouts and one `set_L1982_disjnt_sym`, which reports no reconstructible
proof -- the class note ("no proof on some, no return within the budget
on the rest") still describes them.

The other four families are unaffected: Classical and Sets pass their
accounting unchanged, Algebra's shortfall goals were re-run under
`HOLBENCHSHORTFALLSONLY=1` with no drift, and Linarith and Presburger
carry no non-translation shortfalls to drift.

## D-11: membership in the empty set was not refutable by the search

`benchLib.translation_frag` unfolds `INTER_DEF` in every Simp/Auto/Blast
invocation, so `DISJOINT s t` — whose only characterisation is
`DISJOINT_DEF : DISJOINT s t <=> s INTER t = {}` — reaches the search as
an equality between a set former and `{}`.  Blast failed on the residual
in 0.001s at every depth 2..6: not a budget problem.

Isolating the two directions of that equality showed the asymmetry.  The
intro direction `(!x. x NOTIN s) ==> s = {}` is provable through
`SUBSET_ANTISYM` and `SUBSET_DEF`.  The dest direction `s = {} ==> y NOTIN
s` is not: `SET_EQUALITY_CASES_AUTO` opens the case split, and the branch
carrying `item IN {}` is an atom the search can neither refute nor
decompose, because the ambient claset had no analogue of Isabelle's
`emptyE [elim!]`.  The fact was present only in the simpset, which the
tableau search does not consult.

### Fix

`pred_setAutoSeedScript.sml` exports `NOT_IN_EMPTY` with `[iff]`, giving
the claset its `.__clasimp_iff_elim` form.  One rule, one theorem, no
goal-specific content.

### What was tried and dropped

`IN_GSPEC_IFF` was seeded alongside it, on the reading that the search
also has to cross a set former.  It is not load-bearing: ablating it left
both repaired corpus goals PROVED at the same times (0.007s, 0.023s), so
it was removed rather than kept as an unjustified ambient rule.  Its
seeded form also does not reproduce what the same theorem does when
supplied directly to `BLAST_DEPTH_TAC` — `former dest` is PROVED when
supplied and unproved when seeded — which is an unexplained observation
about how `[iff]` indexes a GSPEC head, not a result this task depends
on.  Recorded for whoever next touches set formers in the search.

### Regression test and ablation

`src/auto/seeds/selftest.sml` gains "membership in the empty set is
refutable by the search": two non-corpus goals under `BLAST_TAC`.  With
the `export_iff` commented out behind an `ABLATION` marker the seeds
selftest exits 1 and exactly that check reports FAILED; restored, it
exits 0 with 24 OK and no marker remains in `src/auto/`.

### Rule form: `[iff]`, `[elim]` and `[selim]` are three different rules

The first fix used `export_iff`.  Measuring the whole corpus showed a
regression: `set_L1979_disjnt_iff`, `set_L1994_disjnt_subset1` and
`set_L1997_disjnt_subset2` went from solved to *timeout*, against
`set_L572_empty_subsetI`, `set_L1976_disjnt_commute` and
`set_L2003_disjnt_Un2` turning green.  Net zero, and every loss a budget
loss rather than a reported non-proof.

Rewriting the seed as a plain `[elim]` theorem changed the trade rather
than removing it (`empty_subsetI` 0.057s and `disjnt_Un2` 10.653s green,
`subset1`/`subset2` retained, `disjnt_commute` and `disjnt_iff` timing
out).  Printing the rules explained why the two are not the same fix:

    iff-form  NOT_IN_EMPTY_probe_elim        Elim safe
    installed pred_setAutoSeed$NOT_IN_EMPTY_AUTO  Elim unsafe

`[elim]` is the *unsafe* attribute in this layer; `[selim]` is the safe
one, and `[iff]` derives a safe elim.  Isabelle's `emptyE` is `elim!`,
so `[selim]` is the faithful analogue, and the `[elim]` measurement was
of the wrong rule.  `[selim]` also drops what `[iff]` added
gratuitously: the harness simpset already rewrites `x IN {}` to `F`
(checked directly), so the `[iff]` rewrite half was a duplicate.

### Which rule causes the loss

Deleting each rule in turn from an `AUTO_DEPTH_TAC {blast = 4, depth = 2}`
run over the four disjnt goals settles it:

| goal | ambient | without `SET_EQUALITY_CASES_AUTO` | without `NOT_IN_EMPTY_AUTO` |
|---|---|---|---|
| `subset1` | timeout 60s | timeout 60s | **0.077s** |
| `subset2` | timeout 68s | timeout 60s | **0.069s** |
| `disjnt_iff` | 0.079s | timeout 60s | 0.079s |
| `commute` | 0.062s | timeout 60s | 0.064s |

The equality split is not the culprit -- it is load-bearing for the wins
and withholding it loses them.  The empty-elim alone turns two 0.07s
proofs into searches that do not return in 300s.  The two rules are only
expensive together, and dropping either costs goals.

### Owner decision, 2026-08-30

Hold the seed; fix the cost first.  D-11's rule is not committed.  The
next root cause is why an eagerly applied safe elim, combined with the
unsafe set-equality split, converts a 0.07s proof into an unbounded
search.  The seed lands together with that fix.  Text held for reuse:

    Theorem NOT_IN_EMPTY_AUTO[selim]:
      !item conclusion. item IN {} ==> conclusion
    Proof
      REWRITE_TAC [pred_setTheory.NOT_IN_EMPTY]
    QED

with the `src/auto/seeds/selftest.sml` check "membership in the empty set
is refutable by the search" over the non-corpus goals
`(s = {}) ==> item NOTIN s` and `(s = {}) <=> !item. item NOTIN s`, both
under `BLAST_TAC`, which fail without it.

**Landed 2026-08-30** on top of the D-12 fix, as the decision directed.
The three losses D-11 caused on its own (`set_L1979_disjnt_iff`,
`set_L1994_disjnt_subset1`, `set_L1997_disjnt_subset2`) were the
cascade cycle D-12 names: the seed denied the search its old route, the
search then handed the goal to the final safe phase, and that phase did
not return.  With the cycle gone the seed's cost is bounded.

## D-12 — safe simplification undoes the cascade's negation step

**Symptom.** `AUTO_TAC`'s final safe phase does not return on
`set_L1994_disjnt_subset1` / `set_L1997_disjnt_subset2`.  Pre-existing:
measured at `TIMEOUT 64.483s` with the D-11 seed withheld, and at
`blast = 0, depth = 0` (so the search stages are irrelevant).

**Root cause.**  `add_safe_simp_wrapper` installed
`safe_asm_full_simp`, which runs under `asm_full_simp_config` with
`imp_rebuild = true`.  `simpLib`'s `rebuild` looks for an assumption
`a` such that `a ==> w` root-rewrites, pops `a` back into the goal and
re-strips; for the ubiquitous `a |- F` shape it yields `|- ~a`.  That
is exactly the inverse of the cascade's safe introduction
`(t ==> F) ==> ~t`.  `clasetStep.safe_steps_at_full` repeats while any
step applies and only stops on a goal-count decrease, so the two form
a two-step cycle that safe saturation never leaves.

Walked with `clasetStep.safe_step` on the wrapped claset:

    step 6  [Wrapper]                     x IN Z, ... |- x NOTIN Y
    step 7  [RuleApplication intro
             |- !t. (t ==> F) ==> ~t]     x IN Y, x IN Z, ... |- F
    step 8  [Wrapper]                     x IN Z, ... |- x NOTIN Y
    step 9  ... identical from here

**Fix.**  `clasimpLib.cascade_simp_config` — `asm_full_simp_base` with
`concl_in_fixpoint = true` and `imp_rebuild = false` — used by
`add_safe_simp_wrapper` only.  Simplification participating in the
cascade normalises in place; the assumption/conclusion split is the
cascade's own.  The top-level passes (`asm_full_simp`, the `clarsimp`
entry) keep the rebuild: they run on a goal, not inside a fixed point.

Scope: the *unsafe* wrapper (`add_simp_wrapper`, `NAPPEND`) offers its
simp as a search alternative, not as part of a fixed point, and is
depth-bounded; it is left alone.

**Regression test** (`src/auto/clasimp/selftest.sml`, not a benchmark
entry): `AUTO_TAC []` on `!x. cycle_q x ==> ~cycle_p x` — a pure
boolean goal, unprovable, where what is asserted is that the tactic
returns within 30s.  Failing-first: red before the fix.

**Ablation**: `imp_rebuild = true (* ABLATION *)` in
`cascade_simp_config` -> that test FAILED; restored -> OK;
`grep -rn ABLATION src/auto/` empty.

**Hypotheses refuted along the way** (each by direct measurement):
interaction with `SET_EQUALITY_CASES_AUTO`; the safe phase or blast
alone; `SUBSET_ANTISYM` cycling against a simpset antisymmetry
rewrite; any single claset safe rule (all 102 deleted, still
diverges); `imp_rebuild` cycling on an arbitrary stripped state (the
cycle needs the `|- F` conclusion the cascade itself creates).

## D-12 — corpus effect

Re-measured 2026-08-30 at `HOLSELFTESTLEVEL=2`, one process per family,
no `HOLBENCHSHORTFALLSONLY`.  classical, list/map, linarith, Presburger
and algebra all returned `exit=0`: the accounting is exact and unchanged.
The sets family, run with the fix and *without* the D-11 seed, solves
319 of 353 — exactly `353 - 34` committed shortfall records.  **The
divergence fix is corpus-neutral**; it removes a non-termination without
moving a single goal.

(The first sets process died `exit=137` at the final goal.  That was a
stale RSS watchdog from earlier in the session, armed at 20 GB while the
run's own `--maxheap 20000` legitimately reaches ~20.5 GB RSS; the kill
is recorded in the guard's own kills log.  All 338 declared goals had
already reported.)

## D-13 — a sound branch-closing rule loses proofs

`NOT_IN_EMPTY_AUTO` (Isabelle's `emptyE`, an `elim!`) was seeded for
D-11 as `[selim]`, the faithful HOL4 spelling.  Measured over the whole
sets family, four declaration forms of the *same theorem*:

| form                         | solved / 353 | vs baseline |
| ---------------------------- | ------------ | ----------- |
| absent                       | 319          | --          |
| `[selim]`  (Isabelle's kind) | 319          | +3 / -3     |
| `[sdest]`                    | 321          | +3 / -1     |
| `[elim]`   (unsafe)          | --           | +3 / -2 (six-goal probe) |

Exactly six goals move, in every form; the other 347 are untouched.
Gained in all forms: `set_L572_empty_subsetI`, `set_L1976_disjnt_commute`,
`set_L2003_disjnt_Un2`.  Lost in all forms: `set_L1979_disjnt_iff`;
`[selim]` additionally loses `set_L1994_disjnt_subset1` and
`set_L1997_disjnt_subset2`.

Attribution is decisive: removing the rule from the claset at runtime
(`clasetLib.remove_rule` under `with_claset`, no rebuild) inverts all six
outcomes.  The D-12 engine fix accounts for none of the drift.

What makes this a defect rather than a tuning question is the search
statistics.  A rule that closes branches should never cost a proof, and
if it did so by blowing the search up the cost would show:

    set_L1994  absent   solved  branches=21 inferences=45 total=68
    set_L1994  [selim]  failed  branches=13 inferences=29 total=44
    set_L1979  absent   solved  branches=97 inferences=149 total=250
    set_L1979  [selim]  timeout branches=88 inferences=141 total=231

The search does *less* work and finds *less*.  The rule prunes a branch
the proof needed.  The goals withhold nothing (`excl = []`), so this is
not an artifact of rule A1; what their recipes do carry is the ~100
unconditional `source_*_def` rewrites every sets goal is given, which is
the open `translation_frag` question.

`set_L1979_disjnt_iff` is lost by every form, and its own assigned
tactic closes it in isolation: `FORCE_TAC [DISJOINT_DEF]` on the bare
goal returns 0 subgoals in 0.008 s with the rule and 0.023 s without,
while `BLAST_TAC` alone diverges past 45 s *without* the rule and
succeeds in 0.030 s *with* it.  The loss appears only once the recipe's
translation rewrites are in play.

### D-13 — owner decision (2026-08-30)

Asked: the D-11 `emptyE` seed measures as a corpus wash in its faithful
`[selim]`/`[iff]` form; how should it land?  Options put were: hold it
and fix D-13 first; land it now and record the three losses as
shortfalls; drop it permanently; or land it as `[sdest]` for +3/-1.

**Decision: hold it; fix D-13 first.**  The seed is reverted.  It is to
land together with the fix for the pruning defect, once it is a strict
gain.  This is the same sequencing the owner chose for D-11 before, and
it keeps the shortfall register free of accepted regressions.

`[sdest]` was not a real alternative: its canonicalisation is the same
rule reached through a continuation,

    [selim]  |- !item conclusion.   item IN {} ==> conclusion
    [sdest]  |- !item conclusion r. item IN {} ==> (conclusion ==> r) ==> r

so its +2 is search-order noise rather than a principled difference.

### D-13 — depth cross (2026-08-30)

`benchLib` instrumented (temporarily, env-gated) so the Auto recipe's
`CS_AUTO_TAC {blast, depth}` bounds can be overridden.  Six drifted
goals, rule off/on, depth 2 vs 3:

| goal | d2 off | d2 on | d3 off | d3 on |
|---|---|---|---|---|
| set_L572_empty_subsetI    | failed  | solved | failed  | solved |
| set_L1976_disjnt_commute  | timeout | solved | timeout | solved |
| set_L2003_disjnt_Un2      | timeout | solved | timeout | solved |
| set_L1979_disjnt_iff      | solved  | timeout| solved  | timeout|
| set_L1994_disjnt_subset1  | solved  | failed | solved  | solved |
| set_L1997_disjnt_subset2  | solved  | failed | solved  | solved |

So two of the three losses are *depth-bound* losses: with the rule the
proof no longer fits inside the classical stage list for `depth = 2`
(`search_stages 2 = [1,2]`), and reappears at `depth = 3`.  The third,
`set_L1979_disjnt_iff`, is a *cost* loss: it times out at both bounds
with the rule (231 total work units before the 30 s budget) and solves
without it (250 units).

`{blast = 4, depth = 2}` is not a harness choice: `clasimpLib.AUTO_TAC`
is defined as `AUTO_DEPTH_TAC {blast = 4, depth = 2}`, matching
Isabelle's `mk_auto_tac ctxt 4 2`.  Raising it only in the benchmark
recipe would be tuning; raising it in `AUTO_TAC` is a parity
divergence.  Isabelle has `emptyE [elim!]` *and* closes these goals at
4/2, so the defect is that our search needs a level more than
Isabelle's for the same proof.

### D-13 — root cause found (2026-08-30)

Two controls first.

*Net order is not the actor.*  A safe elim that can never match
(`probe_never item ==> conclusion`, on a constant defined `= F`) was
added to the claset and the six goals re-run: every outcome identical
to base.  So the drift is caused by the seed rule firing, not by the
extra entry shifting other rules' candidate order.  (New declarations
take the next decreasing index, so they sort first among equal weights
but leave the existing relative order alone.)

*Preparation is not the actor.*  A temporary dump of the goal state
handed to `CS_AUTO_TAC` shows byte-identical states with and without
the rule.  `set_L1994_disjnt_subset1` arrives as

    {x | x IN X /\ x IN Y} = {}
    ==> (!x. x IN Z ==> x IN X)
    ==> {x | x IN Z /\ x IN Y} = {}

and `clasetStep.safe_saturation` produces the same single saturated
goal either way.  The divergence is entirely inside the depth search.

*Where it fires.*  A temporary trace of successful rule applications
diffs cleanly.  Both runs reach `SET_EQUALITY_CASES_AUTO` (Isabelle's
`equalityCE`) on the hypothesis `{x | x IN X /\ x IN Y} = {}`, whose
`item` is left to unification.  The branch that keeps `item IN {}` is
then closed, with the rule, by

    elim !item conclusion. item IN {} ==> conclusion
      || major $var$(%%claset_meta%%%%genvar%%1556) IN {}

-- the major premise is an *undetermined metavariable*.  Safe steps are
committed in `clasetStep.depth_step`: `safe_steps_at` returning SOME
means no alternative is kept.  So the branch closes for an arbitrary
item, and the shared metavariable that the sibling branch needs is
never determined there; the sibling has to determine it alone, which
costs one more classical level.  That is exactly what the depth cross
shows: `set_L1994`/`set_L1997` come back at `depth = 3`.

*The upstream cause.*  Isabelle's classical search never meets that
split: `Collect_empty_eq [simp]` (Set.thy:1192) and `empty_Collect_eq`
(:1195) rewrite `{x. P x} = {}` to `!x. ~P x` before any search runs,
so an emptiness claim is first-order, not an equation to split on an
undetermined item.  We had no analogue -- confirmed directly:
`AUTO_TAC []` leaves a residual on the prepared goal above, and
`AUTO_TAC [({x | P x} = {}) <=> !x. ~P x]` solves it.

*The fix.*  `SET_EQ_EMPTY_AUTO[iff]` and `EMPTY_EQ_SET_AUTO[iff]` in
`src/auto/seeds/pred_setAutoSeedScript.sml`.  Sets are predicates here,
so every set is a set former and Isabelle's two rules become one schema
on an arbitrary set, in both orientations.

### D-13 — corpus effect of the empty-set normalisation (2026-08-30)

Level 2, one process per family, no shortfalls filter.

| family | exit | solved | expected | gained | lost |
|---|---|---|---|---|---|
| classical  | 0 | -   | -   | 0 | 0 |
| sets       | 1 | 323 | 319 | 4 | 0 |
| listmap    | 1 | 385 | 379 | 6 | 0 |
| linarith   | 0 | -   | -   | 0 | 0 |
| presburger | 0 | -   | -   | 0 | 0 |
| algebra    | 0 | -   | -   | 0 | 0 |

Corpus-wide **+10 / -0**.  The two exit=1 are the accounting assertion
doing its job: a registered shortfall that now closes is a failing test
until its record is removed.

Gained: `set_L563_empty_def`, `set_L1874_empty_bind`,
`set_L1976_disjnt_commute`, `set_L2003_disjnt_Un2`,
`map_L578_dom_empty`, `map_L786_graph_empty`,
`option_L288_these_empty`, `product_type_L1364_disjnt_Times1_iff`,
`product_type_L1367_disjnt_Times2_iff`,
`product_type_L1370_disjnt_Sigma_iff`.

Three shortfall notes were false after the fix and were rewritten
rather than merely shortened: the `disjnt` class no longer stalls at a
set former (the two `insert` goals now stall on instantiating a
quantification at the inserted point), `set monad bind` is gone
entirely, and the `predicate and set representation` note lost its
"does not identify (\x. F) with EMPTY" clause -- the three goals that
clause described are the ones that now close, and none of the six that
remain involve EMPTY (residuals checked individually).

### D-11 — emptyE re-probe on top of the empty-set normalisation (2026-08-30)

The owner held the emptyE seed until it was a strict gain.  Re-running
the six-goal cross at `{blast = 4, depth = 2}` on top of
SET_EQ_EMPTY_AUTO/EMPTY_EQ_SET_AUTO:

    goal                        without    with
    set_L572_empty_subsetI      failed     solved
    set_L1976_disjnt_commute    solved     solved
    set_L1979_disjnt_iff        solved     solved
    set_L1994_disjnt_subset1    solved     solved
    set_L1997_disjnt_subset2    solved     solved
    set_L2003_disjnt_Un2        solved     solved

The three former losses are gone: they were the equation-between-formers
split that D-13 removed, not a cost of the elimination rule.  The seed is
a strict gain here.

Form: the seed is `NOT_IN_EMPTY_AUTO[iff]` on `!x. x NOTIN {}`, not a
bare `[selim]`.  `clasetLib.iff_rules` sends a negated conclusion down
`not_rule`, which derives exactly the safe elimination
`!x c. x IN {} ==> c` -- Isabelle's `emptyE [elim!]` -- while the [iff]
rewrite covers `empty_iff [simp]` in the same declaration.

Why the blast leg needs it: `by blast` compiles to the tableau leg,
which has no simpset, so pred_set's NOT_IN_EMPTY [simp] never fires
there and a membership in the empty set is just another literal.
set_L572 (`{} SUBSET A`) withholds EMPTY_SUBSET as its own analogue, so
the only remaining route is through the membership -- and it had no
closer.

### Next candidate — disjnt over an insertion (set_L1988, set_L1991)

Recipe is `by (simp add: disjnt_def)`: the Simp leg alone, no classical
search.  Residual:

    (∀item. item ≠ a ∧ item ∉ X ∨ item ∉ Y)
      ⇔ a ∉ Y ∧ ∀item. item ∉ X ∨ item ∉ Y

`clasimpLib.AUTO_TAC []` closes this formula standalone, so it is not
first-order content that is out of reach -- it is out of reach *for the
simpset*, which is all the recipe is allowed.

Isabelle's simp never meets this shape.  `disjnt_def` gives
`insert a X ∩ Y = {}`, and its set-level simp rules (`Int_insert_left`
and the emptiness rules) discharge it at the set level.  Here
DISJOINT_DEF gives the same intersection, but SET_EQ_EMPTY_AUTO[iff]
immediately rewrites the emptiness to membership form, after which
IN_INSERT_AUTO[iff] flattens the insertion into a disjunctive guard and
the set-level route is gone.  The two goals failed before D-13 as well,
so this is not a regression -- but the ordering is what to examine:
either seed the set-level insert/intersection rules Isabelle's simpset
carries, or state the one-point split of a universal over a disjunctive
guard.  Related: the existing "bounded-quantifier one-point" class.

### D-11 — corpus effect of NOT_IN_EMPTY_AUTO (2026-08-30)

Level 2, one process per family, no shortfalls filter:

    family      exit   effect
    classical   0      unchanged
    sets        1      +1 / -0  (set_L572_empty_subsetI)
    listmap     0      unchanged (387 solved, as before)
    linarith    0      unchanged
    presburger  0      unchanged
    algebra     0      unchanged

A per-id diff of the sets solved sets against the previous run confirms
the single gain and no loss.

Record removed: `set_L572_empty_subsetI` leaves `excluded_characterisation`,
whose note claims the withheld analogue leaves no second route -- exactly
what the elimination rule refutes for that goal.  The class comment's
count goes from four to three; the note stands unchanged for the three
that remain.

Also removed: `set_L1604_Pow_singleton_iff` from `over_budget`.  It named
no record in `entries`, so the annotation was dead; it was already solved
in the previous run, so this is a pre-existing stale entry rather than an
effect of this change.

Provenance for that candidate: Isabelle's `Int_insert_left [simp]` is
`src/HOL/Set.thy:1369` and `Int_insert_right` is `:1378` (both appear as
corpus entries set_L1369/1372/1375 and set_L1378/1381).  HOL4's
`pred_setTheory.INSERT_INTER` is the same statement, and it is not
currently seeded.  Seeding it would restore Isabelle's set-level route
provided it fires before SET_EQ_EMPTY_AUTO lifts the equation into
membership form -- which is the thing to verify, not assume.

### disjnt over an insertion — hypothesis refuted (2026-08-30)

The `Int_insert_left` reading above is wrong.  Measured, on
set_L1988_disjnt_insert1:

  * the derived exclusion is `pred_set$DISJOINT_INSERT` -- pred_set
    declares the goal itself [simp], so rule A1 withholds it, and the
    assigned method is `simp` alone;
  * adding `pred_setTheory.INSERT_INTER` to the simpset leaves the
    residual byte-identical, with or without `COND_elim_ss`;
  * removing SET_EQ_EMPTY_AUTO and EMPTY_EQ_SET_AUTO from the rewrite
    stream, so that the intersection survives to be rewritten at the
    set level, also leaves it byte-identical -- so the empty-set
    normalisation is not what pre-empts the set-level route either;
  * the residual is closed by both AUTO_TAC and BLAST_TAC in the
    benchmark's own environment, so it is not out of first-order reach.

Incidental: that third run also shows the ten goals D-13 gained still
close with the two [iff] rewrites suppressed, so those gains come from
the rules the [iff] declaration derives, not from the rewrite.

What is still unexplained is which rewrite dissolves
`(a INSERT X) INTER Y = {}` into membership form once SET_EQ_EMPTY_AUTO
is gone.  Answer that before proposing any normal-form change.

### disjnt over an insertion — the refutation was itself a false negative

The two ablations in the section above were ineffective, not negative.
`clasimpLib.remove_iff` and `BasicProvers.augment_srw_ss` at runtime do
not reach the simpset `benchLib.clean_simpset` hands the recipe, so both
rows re-ran the unmodified configuration.  Discard them.

Re-run through the harness's own control path (`RewriteDelete` /
`RewriteAdd` recipe arguments), on set_L1988_disjnt_insert1:

    recipe as derived                         failed (membership residual)
    + drop SET_EQ_EMPTY_AUTO, EMPTY_EQ_SET_AUTO
                                              failed, residual still at the
                                              set level:
                                              {x | (x = a ∨ x ∈ X) ∧ x ∈ Y} = ∅
                                                ⇔ a ∉ Y ∧ {x | x ∈ X ∧ x ∈ Y} = ∅
    + also add pred_set.INSERT_INTER          solved

So the empty-set normalisation *is* what pre-empts the set-level route,
and Isabelle's `Int_insert_left` finishes the goal once the set-level
term survives.

Why the two libraries differ: Isabelle's `Collect_empty_eq` matches a
`Collect` term only, so `Int_insert_left [simp]` still applies to
`insert a X ∩ Y = {}`.  D-13 generalised the rule to an arbitrary set --
"sets are predicates here" -- which makes it fire on every equation with
∅ on one side and dissolves the set structure before any set-level rule
can act.  That generalisation bought +10 goals; this is the first
measured cost of it.

Lesson: an ablation performed by mutating global state at runtime must be
shown to reach the code under test.  The harness takes its simpset from a
snapshot; only recipe arguments change what a measured run actually uses.

set_L1991 is the mirror orientation (`DISJOINT X (a INSERT Y)`) and the
same three-way run leaves it unchanged at every step: pred_set states
INSERT_INTER for a left insertion only, and no mirror.  Isabelle states
both (`Int_insert_left` at Set.thy:1369, `Int_insert_right` at :1378).

### Empty normal form — owner decision and implementation (2026-08-30)

Owner chose: narrow the empty rewrite to a set former, then seed the
set-level rules.  Implemented in pred_setAutoSeedScript:

  * SET_EQ_EMPTY_AUTO / EMPTY_EQ_SET_AUTO restated on `{item | p item}`
    rather than an arbitrary set, matching Collect_empty_eq's scope;
  * INSERT_INTER_AUTO[simp], pred_set's INSERT_INTER, Isabelle's
    `Int_insert_left` (Set.thy:1369).

Qualification given to the owner before the corpus run: a ten-goal
probe of that configuration through recipe controls came out +1/-2 --
set_L1988 gained, set_L563_empty_def and set_L1874_empty_bind lost,
both of whose left-hand sides are not set formers.  The probe suppressed
the rewrite but not the claset rules the [iff] derives, so the seeded
version can differ; the six-family run decides.

Harness detail that cuts against the narrowing: `translation_frag` puts
INTER_DEF, UNION_DEF and DIFF_DEF into every simp invocation, so those
three operations are unfolded into comprehensions before the empty rule
sees them.  Narrowing therefore does not protect them; set_L1988 closes
only because INSERT_INTER and INTER_DEF race for the same term.

### Empty normal form — measured outcome (2026-08-30)

Six families, narrowed rules against the committed baseline:

    family      base   narrowed
    classical    24     24
    sets        321    320    +set_L1988_disjnt_insert1
                              -set_L563_empty_def
                              -set_L1874_empty_bind
    listmap     361    358    -map_L578_dom_empty
                              -map_L786_graph_empty
                              -option_L288_these_empty
    linarith     45     45
    presburger   33     33
    algebra       1      1

+1 / -5.  The five losses are half of D-13's gains, and every one has a
left-hand side that is not a set former -- `∅ = (λx. F)`, a dom, a graph,
`these`.  Isabelle's narrow scope is sound there because its sets are a
type; under the predicate encoding the narrow rule simply does not fire.

Middle ground tested and refuted: keeping the broad rules *and* seeding
INSERT_INTER_AUTO[simp] leaves set_L1988 and set_L1991 failing, so the
two rules are mutually exclusive on that term and the broad one wins.

Outcome: status quo.  Both changes reverted; the seeds file is back to
its committed state and only the shortfall note records the trade.

## D-14 — the corpus recorded a different method from the one Isabelle runs

**Diagnosis.**  Every corpus row's `source_method` was audited against
the same-named lemma in the local Isabelle2025-2 sources: 936 rows, 920
named in `src/HOL/*`, 851 located, **93 differ**.  Every difference is
a loss and never an addition, and the loss is always the same shape --
the `using ...` / `unfolding ...` prefix is dropped and the `by (...)`
body is left alone.  A version difference between the pin `f7e02b7e`
and 2025-2 would also change bodies; it never does, so this is a
transcription defect rather than drift.  It under-credits HOL4
directly: a recipe is derived from the method string, so 47 of the 93
were goals running without facts their source names.

**The change.**  All 93 re-transcribed verbatim, including the ones
that could not help.  Three keep their text: two carry a trailing Isar
comment and one a `\<comment>` block, neither of which is a method.
`using assms` / `using that` are restored too, where the corpus had
been inconsistent about them; they resolve to `context` and contribute
no argument.

56 newly cited names needed a resolution: to a HOL4 library theorem
(12, each statement checked by probe), to a translation lemma (14), to
`inlined` where the translation writes the definition out in the goal
(`Sigma_def`, `graph_def`), to `native` (2), and to `unrepresented`
(22) where HOL4 has no counterpart.  `source_lenlex` is `list$SHORTLEX`
directly, so Isabelle's route to it through `inv_image` and `lex_prod`
is unrepresented rather than inlined.

The verbatim methods exposed three constructions `benchRecipe` could
not read, each fixed with a failing-first parser test and a round-trip
test:

  * the repetition combinator `+`.  `method` gains `repeated`,
    `benchLib.method_recipe` gains `Repeat`, compiled as
    `THEN (step, REPEAT step)` -- one or more, which is what `+` means.
  * a method taking its facts unkeyed, as `metis A B` does: a bare
    name run inside a method is now that method's fact list, resolved
    through `FactAdd`.
  * an indexed fact name, `list.distinct(1)`.  Only digits read as an
    index, so `by(auto ...)` still opens a method.

`simp flip: X` keys the citation as `X[symmetric]`, so the table entry
is the flipped spelling.

**Ablation.**  Not a single-mechanism change, so the evidence is the
measurement: with the grammar extension alone and the old methods the
level-1 suite is unchanged (126 OK, exit 0), which is what shows the
parser change is behaviour-neutral.

**Goals it moved.**  Eleven: `set_L690_Int_iff`, `set_L717_Un_iff`,
`set_L769_insert_iff`, `set_L1740_vimage_eq` from the `unfolding` of
`Int_def` / `Un_def` / `insert_def` / `vimage_def`;
`list_L4319_successively_nth` and `list_L4326_distinct_adj_nth` from
`unfolding successively_conv_nth` / `distinct_adj_conv_nth`;
`list_L4450_distinct_adj_map_iff` from `using distinct_adj_mapD
distinct_adj_mapI`; `list_L3687_upto_split3` from `using upto_rec1
upto_split1`; `list_L6839_sorted_list_of_set_atMost_Suc` from `using
lessThan_Suc_atMost sorted_list_of_set_lessThan_Suc`;
`map_L776_ran_map_of_zip` from `ran_distinct`; and
`option_L337_option_bind_transfer` from `unfolding rel_fun_def
split_option_all`.  No goal regressed.

**Goals it did not move.**  The other 36 substantive re-transcriptions.
`list_L6835_sorted_list_of_set_lessThan_Suc` gains four citations of
which three are unrepresented; `map_L828_finite_graph_map_of` gains two
that are; `list_L5409_nths_drop` gains three.  `set_L1982_disjnt_sym`,
whose recorded method `by blast` could not have been the proof at any
revision (`blast` cannot unfold `disjnt`), still does not close with
`using disjnt_iff` -- it now times out instead of failing.

**Two notes the same measurement falsified**, rewritten against the
residuals rather than carried over: `list_L7861_listrel1_converse` and
`list_L9013_list_all_transfer` are recorded under "the tableau search
exhausts its depths" but time out in all five independent level-2 runs
(fam10, fam11, fam12 and two since), and `list_L8044_listrel1_subset_
listrel` failed in the three earlier runs and times out in the two
since, because its re-transcribed method adds `set_zip refl_on_def` and
enlarges the search past the budget.  All three are now `over_budget`.

Corpus after: 843 of 1070.

## D-15 — indexed membership was ambient in Isabelle and nowhere in HOL4

**Diagnosis.**  Isabelle carries `nth_mem [simp]` (List.thy:1956 @
f7e02b7e).  HOL4 states the same fact as `listTheory.EL_MEM` and
declares it to no simpset.  It is the *entire* residual of three corpus
goals: after `set_nths` reduces the comprehension,
`list_L5385_set_nths_subset`, `list_L5388_notin_set_nthsI` and
`list_L5391_in_set_nthsD` are each left with exactly
`index < LENGTH xs |- MEM (EL index xs) xs` and nothing else.

**The change.**  `export_at "simp" ("EL_MEM_AUTO", listTheory.EL_MEM)`
in `listAutoSeedScript.sml`.

**Ablation.**  Four non-corpus consequences in `seeds/selftest.sml` --
membership carried into an append, a reverse, a cons and a subset --
each residual under `AUTO_TAC []` before and solved after.  Commenting
the export out turns the test red (`TEST exit=1`), restoring it turns
it green; the marker was grepped out afterwards.

**Goals it moved.**  Exactly the three predicted, across all six
families, with nothing else moving in any of them.

**Goals it did not move.**  `list_L1956_nth_mem` is itself a corpus
goal, so the seed states a goal; A1 over the ambient context withholds
it there, which is why the seed does not close it.

Corpus after: 846 of 1070.

## D-16 — `nths` was defined by recursion where Isabelle defines it by a filter

**Diagnosis.**  Isabelle's `nths` is not recursive: `nths xs A = map fst
(filter (%p. snd p : A) (zip xs [0..<size xs]))` (List.thy:292), so
`by (auto simp add: nths_def)` unfolds it under a list *variable* and
finishes.  The translation had it by primitive recursion, so the cited
`nths_def` never fired: `list_L5334_nths_empty` failed with the residual
`source_nths xs {} = []` -- the goal itself, untouched.

**The change.**  `source_nths_def` restated in the source's form.  The
index list is written `GENLIST (\index. index) (LENGTH xs)` and not
`COUNT_LIST (LENGTH xs)`: the two denote the same list, but GENLIST's
base case is a simp rule where COUNT_LIST's is not, so a `nths` at a
known list reduces the way Isabelle's does.  Spelled with COUNT_LIST
the change *cost* `list_L5337_nths_nil` and `list_L5394_nths_singleton`,
which had been solved by the recursive equations being ambient -- the
measurement caught it and the spelling was corrected.  The recursion
survives as `source_nths_recursion`, derived rather than primitive, and
`nths_Cons`, which is exactly what it states, now resolves to it.

`length_filter_conv_card` was rendered only for the index list where
Isabelle states it for any list; it is generalised, with the index case
kept as the helper it is proved from.  `list_L5344` needs the general
form, because after the definition unfolds its filter runs over the
zipped pairs.

**Ablation.**  The intermediate measurement is the evidence in both
directions: the COUNT_LIST spelling measured +1/-2, the GENLIST
spelling +1/0, and adding the generalised `length_filter_conv_card`
took it to +2/0.

**Goals it moved.**  `list_L5334_nths_empty` and
`list_L5344_length_nths`.  No regressions in any family.

Corpus after: 848 of 1070.

## D-17 — `sorted` was measured against a predicate its source does not state

**Diagnosis.**  Isabelle's `sorted` is `sorted_wrt (<=)`: every earlier
element related to every later one.  HOL4's `SORTED` is the adjacent-
pairs predicate, and the two agree only for a transitive relation.  The
translation defined `source_sorted` as `SORTED`, so a goal about a
sorted list was being measured against a different predicate from the
one its source states.  Settled with the owner as D-D3.

**The change.**  `source_sorted_wrt` moves above `source_sorted`, which
is defined as it; `source_sorted_bridge` gains the transitivity premise
that relates the two.  Six theorems went with it: four were exact
duplicates of a `source_sorted_wrt_` twin once the predicates coincide
and are removed, and the FRONT and remove1 pairs each stated one fact
twice, once under `WeakLinearOrder` and once under `transitive`, where
the all-pairs reading needs neither.  Several surviving proofs got
*shorter*: the `SORTED_EQ`/transitivity gymnastics they carried were
working towards the all-pairs reading all along.

The ambient context gains its first lemma, `source_sorted_wrt_bridge`
(owner decision D-D6).  The ambient set is the translation's
definitional equations, and `source_sorted_wrt`'s own definition is
recursive and so not a rewrite; without the correspondence the
predicate is opaque and the ambient facts HOL4 states about `SORTED`
cannot reach it, where in Isabelle they reach `sorted` by definition.

**Ablation, and a decision the measurement reversed.**  D-D7 -- making
`source_weak_linear_transitive` ambient too, so the bridge's side
condition could be discharged for a relation variable -- was approved
on my argument that it would close `list_L6029_sorted2`.  Measured, it
did neither thing it was approved for.  The bridge reads left to right,
so discharging it everywhere rewrote `source_sorted_wrt` into `SORTED`
eagerly and threw away the all-pairs structure the change exists to
keep: `sorted2`'s residual went from `source_sorted_wrt le tail |- le
left item'` (the hypothesis is right there) to `SORTED le tail |- le
left item'`, and `list_L6146_sorted_dropWhile` went from solved to
failing with `SORTED le xs |- SORTED le (DROP n xs)`.  Net +1/-1
against the bridge alone.  D-D7 was reverted and the reasoning recorded
in `benchAmbient.sig`.

**Goals it moved.**  +6: `list_L412_sorted_simps_2`,
`list_L6034_sorted_append`, `list_L6038_sorted_map`,
`list_L6042_sorted01`, `list_L6146_sorted_dropWhile`,
`list_L6208_sorted_upt`.

**Goals it did not move, and one it lost.**  `list_L6029_sorted2`
regressed and has its own record: the residual is a transitivity step
whose two halves are both present and whose `WeakLinearOrder` premise
nothing reads.  Closing it needs the order axioms reachable as a
*claset chaining rule*, which is not what D-D7 tried.  The remaining
`SORTED against sorted_wrt` class is seven goals whose HOL4 fact is
stated on the adjacent predicate and whose relation is too abstract for
the bridge's side condition.

Corpus after: 853 of 1070.

## D-18 — folding across an append was ambient in Isabelle and nowhere in HOL4

**Diagnosis.**  Isabelle carries `fold_append [simp]` (List.thy:3231 @
f7e02b7e).  HOL4 states it as `rich_listTheory.FOLDL_APPEND` and
declares it to no simpset.  HOL4 *does* reverse an append ambiently
(`REVERSE_APPEND` fires under `simp[]`), so a goal that folds across an
append stops exactly one rewrite short.

**The change.**  `export_at "simp" ("FOLDL_APPEND_AUTO",
rich_listTheory.FOLDL_APPEND)` in `rich_listAutoSeedScript.sml`, which
needed the `export_at` helper the list seed file already had.

**Ablation.**  Two non-corpus consequences -- a fold across two appends
and across a snoc -- residual before, solved after, red again with the
export commented out.

**Goals it moved.**  None, in any family.

**Goals it did not move, and why that is the mechanism working.**
`list_L3421_foldr_append` *is* the append law for folds, so supplying
HOL4's is recognition and A1 withholds it.  The seed is kept because
the layer's target is automation at least as strong as Isabelle's and
this is a rule Isabelle decides ambiently, but it buys the corpus
nothing and the report should not imply otherwise.

**A note the same investigation falsified.**  The fold-direction class
said the translation renders `foldr` as FOLDL over REVERSE.  It does
not -- `source_foldr` is `FOLDR`.  The FOLDL over a REVERSE arrives
from the cited `foldr_conv_fold`, which is the rewrite Isabelle's own
proofs use.  Three goals in the class were about a set-valued aggregate
rather than a fold law and are split out.

Corpus after: 853 of 1070 (unchanged).

## D-19 — an instantiating attribute was dropped where it was not a hint

**Diagnosis.**  `benchNames.sig` held that a citation whose attribute
only instantiates -- `[of ...]`, `[where ...]` -- resolves to the
general theorem, "because HOL4 applies a rewrite by matching, so the
instantiation is a control hint rather than a different fact."  That is
true only when the general statement's left-hand side occurs in the
goal.  `list_L6292_sorted_insort` cites `sorted_insort_key [where
f="%x. x"]`; its goal is about `source_insort le value xs` and the
general theorem is about `MAP function (source_insort_key le function
value xs)`.  The goal contains neither `MAP` nor `source_insort_key`,
so nothing matches and the fact sits in the residual unused -- which is
exactly the residual the corpus reported.

**The change.**  A combinator `instantiated` beside `symmetric` and
`first_case`.  Each binding names a variable of the cited theorem and
the term the source method instantiates it with; the theorem is opened
with `SPEC_ALL o UNDISCH_ALL o SPEC_ALL`, the variable instantiated by
`match_term` so the type substitution comes with it, and the result
re-closed with `DISCH_ALL` and `GEN_ALL`.  The terms are transcribed
from the method, never chosen per goal, so an entry says the same thing
for every goal citing that string and no goal identifier enters the
table.  The translation writes Isabelle's `%x. x` as `combin$I`, which
is the spelling `source_insort_def` and its siblings already use.

`source_zip_map_map` stated its image with `FST` and `SND` where
Isabelle writes the paired abstraction `%(x, y). (f x, g y)` and where
`source_zip_map1` and `source_zip_map2` beside it already write
`UNCURRY`.  Respelled, so an instantiated citation reaches those goals
in the goal's own spelling.

**Ablation.**  Direct, on the goal: with the fact inserted as a premise
as `using` does, the general theorem leaves the goal untouched and the
instance proves it.  The general form's residual matches the corpus
report exactly.

**Goals it moved.**  +4, no regressions: `list_L6101_sorted_remove1`,
`list_L6292_sorted_insort`, `list_L6298_sorted_sort`,
`list_L6389_sorted_insort_insert`.

**Goals it did not move, and a wrong reading corrected.**
`list_L2806_zip_map1` and `list_L2810_zip_map2` still fail.  The
instance does land: the residual carries the specialised fact as a
hypothesis, in the goal's own spelling, and the goal is an instance of
it.  I first read that as the recognition rule withholding the fact,
which would have been the mechanism working -- but `benchDerive.prepare`
gives both goals `excl = []`, so nothing is withheld and that reading
was wrong.  Why the method's simplifier does not apply a hypothesis the
goal is an instance of is not understood; the record says that rather
than a diagnosis.  The remaining `instantiated fact citation` class is
five goals whose instantiating terms have not been transcribed, three
of which time out.

Corpus after: 857 of 1070.

## D-20 — a goal's redexes were not reduced where the engines took it in

**Diagnosis.**  A projection applied to an explicit pair is a redex the
classical layer did not reduce.  On the shape the Sigma goals reach
HOL4 in, `!A a b. FST ((a,b):'a#'b) IN A ==> a IN A`: `BLAST_TAC`
fails, `FAST_TAC` fails, `AUTO_TAC` proves it -- and it proves it
because AUTO_TAC is simp plus classical and the *simpset* carries
`pairTheory.FST`.  So the gap was the classical layer's normal form and
blast inherited it.  `reduce_conv` shapes an instantiated rule, as its
own comment says; nothing put the goal in the same form, so a redex the
goal carried stayed in the state with no step able to see past it.

Getting there took four refuted attempts, each of which ruled something
out: reducing in blast's four pterm normalisers (a goal-present redex
never reaches them); reducing at blast's ingest alone (the conversion
works -- `crossed` returns the reduced goal and blast proves that as a
control -- but the tactic still fails); reading the search statistics
with an identity `accept`, which showed the search *finds* the proof
and reconstruction rejects it, a distinction `run_depths` hides behind
one error message; and extending `clasetNorm.reduction`, after which
both engine conversions reduce the term and `FAST_TAC` still fails.
That last one is what located the fix: goal-side terms never pass
through `reduction` at all.

**The change.**  `clasetGoal.from_goal` reduces the goal it is given,
and `blastRule.crossed_with` reduces before it crosses, both with a new
`clasetNorm.goal_reduce_conv` -- `reduce_conv` without eta.  Eta is
sound but changes a binder's shape, `!x. P x` into `$! P`, and a goal
is handed to tactics that take it apart; the classical selftest caught
that on the first run.

**Ablation.**  `projection_conv` stubbed to `NO_CONV`: blast's new test
is red, restored it is green.

**Goals it moved.**  +7: product_type_L1028_SigmaI, L1040_SigmaD1,
L1043_SigmaD2, L1046_SigmaE2, L1073_mem_Sigma_iff, and both graph
goals, map_L789_in_graphI and map_L792_in_graphD -- the translation
inlines `graph` into the same shape.

**Goals it did not move, and one it cost.**
product_type_L1100_Collect_split_mono_strong was solved and is not:
reducing the projections it carries leaves a shape its fastforce does
not close.  It has its own record.  What is left of the Sigma class
needs the pair itself taken apart -- surjective pairing -- rather than
a projection applied to one, and the class note now says that instead
of the reading this supersedes.

Corpus after: 864 of 1070.

## D-21 — the pair quantifier: the right rule in the wrong declaration

**Diagnosis.**  Isabelle carries `split_paired_All` and
`split_paired_Ex` as simp rules (Product_Type.thy:520,524 @ f7e02b7e):
a quantifier over a pair is the pair of quantifiers over its
components.  HOL4 states both as `pairTheory.FORALL_PROD` and
`EXISTS_PROD` and declares them nowhere.  Same shape as D-15 and D-18.

**The change, and the declaration that made the difference.**  Seeded
first as `[simp]`, faithfully to Isabelle.  The seeds directory went
green -- test on two non-corpus consequences, ablation-verified -- and
the corpus did not: the list/map family, which normally reaches ~370 of
its 605 rows in twenty minutes, stalled at 74 with four timeouts and
made no further progress for ten.  The rule rewrites every quantifier
over a pair, and the translated goals quantify over pairs constantly,
since the translation renders Isabelle's set formers over pairs as
FST/SND on a bound pair.  Isabelle affords it because its pair
quantifiers are patterns its simplifier handles structurally; HOL4's
rewriter re-opens each one.

Declared `[iff]` instead, it reaches the classical search -- which
applies a rule to a goal rather than to every subterm -- and the family
runs at its ordinary pace.  Same theorem, same parity claim, a
declaration HOL4 can afford.

**Ablation.**  The seed commented out: the test is red; restored,
green.

**Goals it moved.**  +1, and it is the one D-20 cost:
`product_type_L1100_Collect_split_mono_strong`, which the projection
reduction had lost.  No regressions in any family.  Taken together D-20
and D-21 are +8 / -0.

**Goals it did not move.**  `split_paired_Ball_Sigma` and its Bex twin,
which are the goals that motivated the seed, still return nothing
within the budget.  They are recorded as budget rather than shape,
along with `SigmaE` and `Times_subset_cancel2`: what stands in the way
of a goal that never returns is not established, and the old class note
asserted one diagnosis across six goals that do not share it.

Corpus after: 864 of 1070.

## D-22 — a rule stated on SUC never met a goal spelled with a numeral

**Diagnosis.**  Isabelle normalises the natural number 1 to `Suc 0` --
`One_nat_def` is a simp rule there -- so a fact stated on `Suc` fires
against a goal that bounds by a numeral.  HOL4 normalises the other
way, the numeral being the normal form, and a cited SUC rule then never
meets the goal.  `list_L5964_sorted_wrt01` is the shape: the goal bounds
a length by 1 and the two cited facts, `le_Suc_eq` and
`length_Suc_conv`, are both stated on SUC.

**The change.**  `derive_clasimp_ss` gains `numSimps.SUC_FILTER_ss`,
which derives the numeral-matching variant of a SUC rule as the rule
enters the simpset and leaves HOL4's normal form alone.  The name table
stops recording `le_Suc_eq` as engine-native and resolves it to
`arithmeticTheory.LE`; the probe showed both halves are needed and
neither suffices alone.

**Test and ablation.**  `src/auto/clasimp/selftest.sml`, "the clasimpset
matches a rule across a numeral and SUC", on an assumed rule and a
numeral goal that are not corpus entries.

**Goals it moved.**  +1, `list_L5964_sorted_wrt01`, which is the whole
of the `numeral against Suc` class.

## D-23 — the order axioms were a premise nothing could read

**Diagnosis.**  Isabelle reads reflexivity, antisymmetry, transitivity
and totality off the `linorder` class, so every method in a linorder
context has them without naming them (`src/HOL/Orderings.thy:620-658 @
f7e02b7e`).  The translation states the same thing as a premise --
`WeakLinearOrder le ==> ...` -- and nothing in HOL4 turns that premise
into its components.  Its most visible consequence is that the ambient
`source_sorted_wrt` bridge, conditional on `transitive le`, never fires
where the relation is a variable.

**The change.**  A new seed theory, `src/auto/seeds/relationAutoSeed`,
declaring seven `[simp]` decompositions -- `PreOrder`, `Order`,
`WeakOrder`, `StrongOrder`, `LinearOrder`, `StrongLinearOrder`,
`WeakLinearOrder` -- each stating that the predicate implies its
components.  `autoSeedScript` takes the new theory as an ancestor.

**Test and ablation.**  `src/auto/seeds/selftest.sml`, "an order premise
discharges an order side condition".

**Goals it moved.**  +1, `list_L6061_sorted_iff_nth_Suc`.  On its own it
also *cost* `list_L6146_sorted_dropWhile`, which is D-28.

**What this supersedes.**  `benchAmbient.sig` recorded a prior
measurement -- "supplying the order axioms to discharge it costs more
goals than it gains" -- and that is why the bridge's condition was left
undischarged.  The cost is real and is one goal; it is a rule left on
the far side of the bridge, not the bridge being wrong.  With D-28 the
pair is +2 / -0, and the sig comment has been rewritten to say so.

## D-24 — a cited fact had no HOL4 statement

`sorted_list_of_set_range` was recorded `unrepresented`, so
`list_L6835` was measured without a fact its Isabelle method names.
`parityTranslationScript` now states `source_sorted_list_of_set_range`
(with `source_atLeastLessThan_finite` and `source_set_atLeastLessThan`
as its supporting lemmas) and the name table resolves the citation.

**Goals it moved.**  None.  The goal's method is `presburger`, and the
supplied fact is a list identity that `intLib.COOPER_TAC` cannot use:
it fails with "Uneliminable natural number term remains".  The goal
stays in `decision procedure scope`, which is now an observed residual
rather than a citation the table had dropped.

## D-25 — an instantiating citation was resolved to the general theorem

`nth_rotate[of n xs 1]` names `nth_rotate` at a rotation count of 1;
the table resolved it to the general theorem, whose left-hand side does
not occur in the goal.  Isabelle fills the schematics in the order they
occur in the proposition -- the premise's `n`, then `xs`, then the
count -- and only the count is a term the citation brings, so the entry
is `instantiated [("steps", ``1n``)]`.

**Goals it moved.**  None yet, and it moved the residual, which is what
the class claimed was missing.  `list_L5301_nth_rotate1` now reduces to

    xs[(1 + index) MOD LENGTH xs] = xs[SUC index MOD LENGTH xs]

so the goal leaves `instantiated fact citation` and joins
`numeral against Suc`: what is left is the same two spellings of the
successor that D-22 addresses for rules, here between two terms of one
goal, where deriving a numeral variant of a rule does not reach.

## D-26 — renaming a citation's type variables apart: reverted

**What was tried.**  `instantiated` matched the citation's term against
the theorem as written, which identifies two of the theorem's type
variables whenever the term's parsed type variable happens to share a
name with one of them -- `I` is `'a -> 'a`, and a theorem about two
element types is likely to have an `'a`.  The change renamed the term
apart first and collapsed the fresh variable back onto one of the
theorem variables it was identified with.

**Measured: three goals lost, none gained.**  `sorted_insort`,
`sorted_sort` and `sorted_insort_insert` all fail with the supplied
fact sitting in the assumptions, stating the goal.  Probing the table
directly shows why:

    sorted_sort_key[where f="\<lambda>x. x"]  ...  tyvars: :beta

The collapse has to keep one of the two identified variables and keeps
the key type, so the instance resolves at `:beta` where every goal
citing it is stated at `:alpha`; a fact reaches a goal through
`insert_facts`, whose assumption has fixed type variables.  Sharing
keeps `:alpha` only because that is the variable the quoted `I` parses
at -- fragile, and measured better.  Reverted, with the mechanism
written into the comment that had already said the fix belongs where a
supplied fact reaches the goal.

## D-27 — the indexing family was ambient in Isabelle and declared nowhere

**Diagnosis.**  Isabelle declares the whole indexing family simp --
`nth_map`, `nth_list_update_eq` and `_neq`, `nth_take`, `nth_drop`
(`src/HOL/List.thy:1830,1966-1969,2328,2337 @ f7e02b7e`), and
`nth_append_length` at 1824 -- so an index reaches through a list
however the list was built.  HOL4 states each and declares none, which
leaves a goal that characterises an operation by index with the two
spellings side by side and nothing to push the index through the
constructor between them.  Same shape as D-15 and D-18.

**The change.**  `listAutoSeed` declares `EL_MAP`, `EL_LUPDATE`,
`EL_TAKE` and `EL_DROP` `[simp]`; `rich_listAutoSeed` declares
`EL_LENGTH_APPEND`.  `EL_LUPDATE` is Isabelle's two update rules in one
conditional equation.  The conditional halves `nth_append_left` and
`_right` are simp in neither system and are not declared.

**Test and ablation.**  `src/auto/seeds/selftest.sml`, "the indexing
seed views are usable".

**Goals it moved.**  +4: `list_L3128_list_all2_map1` and
`list_L3132_list_all2_map2` out of `indexing through list constructors`,
and `list_L1903_map_equality_iff` and `list_L2412_hd_drop_conv_nth` out
of the budget bucket.

## D-28 — a supplied rule was left on the far side of the ambient bridge

**Diagnosis.**  The ambient set carries `source_sorted_wrt_bridge`, a
conditional equivalence between the translation's `source_sorted_wrt`
and HOL4's adjacent `SORTED`.  It reads left to right, so as soon as
its transitivity condition becomes dischargeable -- which D-23 makes it
-- it rewrites the goal out of the translation's spelling.  A rule the
recipe cites is added as written, and one stated on `source_sorted_wrt`
then no longer meets the goal it was cited for.
`list_L6146_sorted_dropWhile` is the case: its method is
`auto dest: sorted_wrt_drop simp add: dropWhile_eq_drop`, and after the
bridge fires the residual is

    SORTED le xs, WeakLinearOrder le |- SORTED le (DROP n xs)

with the cited dest rule stated one bridge away from it.

**The change.**  `benchLib` gains an installed list of ambient
correspondences and offers every supplied rule on both sides of each
one, in the same role.  The crossing is an equivalence, so the offered
rule states the same fact; the equivalence's own condition is kept as
the rule's *last* premise, after the rule's own, so a destruction
rule's major premise stays first and the search discharges the
condition rather than the harness assuming it.  A crossing that states
the goal is dropped rather than reported: it is derived, not cited.
`benchAmbient` installs the bridge, the way it already installs the
definitional context.

**Test and ablation.**  `src/auto/benchmarks/selftest.sml`, two checks:
that the crossed rule is offered with its premises in that order, and
that it is what closes a goal stated on the far side.

**Goals it moved.**  +1, `list_L6146_sorted_dropWhile`, which is the
goal D-23 cost.

Corpus after D-22 to D-28: 870 of 1070.

### Ablation runs for D-22 to D-28

Each mechanism was commented out with an `(* ABLATION *)` marker, the
owning directory rebuilt, the owning selftest re-run, and the goals
attributed to it re-run through `focus` with their own recipes at
level 2.  Restored, rebuilt and re-run green afterwards; no marker
survives (`grep -rn ABLATION src/auto` is empty).

| mechanism | ablated at | selftest | goals |
| --- | --- | --- | --- |
| D-22 | `derive_clasimp_ss`, the `SUC_FILTER_ss` line | "matches a rule across a numeral and SUC" FAILED | `list_L5964` fails, residual `LENGTH xs <= 1 \|- source_sorted_wrt P xs` |
| D-27 | the EL export block in `listAutoSeedScript` | "the indexing seed views are usable" FAILED | all four fail: `list_L1903` and `list_L2412` time out, `list_L3128` and `list_L3132` stop with the index beside the MAP |
| D-28 | the `across_correspondence` call in `compile_recipe` | "the crossed rule is what closes a goal on the far side" FAILED | `list_L6146` fails |
| D-28 | the `set_correspondences` install in `benchAmbient` | both crossing tests FAILED | `list_L6146` fails, residual `SORTED le xs, WeakLinearOrder le \|- SORTED le (DROP (LENGTH (takeWhile p xs)) xs)` |

The two D-28 ablations are the wiring and the shared definition: the
first leaves `across_correspondence` correct and unused, so only the
end-to-end check moves; the second empties the correspondence list, so
the unit check moves too.

**D-23 did not survive its ablation as written, and its regression test
is vacuous.**  With the seven order-component seeds out of scope,
`list_L6061_sorted_iff_nth_Suc` still solves in 0.25s -- the gain
credited to D-23 when it was measured alone has since been supplied by
D-27, whose indexing seeds reach the same goal -- and the seeds
selftest still passes, because `AUTO_TAC` proves
`WeakLinearOrder R ==> transitive R` without them.  What the seeds
change is narrower and is visible one goal over: the ablation of the
`set_correspondences` install shows `list_L6146`'s bridge *firing*
(its residual is on SORTED, not `source_sorted_wrt`), and the ablation
of the seeds shows it not firing.  So the seeds do exactly one thing --
they let the *simplifier's own condition solver*, which has simp rules
and no classical search, discharge `transitive R` from an order
premise in the context.  The test has to go through `SIMP_CONV` for
that, not `AUTO_TAC`.

### D-23 re-measured on the whole family

The seeds were ablated at the ancestor and the whole of listmap re-run
at level 2: **429 solved, the same six new goals, nothing lost**.  The
residuals of the sortedness class are identical with the seeds in and
out -- `list_L6104`, `list_L6029` and `list_L415` come back
character-for-character the same -- so the seeds do not reshape that
class either.  The one goal whose behaviour they change is
`list_L6146`, where they let the bridge fire, and D-28 is what keeps
that from costing the goal.

So D-23 is **corpus-neutral as measured**, and is kept on its own
terms: it is the mechanism that puts an order premise's components
where the *simplifier's condition solver* can reach them, which is
what the ordering work needs and what no amount of classical search
supplies (the search proves the decomposition outright and cannot hand
the result to a side condition).  Its regression test was rewritten to
go through `SIMP_CONV` for exactly that reason, and now fails when the
seed's `[simp]` attribute is removed and passes when it is restored.

### Record edits this round

* `list_L1903`, `list_L2412` leave `over_budget` and
  `over budget with no residual`; `list_L3128`, `list_L3132` leave
  `indexing through list constructors`, whose note is rewritten -- the
  simpset now does push EL through MAP, ZIP, LUPDATE, TAKE and DROP,
  so what remains is `::` against an index written `n - 1` or `PRE n`,
  an undischarged side condition, or the characterisation itself.
* `list_L6061` leaves the sortedness class, which is renamed
  **sortedness beyond the bridge**: every residual in it is now stated
  on HOL4's `SORTED`, so the old note -- that the bridge crosses only
  for a concrete relation -- was false.
* `list_L6049_sorted_iff_nth_mono_less` moves out of it into a class of
  its own: its residual is an equivalence between one statement with
  its antecedents conjoined and the same statement with them curried,
  which is a propositional tautology the assigned method leaves
  standing.  A cause worth its own round.
* `numeral against Suc` loses `list_L5964` and gains `list_L5301`, with
  the note re-pointed at the residual actually observed:
  `xs[(1 + index) MOD n] = xs[SUC index MOD n]`, two spellings of the
  successor neither of which is HOL4's normal form for the other.
* `instantiated fact citation` is dissolved.  Re-measured at ten times
  the budget, all four members still return nothing, and each
  citation resolves -- `[OF assms]` discharges a premise from the
  goal's own assumption and `[of P xs]` instantiates at variables the
  goal already has.  They are now **search returns nothing at ten
  times the budget**.
* The comment above `order premise left inert` no longer says
  supplying the order axioms was measured worse; they are supplied,
  and the residual is what is left once they are.
* `decision procedure scope` records that the cited facts are supplied
  and the procedure rejects what remains -- for `list_L6835`,
  `intLib.COOPER_TAC` with an uneliminable natural-number term.

## D-29 -- a step's child theorem arrives in the engine's spelling, not the step's

`map_L565_dom_eq_empty_conv` did not merely fail: `AUTO_TAC` raised
`Thm.ALPHA: Terms not alpha-convertible` out of the engine, so the
class note ("the clasimp method terminates and reports no proof") was
false for it.  The raise was localised to the `rebuild` inside
`rule_validation` in `clasetStep.sml`, and instrumented:

    rule:  ((!x. v_f0 x = NONE) ==> v_f0 = (\b_x. NONE)) ==>
           (v_f0 = (\b_x. NONE) ==> !x. v_f0 x = NONE) ==>
           ((!x. v_f0 x = NONE) <=> v_f0 = (\b_x. NONE))
    child w: !x. v_f0 x = NONE      asl: v_f0 = (\b_x. NONE)
    thm:     !x. NONE = NONE        (no hypotheses)

The child theorem does not prove the child goal, and `DISCH` then built
`v_f0 = (\b_x. NONE) ==> !x. NONE = NONE` against a premise reading
`... ==> !x. v_f0 x = NONE`.

**Cause.**  `clasetGoal.render` instantiates and *beta-reduces* before
handing a goal to anything: every step, and every sub-proof, meets a
goal in the engine's reduced spelling.  A HOL4 tactic run at a step,
however, states its children in its own spelling, and `Term.subst`
leaves a redex behind whenever it substitutes an abstraction for a
function variable.  Here the hyp-subst step substituted
`v_f0 := \b_x. NONE` and returned the child `(\b_x. NONE) x = NONE`;
the engine rendered it `NONE = NONE`, proved *that*, and handed the
resulting theorem straight back to the tactic's own validation, which
was built on the unreduced spelling.  Instrumenting the boundary shows
exactly one crossing on this goal:

    goal: ?- (\b_x. NONE) x = NONE      thm: ?- NONE = NONE

D-21 established the same invariant at the root -- a goal the caller
poses is reduced on the way in and `clasetNorm.align_conclusion`
carries a residual back out.  What was missing is the mirror of that
inside the search: nothing carried a *child*'s proof back from the
engine's spelling to the step's.

**Fix.**  `clasetNorm.align_goal` carries a proof of a goal's reduced
form back to the goal -- `align_conclusion` on the conclusion, and each
assumption the caller stated in place of the reduction the proof
discharged -- and `clasetStep.aligned_result` applies it to every child
theorem at the four places where a HOL4 tactic's result becomes an
engine step (`tactic_direct`, `internal_hyp_subst_results`,
`plain_tactic_results`, `blast_hyp_subst_in`) and to a wrapper's own
result (`wrapper_direct`).  Where nothing reduces, `align_conclusion`
takes its `aconv` fast path and the theorem passes through untouched.

**Regression test.**  `src/auto/classical/selftest.sml`:

    !g b. (g = (\x. T)) ==> g b        SAFE_TAC [TRUTH]

Not a corpus entry.  The safe saturation substitutes the abstraction,
the reduced child `T` is closed from the supplied fact, and the step's
validation is handed `|- T` for `(\x. T) b`.

**Ablation.**  With `aligned_result` replaced by the identity (marked
`(* ABLATION *)`), the classical selftest goes red on that test with
`Tactical.TAC_PROOF: Can't alpha convert`, and `map_L565` returns to
raising `Thm.ALPHA`.  The marker was grepped and the ablation removed
before the measurement.

Only the safe saturation is asserted.  `FAST_TAC` on the same goal
passes in both worlds: a complete search replays its record against the
caller's own goal, so it reconstructs the unreduced spelling for
itself.  The corpus goal reaches the defect through `AUTO_TAC`, whose
safe layer returns residuals to the simplifier.

**Not fixed here.**  The same probe turned up

    !(f:'a -> bool). (!x. f x <=> T) <=> (f = \x. T)

failing under `AUTO_TAC` and `FORCE_TAC` with `Thm.EQ_MP`, and passing
under `FAST_TAC`.  That one is above the step boundary -- the classical
result reaches the simplifier's validation in a shape it will not
`EQ_MP` -- and is a separate cause.  Also seen and not chased:
`FAST_TAC` returns `NO_TAC` on `(!y. r y) ==> r a /\ r b`.

### The class note audited after D-29

`map_L565` sat in **simplification and search reports no proof**, whose
note claims the method terminates and reports no proof -- and for that
member the claim was false, the method raising out of the engine.  The
other thirteen members were re-run individually to check the note holds
of them: eleven fail with `Tactical.FAIL_TAC: NO_TAC` or
`Tactical.CHANGED_TAC: no change`, and the two that do not --
`list_L4637_extract_Some_iff` (which returns a residual after the
budget) and `list_L8044_listrel1_subset_listrel` (which times out) --
already carry the `over_budget` modifier, so their notes already say
the search did not return within the budget.  The class is sound as it
now stands; the only edit is `map_L565` leaving it.

### Measurement

Six families at level 2, one at a time.  `listmap` 429 -> 430; `sets`,
`classical`, `linarith`, `presburger` and `algebra` all exit 0 against
their existing records.  **Corpus 870 -> 871 of 1070.**  The level-1
gate is green, and the classical and clasimp selftests are green.

## D-30 -- the engine's own result never crossed back to the caller

Probing D-29 turned up a smaller and more basic version of the same
defect, one level up:

    !b. (\x. T) b        SAFE_TAC [TRUTH]
      Tactical.TAC_PROOF: Can't alpha convert

and, downstream of it,

    !(f:'a -> bool). (!x. f x <=> T) <=> (f = \x. T)
      AUTO_TAC / FORCE_TAC: Thm.EQ_MP

**Cause.**  `clasetGoal.from_goal` reduces the caller's goal on the way
in (D-21), so every validation the engine assembles proves the
*reduced* goal.  Two entry points hand those validations straight back
to the caller: `safe_saturate` returns `#validation final` with
`initial_validation` -- the identity -- at its root, and `step_ntactic`
returns the record's own validation.  Both therefore produced a theorem
for a goal the caller had not posed.  The complete-search drivers do
not: `solve` and `replay_step` go through `replay_node goal node`,
which replays the record against the caller's own goal and so
reconstructs the spelling for itself.  That is why `FAST_TAC` proved
`!b. (\x. T) b` while `SAFE_TAC` could not, and why `AUTO_TAC` -- whose
simplifier hands its residual to the safe layer and then `EQ_MP`s the
result back -- raised rather than reporting no proof.

**Fix.**  `classicalLib.caller_result` runs the `from_goal` crossing
backwards with `clasetNorm.align_goal`, at both entry points.

**Regression tests.**  `src/auto/classical/selftest.sml`, on
`!b. (\x. T) b`, which is not a corpus entry: one through `SAFE_TAC`
and one through `REPEAT SAFE_STEP_TAC`.

**Ablation.**  Each site was ablated separately, since one `die` ends
the run.  With `step_ntactic`'s crossing removed the safe-saturation
test stays green and the safe-step test goes red; with
`safe_saturate`'s removed the saturation test goes red.  Both markers
were grepped and removed.

Measured: `redex-SAFE`, `redex-STEP` and `redex2-SAFE` go from raising
to proving, and `uT-AUTO` and `uT-FORCE` from `Thm.EQ_MP` to proving.
`uT-SAFE` still leaves a residual, which is `SAFE_TAC` behaving
correctly -- it is not a closing tactic.

**Corpus.**  871 of 1070, unchanged: all six families exit 0 against the
expected sets recorded after D-29.  D-30 is a correctness fix -- a raise
became a proof -- and no corpus entry reached the two entry points in a
spelling that had a redex, so `PARITY.md` is untouched.

## D-31 (candidate) -- an order premise's transitivity has nothing to chain with

Recorded while D-30's corpus measurement ran; not yet probed.

`order_premise_left_inert` (`list_L6029_sorted2`) records a residual
that is a single transitivity step: `le left right` and `le right item`
stand in the assumptions, the goal is `le left item`, and the goal
carries `WeakLinearOrder le`.

What is in place today:

  - `relationAutoSeed` states the component theorems
    (`WeakLinearOrder_components_AUTO` and its siblings) as `[simp]`
    implications.  As simp rules they discharge a *side condition* that
    asks for `transitive R`; they do not put `transitive le` into the
    assumptions.
  - `sortingAutoSeed` declares `SORTED_EQ` as `[iff]`, whose side
    condition is `transitive R` -- which is why the bridge crosses at
    all.
  - Nothing anywhere has `R x z` as a conclusion, so no step can take
    the two halves to the whole.

The engine already has the mechanism: `clasetStep.forward_rule_step`
with `immediate` covering every premise discharges all premises from
assumptions and adds the conclusion as a new assumption, which is a
closure computation over the assumption set rather than a new subgoal.
`sortingAutoSeed` already uses it for `PERM_TRANS`, the same shape.

So the missing pieces are two, and both are general rule schemas:

  1. the component theorems declared `[sforward]` as well as `[simp]`,
     so an order premise puts its components into the assumptions;
  2. `transitive R ==> R x y ==> R y z ==> R x z` declared `[forward]`,
     whose major premise (the last) is `R y z` and whose earlier
     premises are matched against assumptions.

Open question for the probe: whether a reflexivity or antisymmetry
component in the assumptions costs more than transitivity gains, and
whether the closure is bounded in practice by
`forward_alternative_limit`.

## D-32 (candidate) -- a cited lemma is not translated as its source states it

`conjoined_against_curried_antecedents` (`list_L6049_sorted_iff_nth_mono_less`)
records a residual that is an equivalence between a statement with its
antecedents conjoined and the same statement with them curried.

Read against the source, the residual is not the engine's:

    Isabelle, List.thy:5911-5912
      sorted_wrt P xs = (ALL i j. i < j --> j < length xs -->
                                  P (xs ! i) (xs ! j))

    parityTranslationScript.sml:62-67, source_sorted_wrt_nth_less
      source_sorted_wrt relation xs <=>
      !left right.
        left < right /\ right < LENGTH xs ==>
        relation (EL left xs) (EL right xs)

The goal `list_L6049` is stated curried, faithfully; the *cited lemma*
is stated conjoined, and that single discrepancy is the whole residual.
Isabelle closes the goal because its `sorted_wrt_iff_nth_less` matches
the goal exactly.  `imp_conjL` carries no `[simp]` attribute in
Isabelle (HOL.thy:1088), so Isabelle's simplifier does not bridge the
two spellings either -- there is nothing here for the engine to learn.

This is a translation defect rather than an engine one, so it is a
scope question rather than a Phase D fix, and it raises the wider one:
whether the cited lemmas have been checked against their sources at
all, and how many others are stated in a shape their source does not
have.

### D-31 probe result: the claset route is refuted

`relationAutoSeed`'s component theorems were declared `[sforward]` as
well as `[simp]`, which puts `transitive R` and its siblings into the
assumptions, and

    TRANSITIVE_CHAIN_AUTO[intro]:
      !R x y z. transitive R ==> R x y ==> R y z ==> R x z

was added beside them.  The seeds selftest went red at

    a set equality among the hypotheses is usable by the search

(`BLAST_TAC` on `left UNION right = {} ==> left = {}` and
`left INTER right = left ==> left SUBSET right`, 20s each).  The cause
is the rule's own shape: its conclusion is `R x z` with `R` a variable,
so it matches every binary atom -- `SUBSET` and `=` included -- and
offers each one an unconstrained middle point.  This is why Isabelle
keeps transitivity out of its claset and puts it in a solver instead.

The `[sforward]` half alone leaves the seeds selftest green, but nothing
consumes the components it adds, so it was reverted with the rule.

Measured residuals for the class, at the default budget:

  - `list_L6029_sorted2` (1.869s): `le left right` and
    `!item. MEM item tail ==> le right item` with `MEM item' tail`
    against `le left item'`.  A transitivity chain and nothing else.
  - `list_L6053_sorted_iff_nth_mono` (0.939s): `left <= right` and
    `!m n. m < n /\ n < LENGTH xs ==> le xs[m] xs[n]` against
    `le xs[left] xs[right]`.  Needs the `<=` split and then either the
    hypothesis or reflexivity.
  - `list_L415_strict_sorted_simps_2` (0.541s): the bridge does not
    cross for `SORTED (STRORD le)`, because nothing gives
    `transitive (STRORD le)` from `WeakLinearOrder le`.

The rest of `sortedness_beyond_the_bridge` is not order chaining at all:
`list_L6104` (SORTED under TAKE), `list_L6384` (insort_key preserves
sortedness) and `list_L6761` (a sorted list is determined by its set)
come back with the goal untouched in under 0.4s -- each needs an
induction, not a chain.

## D-32 translation-fidelity audit (owner-approved, own concern)

Scope as approved: every `translated "source_*"` citation in
`benchNames.sml` (191 entries, 179 distinct theorems) checked against
the Isabelle statement it names, in
`~/.local/opt/Isabelle2025-2/src/HOL`.  Method: extract the
(citation, HOL4 theorem) pairs from `benchNames.sml` anchored on the
entry-level `  ("NAME",` indent; extract each HOL4 statement from
`parityTranslationScript.sml`; locate each Isabelle lemma by name;
compare side by side.

The `library "thy" "THM"` half (157 citations) was **not** in the
approved scope but carries the same defect class -- `zip_append2`
below -- so it is audited in the same pass.

### Defects found (statement not in the shape its source has)

1. `sorted_wrt_iff_nth_less` -> `source_sorted_wrt_nth_less`.
   Isabelle List.thy:5911 states the antecedent curried
   (`i < j --> j < length xs --> ...`); HOL4 conjoined it.  This is the
   entire residual of `list_L6049_sorted_iff_nth_mono_less`.
2. `inj_on_nth` -> `source_inj_on_nth`.  Isabelle List.thy:
   `distinct xs ==> ALL i:I. i < length xs ==> inj_on (nth xs) I`
   for an arbitrary index set; HOL4 specialised `I` to
   `count (LENGTH xs)` and dropped the premise.
3. `foldr_fold` -> `source_foldr_fold`.  Isabelle requires the
   operations to commute only on elements of `xs`
   (`x : set xs ==> y : set xs ==> f y o f x = f x o f y`) and
   concludes for that `xs`; HOL4 required global commutation and
   concluded for every list.
4. `refl_on_def` -> `source_refl_on_def`.  Isabelle2025-2
   Relation.thy:153-154 is `refl_on A r <-> (ALL x:A. (x,x) : r)`;
   HOL4 stated the pre-2023 definition, which also carries
   `r SUBSET A * A`.  The cited line (List.thy:7995-7996) is not
   `refl_on` at all.  Knock-on: `equiv_def` states
   `r SUBSET A * A /\ refl_on A r /\ sym r /\ trans r`, and
   `source_equiv_def` omitted the first conjunct -- the two errors
   cancelled for `equiv` and did not for `refl_on`.
5. `zip_append1` -> `source_zip_append1`.  Isabelle List.thy:2739 is
   `zip (xs@ys) zs = zip xs (take (length xs) zs) @
   zip ys (drop (length xs) zs)`; HOL4 stated List.thy:2749's
   `zip_append` instead.  That statement **is** the goal of
   `list_L2786_zip_append`, so the recipe was handing the measured
   theorem back to itself.
6. `zip_append2` -> `library "rich_list" "ZIP_APPEND"`.  Isabelle
   List.thy:2744 is the mirror of `zip_append1`; `ZIP_APPEND` is
   `zip_append` again, reversed.

HOL4's `ZIP` is total and truncating (`listScript.sml:1712`:
`ZIP ([],l) = []`, `ZIP (l,[]) = []`, cons otherwise), so `zip_append1`
and `zip_append2` are statable as Isabelle states them; no truncating
`source_zip` is needed.

### Checked and faithful (the false-positive classes)

  - A type-class assumption becomes a premise (`WeakLinearOrder le`,
    `transitive`/`antisymmetric`, `StrongLinearOrder`) -- 20+ entries.
  - `x : set xs ==> P x` rendered `EVERY P xs` (`takeWhile_append2`,
    `dropWhile_append2`).
  - A locale assumption made explicit (`inj_on f S` in
    `sorted_key_list_of_set_unique`).
  - A set equality rendered as its membership iff (`set_conv_nth`,
    `set_zip`, `ran_distinct`, `these_def`).
  - An Isabelle constant with no HOL4 analogue unfolded to its
    definition (`f SUBSET_m g`, `dom`, `ran`, `lex`/`lenlex` to
    `LLEX`/`SHORTLEX`, `measures` to its recursion).
  - A derived characterisation in place of a definition Isabelle gives
    via another constant (`of_char`/`char_of` to `ORD`/`CHR`,
    `take_bit` to `MOD`, `extract` to `SPLITP`).

Ten citations whose Isabelle statement the first search missed
(`extract_def`, `strict_sorted_equal`, `measures_def`,
`trans_list_step_def`, `these_def`, `sorted_wrt_drop`, `hd_def`,
`indexed_from_eq_zip`, `list_ex1_iff`, `take_bit_eq_mod`) were
re-searched over the whole of `~/.local/opt/Isabelle2025-2/src` and all
but `indexed_from_eq_zip` located and confirmed faithful.
`indexed_from` does not occur anywhere in the Isabelle sources; the
HOL4 theorem is named `source_indexed_from_bridge` and is a bridge, not
a translation.

### D-32 library half (157 `library "thy" "THM"` citations)

Method: dump each HOL4 theorem with `DB.fetch` from a `bin/hol`
session in `src/auto/benchmarks`, pair with the Isabelle statement,
compare.  Caveat learned the hard way: the dump reads the *bare*
theorem, so a citation already wrapped in `symmetric`/`first_case`
looks wrong when it is right -- `case_prod_eta` and `hd_conv_nth` were
flagged and then cleared that way.  Every finding below was re-read
against its entry text in `benchNames.sml`.

Corrected:

  - `sym` -> `bool$EQ_SYM_EQ`.  Isabelle's `sym` is the implication
    `s = t ==> t = s`; the iff is `eq_commute`, which already has its
    own entry pointing at the same theorem.  Now `bool$EQ_SYM`.
  - `pairwise_def`, `pairwiseI` -> `pred_set$pairwise_def`.  HOL4's
    `pairwise` omits the `x <> y` guard Isabelle's carries, so it is a
    different predicate and does not occur in any translated goal --
    every `pairwise` goal writes Isabelle's definition out.  Now
    `inlined`, and `pairwiseI` `native`.
  - `listrel_subset` -> `list$LIST_REL_MEM_IMP`, which is a different
    theorem entirely (`LIST_REL P xs ys /\ MEM x xs ==> ?y. ...`).
    The translation already has the right one:
    `source_LIST_REL_in_lists`.
  - `lfp_unfold[OF monoI, of F]` -> `fixedPoint$lfp_fixedpoint`, which
    bundles the fixed-point equation with leastness; the method names
    only the first.  Now `first_case`.
  - `Min_in` -> `pred_set$MIN_SET_LEM`, which bundles `Min_in` with
    `Min_le`.  Now `first_case`.
  - `le_Suc_eq` -> `arithmetic$LE`, which bundles it with
    `n <= 0 <=> n = 0`.  Now `later_cases`, a new combinator beside
    `first_case`.
  - `set_replicate_conv_if` -> `rich_list$IS_EL_REPLICATE`, which is
    Isabelle's `in_set_replicate` -- and that is the statement of
    `list_L5001_in_set_replicate`, so the recipe handed that goal
    itself.  Now `source_set_replicate_conv_if`.
  - `image_constant` -> `pred_set$IMAGE_CONST`, which is Isabelle's
    `image_constant_conv`.  Now `source_image_constant`.
  - `distinct_zipI1` -> `list$ALL_DISTINCT_ZIP`, which carries an
    equal-length premise Isabelle's does not need.  Now
    `source_distinct_zipI1`.
  - `butlast_append` -> `rich_list$FRONT_APPEND_NOT_NIL`, which is
    only the `ys <> []` branch.  Now `source_butlast_append`.
  - `zip_append2` -> `rich_list$ZIP_APPEND`, which is `zip_append`
    reversed.  Now `source_zip_append2`.

Noted, not corrected -- HOL4's library states the analogue with a
condition its Isabelle counterpart does not need, and there is no
stronger HOL4 theorem to name.  These make a goal harder, never
easier, so none of them inflates the parity number:

  - `card_image` -> `CARD_IMAGE_INJ` adds `FINITE s`.
  - `finite_imageD` -> `INJECTIVE_IMAGE_FINITE` asks for injectivity
    on the whole type rather than on `A`.
  - `map_of_eq_Some_iff` -> `ALOOKUP_ALL_DISTINCT_MEM` is one
    direction of the iff, so the `[symmetric]` entry beside it flips
    an implication's conclusion rather than the iff.
  - `distinct_map` -> `ALL_DISTINCT_MAP` + `ALL_DISTINCT_MAP_INJ`, the
    two halves of Isabelle's iff.
  - `Nat.gr0_conv_Suc` -> `num_CASES` states the case split rather
    than the equivalence.

Separate concern, recorded here and not acted on: the `the_elem`
family.  `set_L1844`, `set_L1847` and their neighbours are translated
with HOL4's `CHOICE` where Isabelle has `the_elem X = (THE x. X = {x})`,
so `the_elem_def` can only resolve to `CHOICE_DEF`, which is not a
definition of the constant the goal names.  Fixing it means restating
the goals, which is goal translation rather than citation translation.

Found late, in the same class and corrected with the rest:

  - `sorted_iff_nth_mono_less` -> `sorting$SORTED_EL_LESS`, which
    conjoins the two antecedents Isabelle curries (List.thy:5993 in
    Isabelle2025-2) and is stated on HOL4's own SORTED rather than on
    [source_sorted].  Now `source_sorted_iff_nth_mono_less`, a
    translation of the cited lemma.  The citation belongs to
    `list_L6053`, whose Isabelle proof is
    `by (auto simp: sorted_iff_nth_mono_less nat_less_le)` -- so
    Isabelle too proves that goal from the statement of `list_L6049`,
    and handing it over is parity, not circularity.

Proof repairs the corrections forced, both validated in isolation
before the theory was rebuilt:

  - `source_fold_commute`: restricting the commutation hypothesis to
    the list's elements made `metis_tac[]` diverge (the build died at
    32 GiB).  The proof now names the step it needs: commute [h] past
    [value], substitute, and apply the induction hypothesis.
  - `source_foldr_fold`: same cause.  The pointwise form of the
    hypothesis has to be derived by hand -- `simp` will not
    instantiate a universally quantified antecedent -- and the last
    two steps close by `ACCEPT_TAC` rather than `simp`, because
    [op a (op b x) = op b (op a x)] is permutative and ordered
    rewriting will not fire it.

## D-33 -- the classical search expanded goal 1 and nothing else

`list_L4762_length_removeAll_less`
(`MEM value xs ==> LENGTH (removeAll value xs) < LENGTH xs`, source
method `by (auto dest: length_filter_less simp add:
removeAll_filter_not_eq)`) did not close, and the class record filed it
under *filter normalisation* -- a guess, not a residual reading.  The
residual after the simp half is
`x IN set xs ==> LENGTH (FILTER (\y. x <> y) xs) < LENGTH xs`, which is
exactly what the cited `length_filter_less` discharges, so the question
was why a declared `dest` rule was not applied.

**Diagnosis.**  The classical depth search always expanded goal
position 1, and inside an inference's children `solve_many` solved them
in the order the rule made them.  `length_filter_less` as a destruction
rule leaves two children: the premise `~ ?P value`, which *claims* the
rule's own unknown, and the goal carrying the new assumption, which the
caller's goal settles.  Nothing in the premise's conclusion constrains
`?P`, so the only step that closes it is one that guesses `?P`, while
the sibling binds it outright.  Taking the premise first therefore
abandoned a conjunction that is solvable, and the rule was unusable at
any bound.  Measured directly: `depth_step` on the premise gives 0
results, on the sibling 3, and the goal closes.

Isabelle's counterpart has the same goal-selection rule -- `depth_tac`
(`src/Provers/classical.ML:715` @ Isabelle2025-2) always takes the first
subgoal -- and reaches those states by full higher-order unification
instead, enumerating instances of the undetermined premise (`\a. False`,
`\a. ~ bdd_below (?A a)`, ...) until one happens to fit a sibling.
Measured on the residual in Isabelle2025-2: plain `auto` fails, plain
`simp` fails, `Blast.depth_tac 4` fails, and `Classical.depth_tac 4`
with `length_filter_less [dest]` succeeds in about a second.  So the
shortfall is a real strength gap in our search, and selecting the goal
is a cheaper route to the same strength than enumerating instances.

**The engine change.**  `clasetGoal.stands_on_unknown` says whether what
a goal claims still carries a metavariable the store has not bound.
Two places consult it:

  - `classicalLib.expand_settled_first` expands the first goal that does
    not stand on an unknown, and goal 1 when they all do; `depth_driver`
    uses it.
  - `clasetStep.depth_step` takes an inference's children in the same
    order, re-read against the children that are left, since solving one
    moves the rest down into its place.

Both are *orders*, not choices: exactly one goal is expanded per state
either way, every child of an inference is still solved, and each is
still offered all of its solutions, so a state whose goals all stand
settled is searched exactly as before.  Only the conclusion counts -- an
unknown in the assumptions is what a step reading that assumption
against the conclusion settles, and deferring on that would defer both
children of the pair above, which is the state the change exists to
reach.

**The first version, and what it cost.**  The first attempt selected the
first goal that admitted *any* step, and inside `solve_many` the first
child that admitted a solution.  That is a wider search rather than an
order: a state that used to die now expands its later goals instead.
It closed L4762, and `product_type_L1100_Collect_split_mono_strong`
went from 1.0s to over 120s -- found by the level-2 `listmap` run,
which reported it as the family's only drift, and attributed by
rebuilding the engine without the change (1.026s) and with it
(timeout at a 120s budget).  Restated on the unknown, L1100 is 0.987s
and L4762 still closes in 0.081s.

**Ablation.**  `stands_on_unknown` stubbed to `false` at its definition:
the first new test fails.  Only the depth driver's use of it removed:
the two bounded-depth cases pass and the `CS_FAST_TAC` case fails, so
each call site carries its own driver.  Markers grepped out and the
suite re-run green (221 OK).

**Regression test** (`src/auto/classical/selftest.sml`, three cases): an
unsafe `Dest` rule whose conclusion carries an unknown none of its own
premises fixes, in a claset holding nothing else, so the rule is the
only route to the goal.  `CS_DEPTH_SOLVE_TAC`, `CS_DEEPEN_TAC` and
`CS_FAST_TAC` each close it.

**Goals it moved.**  `list_L4762_length_removeAll_less` solves (`auto`
with its recipe's facts, 0.08s) and leaves the *filter normalisation*
class.  The class's remaining member,
`list_L1838_partition_filter_conv`, was re-read at the same time and
does not belong under that cause either: its residual equates
`FILTER (\item. ~f item) xs` with `FILTER ($~ o f) xs`, which agree
pointwise in an argument position where neither is applied.  The source
method never meets it -- `partition_filter1/2` fold both filters back
into the `partition` the translation had to inline -- and Isabelle's own
`simp` does not close the inlined form either (measured 2026-09-18).
The record is restated rather than inherited.

## D-34 -- a set the source reads ambiently and HOL4 reads nowhere

`list_L4011_length_remdups_concat`
(`LENGTH (nub (FLAT xss)) = CARD (BIGUNION (IMAGE set (set xss)))`,
source method `by (simp add: distinct_card [symmetric])`) was filed
under a class called *finite cardinality*, whose note said "the residual
is a CARD identity over a finite set built from a list".  Measured, the
residual is
`CARD (set (FLAT xss)) = CARD (BIGUNION (IMAGE set (set xss)))` -- not a
cardinality problem at all.  Both sides are the cardinality of one set
under two readings, and the simp half had already done everything the
citation asks: `distinct_card [symmetric]` turned the length into a
CARD, and `set (nub l) = set l` reduced the nub away.

**Diagnosis.**  Isabelle's `set_concat` (`src/HOL/List.thy:1521`) is
`[simp]`, so the flattened list is read as the union it is wherever it
stands.  HOL4's `listTheory.LIST_TO_SET_FLAT` is declared to nothing:
measured, `SIMP_CONV (srw_ss()) []` leaves both `set (FLAT ls)` and
`set (MAP f l)` untouched, where Isabelle has `set_concat` and
`set_map` ambient.  The seeds layer already declares this source rule
-- but in the *membership* reading, as `MEM_FLAT_AUTO`, on the argument
that a goal's flattened list is met under a membership.  This goal is
the case that argument does not cover: the set stands under a `CARD`,
with no membership around it, so nothing fires.

**The engine change.**  `listAutoSeed` gains `LIST_TO_SET_FLAT_AUTO`,
`set (FLAT ls) = BIGUNION (IMAGE set (set ls))`, declared `[simp]`.  It
is stated in the source's own image form rather than HOL4's
`LIST_TO_SET_FLAT`, whose `set (MAP set ls)` right-hand side would then
need the image reading of a mapped list -- which this layer declines to
declare as a rewrite, for the reason recorded beside `MEM_FLAT_AUTO`
(an image rewrite reaches an enclosing membership before the MAP
beneath it, and the ambient zip projections then never see the MAP they
reduce).

A membership still meets `MEM_FLAT_AUTO` first, which is not an
argument but a measurement: the pre-existing seeds test "what the
flattened list omits every inner list omits" passes unchanged with the
set reading declared.

**Ablation.**  The `[simp]` attribute removed from
`LIST_TO_SET_FLAT_AUTO`: the new seeds test fails, the membership test
still passes.  Marker grepped out and the suite re-run green (52 OK).

**Regression test** (`src/auto/seeds/selftest.sml`): a flattened list
standing under a function of sets, which is neither a corpus entry nor
the rule, closed by simplification alone.

**Goals it moved.**  `list_L4011_length_remdups_concat` solves in
0.036s.  The *finite cardinality* class is deleted: its other member,
`list_L6770_sorted_key_list_of_set_unique`, was re-read at the same
time and its residual turns on
`source_sorted_key_list_of_set le function domain = target` in both
halves of its iff, so it joins *sorted list of a set*, which is the
cause it shares.

## D-35 -- a cited rewrite reached the outermost redex, not the innermost

HOL4 rewrites the outermost redex first and Isabelle the innermost, so
one rule set reaches two normal forms.  `set_zip` is the shape where it
tells: its left side is the set of a zip of two pattern variables, so
it fires above every rule about the zip's own head and re-embeds the
lists under an index, where `zip_append` -- simp in List.thy -- no
longer reaches them.

**The engine change** (`e57f83462`).  A rewrite a method cites can be
installed as a low-priority reducer, which the traversal offers a
subject the rewrites and the descent have both left alone: Isabelle's
order for such a rule.  That is the fragment `iff_bottom_up` already
uses for a *declared* rule; this is the same fragment for a rule
installed for one invocation.  Which citations take it is recorded once
beside the name table, by the rule's shape, never per goal.  Isabelle's
ambient rules the same path needs are seeded alongside: `zip_append`,
and the three that settle a curried relation inclusion (`subsetI`,
`subsetD`, `subsetCE`, a relation being a set of pairs there, where
HOL4's `RSUBSET` had no counterpart of any).

**Ablation.**  The shape test removed: the zip goals return to the
re-embedded normal form.

**Regression test** (`clasimp/selftest.sml`, `seeds/selftest.sml`).

## D-36 -- the front and the last of an append had no spelling in common

`src/HOL/List.thy:2045,2085` declares `butlast_snoc` and
`append_butlast_last_id` simp, both stated on an append with a
singleton.  HOL4 states the pair on SNOC (`FRONT_SNOC`, `LAST_SNOC`)
and keeps `SNOC_APPEND` out of the simpset by design, so a front of an
append never reduces; `APPEND_FRONT_LAST` is declared to no simpset at
all.  Of the append form only LAST reduces, through `LAST_APPEND_CONS`,
and the two spellings never meet.

**The engine change** (`a26ac53d4`).  Both seeded in the append
spelling the source states them in.

**Ablation.**  Unseeded, both regression goals leave a residual under
`AUTO_TAC`; seeded, both close.

**Regression test** (`seeds/selftest.sml`): one reads a front off under
a REVERSE, the other reassembles under a further append.  Neither is a
corpus entry nor either rule.

## D-37 -- a segment of a sorted list had nothing stated about it

Isabelle declares `sorted_wrt_take` and `sorted_wrt_drop` simp in one
block at List.thy:5882; HOL4 states neither, so a residual about a
segment of a SORTED list had nothing to close it.

**The engine change** (`853182075`).  Both seeded.  Isabelle's
`sorted_wrt` is all-pairs and HOL4's SORTED adjacent, but the segment
rules hold for the adjacent reading with no side condition on the
relation either: `SORTED_APPEND_GEN` is unconditional and `TAKE_DROP`
splits the list.

**Ablation.**  With the two `[simp]` attributes removed the check
fails.

**Regression test** (`seeds/selftest.sml`): a segment of a segment, and
a segment under a stripped head.  Neither is a corpus entry.

## D-38 -- the extensional step was taken before the invocation's own rewrites

AUTO, FORCE and FASTFORCE opened with an unconditional extensional
step, and the harness opened its Auto/Force/Fastforce recipes with an
unconditional `SET_EQ_TAC`.  Both impose the membership reading before
the invocation's rewrites see the equation.  Where a side is a
constant-headed predicate short of an argument -- no set, every fact
about it stated applied -- the membership form meets nothing, and
nothing brings the two readings back together: taken first, the default
puts the equation out of `fun_eq_iff`'s reach for good.

**The engine change** (`03cff75af`).  The default stands down for a
supplied rewrite that states a reading of the equation.
`clasimpLib.states_a_reading` is that test: the rewrite's own left-hand
side is an unconditional equation between function-typed terms, which
is what `fun_eq_iff` and a membership reading are and what no other
rewrite is.  The test has to be that narrow -- read as "a supplied
rewrite takes the equation at its root" it is true nearly everywhere
(the ambient argument list goes to every corpus goal, and between them
its 89 rewrites match almost any statement) and the corpus loses some
200 goals with nothing gained.

A second defect surfaced in the same place: `Conv.REWR_CONV` rejects a
theorem it cannot read as a rewrite when it is *given* the theorem, not
when the conversion runs, so the rejection escapes a `can` handed the
conversion already built.  A conditional equation between two `BIGPRODi`
applications raised out of the test that way and, under the `TRY`
around the step, stood the extensional step down on every goal.  The
`can` now applies the conversion inside itself.

**Ablation.**  The gate ablated, the harness regression goal's residual
keeps `x IN source_superset (xs ++ zs)` on both branches.

**Regression test** (`clasimp/selftest.sml`, `benchmarks/selftest.sml`):
both non-entries.  clasimp's runs on `EVERY` and an `srw_ss`, where the
membership form is a dead end; the harness's needs a constant the
simpset does not unfold, since `EVERY` recovers through the corpus
simpset and would show nothing.

## D-39 -- which reading an equation takes was decided by the wrong test

An equation between functions is taken pointwise in one of two
readings, and which one was decided by whether either side was headed
by a constant.  That test is wrong for a constant that is a predicate
short of an argument and no set -- `IS_NONE`, a translated
`source_superset`, `EVERY`: every fact about them is stated applied, so
read as a membership the equation meets none of them.

**The engine change** (`41155d5c2`).  The reading is read off what the
invocation states: a side's head is taken to the membership only where
some rewrite of the invocation's own has a membership at that head for
its left-hand side, as the set, image, intersection and empty-set rules
do.  The heads are collected once where the tactic is built.  The
corpus's set-equality pass makes the same decision, and makes it where
`SET_EQ_TAC` reaches -- at each equation in the goal rather than once
for the goal, since a source lemma about when two sets are equal states
the equation inside an iff whose own conclusion is no set equation at
all.  It reads against the simpset extended with the invocation's own
rewrites, because Isabelle's `[iff]` declarations arrive as arguments;
`mem_Sigma_iff` is one of those.

**Ablation.**  Without the argument-sourced heads,
`product_type_L1159_times_eq_iff` fails with the Sigma equation left
unconverted among its assumptions; with the pass decided once for the
goal, sets loses `set_L872_Un_singleton_iff` and
`set_L875_singleton_Un_iff`.

**Goals it moved.**  `option_L361_equal_None_code_unfold_2`; nothing
lost across the six families.

## D-40 -- a cited rewrite lost its redex to an ambient rule above it

The same outermost/innermost divergence as D-35, at a different layer.
The context-first pass already runs the goal's own equations before the
ambient rules for that reason.  A rule the *method* names took the same
loss: `set_replicate_conv_if`'s redex sits under a membership the
ambient decomposition matches whole, so the ambient rule reaches it
first and the `if` whose condition the case split would lift over the
goal is never built.

**The engine change** (`ddfe5441e`).  The pass now carries the
invocation's rewrites too.  Two kinds stay out of it: one the ambient
simpset has a rule about at the same redex -- `disjnt_def` beside
`DISJOINT_INSERT` -- is competing at one node rather than losing a
subterm, and unfolding it first leaves an intersection the ambient rule
no longer recognises; one that reproduces its own left-hand side, as
`upt_rec` does, makes progress only against a simpset that reduces what
it builds, which this pass does not carry.

**Regression test** (`clasimp/selftest.sml`).

## D-41 -- the miniscoping laws were proved and declared nowhere

Isabelle declares the twelve miniscoping laws simp; HOL4 proves all
twelve and declares none, so a quantifier whose body has a side its
bound variable does not occur in keeps the whole body in scope, and a
rule stated of the smaller scope never meets its redex.

**The engine change** (`74eae2ec3`).  Declared through a new
`[simp_bottom_up]`: the reducer `iff_bottom_up` already uses, without
the claset halves, because HOL4 reaches a quantifier before its body
and a law fired there pushes the quantifier past a side the body's own
antecedent had not yet been read with.  Both reducers now match
higher-order, which is what these laws are stated as.  Declaring them
reshapes one thing the subgoaler relied on: a condition whose variables
the left-hand side leaves open arrives existentially closed over the
premises' conjunction, and the law leaves the quantifier over the
single conjunct its variable occurs in, where no assumption meets it.
The subgoaler now reads the condition with those existentials pulled
back out and proves the original through the conversion.

**Goals it moved.**  sets +2 (`set_L421_ball_triv`,
`set_L425_bex_triv`); no family loses a goal.

## D-42 -- a mapped membership was destructed unsafely where Isabelle destructs it safely

`MEM_MAP_CASES_AUTO` stood as an unsafe destruction where Isabelle
declares its counterpart `imageE [elim!]`.  The reading behind that --
that a safe elimination whose major premise is entirely schematic meets
the undetermined literals a witness-guessing branch leaves behind --
costs a goal and buys none.

**The engine change** (`cb7ddc1d5`).  Declared safe.  Measured across
the six families the safe class loses nothing, and it is what takes
`list_L7054_set_trans_list_step_subset_trancl` apart: a membership in a
FLAT over a MAP over a FILTER stands past the two stages the assigned
method runs the classical leg to, and declared unsafe each
decomposition spends a stage of those two.  `set_L1610_Pow_Compl`, the
witness-guessing goal the unsafe reading was chosen for, runs to its
budget under either class.

**Regression test** (`seeds/selftest.sml`): the two goals the
measurement put the boundary between; neither is a corpus entry, and
the second -- two decompositions with an implication to walk beyond
them -- is left open when the rule is declared unsafe.

## D-43 -- the transitive closure had no rules at all

HOL4 declares nothing about `set_relation$transitive_closure` -- no
rewrite, no claset rule, no solver -- so a closure literal is inert and
a goal that has to build one has no route.  Isabelle declares
`r_into_trancl [intro]` where it defines the closure and puts the
decision procedure of `src/Provers/trancl.ML` beside it as four unsafe
simp solvers.

**The engine change** (`7cab49dbd`).  The inductive definition's own
two rules are seeded, in the membership spelling `tc_rules` states and
the goals are written in, both unsafe: the join has to guess its
midpoint.

**Ablation.**  Measured on
`list_L7054_set_trans_list_step_subset_trancl`, and only beside D-42's
safe elimination: with that elimination and without these rules the
family run leaves the two edges found and the closure they have to be
built into standing; with both the goal closes in 0.09s.  Neither alone
closes it.

## D-44 -- a membership in a union of an image stopped one layer in

`MEM_FLAT` left `?l. MEM l (MAP f xs) /\ MEM y l`, whose `l` is fixed
only by an equation under a further existential, and measured on both
provers neither simplifier eliminates a quantifier so fixed.  The layer
beneath was never exposed and the search was left guessing the list:
`list_L8705_set_relcomp` ran to its bound in 0.8s with two residuals,
and deepening made it worse -- AUTO at (4,4), (8,6) and (12,8) all ran
past 60s.

Isabelle reaches the same membership in one step.  `UN_iff`
(Complete_Lattices.thy:1052) and the image clause of `bex_simps`
(Set.thy:1663) are simp there, and what they buy is *applying the
function*: the union's element is named and the inner list put in its
place, beta-exposing the layer beneath, so simp alone takes the whole
nest to normal form with no search.  pred_set states both as
`IN_BIGUNION_IMAGE` and `EXISTS_IN_IMAGE` and declares neither.

**The engine change** (`b72014cde`).  Both declared, in their
membership reading for lists -- HOL4 states a list membership as MEM
and not as `IN set`, so the image rules do not reach one.  These are
not the image rewrite `listAutoSeed` declines for the zip projections:
a bare `MEM y (MAP f xs)` is untouched, and only a membership a
quantifier binds is taken, which is the position `MEM_FLAT_AUTO`'s own
right-hand side puts it in.

**Ablation.**  Ablated, the two-flatten regression goal goes from closed
in 0.16s to open; the one-flatten goal closes either way and is kept to
put the boundary where the measurement found it.

**Goals it moved.**  list/map 544 -> 545 (`list_L8705_set_relcomp`),
nothing lost; visible corpus 1000.

## D-45 -- an image membership was stated in the wrong conjunct order

Isabelle's `image_def` (Set.thy:883-884) exposes the bounded-domain
premise before the value equality; pred_set's `IN_IMAGE` states it
after.  The simplifier carries a conjunct's left siblings into it as
context, so only the source's order has the membership in hand when the
equality's right-hand side is rewritten -- which is what an equation
conditional on that membership needs.  Stated HOL4's way it never
applies, and that is the whole of `set_L968_image_cong`, whose method is
simp alone and whose search never runs (`expansions = 0`).

**The engine change** (`317d623bf`).  `IN_IMAGE_AUTO` restated in the
source's conjunct order, still `[iff]`, same content.

**Ablation.**  Probe im1: `hol4-order` leaves the goal unchanged,
`source-order` closes it outright.  The regression row fails with
pred_set's order restored.

**Regression test** (`seeds/selftest.sml`, "an image membership
rewrites under its domain premise").  It goes through `SIMP_CONV`, not
`AUTO_TAC`: a first attempt through `AUTO_TAC` on a SUBSET goal
**passed under its own ablation** and was discarded, the search
stripping the existential into assumptions where both conjuncts stand
side by side and the order cannot matter.  What the order decides is
the rewriter's reach, so the check has to be at the rewriter.

**Goals it moved.**  sets 342 -> 343, nothing lost; visible corpus 1000
-> 1001.

## D-46 -- a singleton witness the search settles but cannot name

Isabelle declares `singletonI [intro!]` (Set.thy:824) beside the iff on
`IN_SING`, and its own comment there says why: "Redundant?  But unlike
insertCI, it proves the subgoal immediately!".  The iff already derives
the safe introduction `x = y ==> x IN {y}`, but against an undetermined
set that settles the set on a singleton and leaves the equation naming
the element standing, so a branch denying another membership is offered
a set the equation has not fixed, and the arithmetic that would decide
the denial is handed a literal carrying an unsolved variable.

**The engine change** (`1c7a0047b`).  `IN_SING_I_AUTO[sintro]`, the
element in both places, so the rule closes its branch where it settles
the set.  `insertCI`'s classical form (:778) is **not** added: it closes
nothing here, and a safe intro is not free.

**Ablation.**  Probe p51 on `set_theory_L168`: ambient OPEN in 1.2s,
CLOSED in 1.35s with the rule, still OPEN with `insertCI` alone.

**Regression test** (`seeds/selftest.sml`, "a singleton witness is
settled by the membership alone").  Its premise is an order and not a
disequality, and that is measured: across eight variants (probe p52)
every goal whose denial comes from an order premise flips OPEN ->
CLOSED, and every goal whose denial is an assumption closes either way,
the assumption fixing the variable directly.  The first two attempts
used disequalities and passed under the ablation.

**Goals it moved.**  sets 343 -> 344 (`set_theory_L168`), nothing lost;
visible corpus 1001 -> 1002.

## D-47 -- a bounded quantifier over a cons was never split

Isabelle reads `set (x # xs)` as `insert x (set xs)`, so a bounded
quantifier over a cons meets the insert clauses of `ball_simps` and
`bex_simps` (Set.thy:1650,1660, both simp) and the head splits off
above the membership.  HOL4 spells list membership as MEM, whose own
cons equation is a simp rule too, and outermost-first the quantified
membership descends into *that* instead: the bound becomes a
disjunction and nothing stated on the quantifier matches it again.
`list_L8187_list_all_Cons_iff` and `list_L8195_list_ex_Cons_iff` both
ran at `expansions = 0` with that disjunctive residual standing.

Ruled out first: a missing distributive law (the residual is not closed
by the ambient simpset in the corpus world -- measured); a search-order
or depth hypothesis (nothing is searched); the goal's own
characterisation being the only route (A1 withholds `EVERY_DEF` /
`EXISTS_DEF`, but the cited `list_all_iff` / `list_ex_iff` translate to
`EVERY_MEM` and are supplied).

**The engine change** (`243413446`).  `FORALL_MEM_CONS_AUTO[simp]` and
`EXISTS_MEM_CONS_AUTO[simp]` in `seeds/listAutoSeedScript.sml`, the
list reading of the clause D-44 took to images.

**Ablation.**  Probe p55, run in the exact corpus exclusion world
(`markerLib.Excl "list$EVERY_DEF"`, `markerLib.Excl "rich_list$ALL_EL"`,
plus the cited `EVERY_MEM`): `corpus-all` reproduces the residual
exactly, both clauses take it to `T`, and `clause-alone` shows the
clause is reached before MEM's cons equation.  Ablation ab4: the
regression row FAILED with the `[simp]` attributes off, OK restored,
marker count 0, suite green both ways.

**Regression test** (`seeds/selftest.sml`, "a bounded quantifier over a
cons splits off the head").  A first draft restated the rule itself and
was discarded; the row asks for the clause twice over, at a list of two
whose tail is a variable, which is a consequence and not the statement.

**Goals it moved.**  listmap 545 -> 547, nothing lost; visible corpus
1002 -> 1004.

## D-48 -- an iteration at a successor was inert

Isabelle's `funpow` is a primrec, so its own two equations are simp,
and the successor clause associates the new application outermost:
`(f ^^ Suc n) x = f ((f ^^ n) x)` (Nat.thy:1472).  HOL4 defines FUNPOW
with the other association -- which is Isabelle's `funpow_Suc_right`,
deliberately *not* simp there -- and states the source's form as
`arithmeticTheory.FUNPOW_SUC`, declared to no simpset.  So an iteration
at a successor is inert and no fact about the iterated function reaches
the application the successor adds.  `list_L5194_rotate_Suc` ran at
`expansions = 0` with that equation standing as its whole residual.

**The engine change** (`5d43cfb76`).  `FUNPOW_SUC_AUTO[simp]` in
`seeds/arithmeticAutoSeedScript.sml`, in the source's association
alone: the other association is HOL4's own definition and stays where
HOL4 put it, or the two would rewrite against each other.  The zero
clause needs nothing -- `FUNPOW_0` is already ambient.

One divergence from the source, measured rather than argued: HOL4
normalises a numeral to a successor for a rule that asks for one, so
the declaration also expands `FUNPOW f 3 x` to `f (f (f x))`, which the
ambient layer leaves alone and which Isabelle's own rule does not do,
its numerals not being successors.  The six-family measurement is what
justified keeping it.

**Ablation.**  Probe p61: the residual is `<unchanged>` at the ambient
simpset and goes to `T` with `FUNPOW_SUC` alone.  Ablation ab5: the new
row FAILED with the `[simp]` attribute off, OK restored, marker count
0.

**Regression test** (`seeds/selftest.sml`, "a fact about the iterated
function reaches the step a successor adds"): not a corpus entry and
not the rule -- what the clause buys is the outermost application,
exposed so that a fact about the iterated function, here an assumption,
reaches it.

**Goals it moved.**  list/map 547 -> 548 (`list_L5194_rotate_Suc`); no
family loses a goal.  Visible corpus 1004 -> 1005.

**Goals it did not.**  `list_L5207_rotate1_rotate_swap`, the other
member of its class, is untouched: its cited `funpow_swap1`
(`f ((f ^^ n) x) = (f ^^ n) (f x)`) has no HOL4 statement under any
name, and the name table's `arithmetic$FUNPOW_COMM` is the commuting
law between two iterations, which the goal's shape does not meet.
Measured: the residual is `<unchanged>` under `FUNPOW_COMM`, under
`FUNPOW_SUC`, and under both.

## D-49 -- surjectivity onto a set is an atom where the source has none

**Diagnosis.**  Isabelle states no constant for surjectivity onto a
set.  `bij_betw_def` (`src/HOL/Fun.thy:143`) unfolds to
`inj_on f A /\ f ` A = B`, and `surj` (`:155-156`) is an abbreviation
for `range f = UNIV`, so the claim always reaches a method as an image
equation and the ambient image membership reads it.  HOL4 states it as
the constant `SURJ` and the ambient layer had nothing on it: the name
table resolves `bij_betw_def` to `pred_set$BIJ_DEF`, which hands a
method `INJ f s t /\ SURJ f s t`, and the second conjunct stood
unreduced.  Measured (probe p63): with the recipe's own arguments the
`SURJ` half of `list_L3919_bij_betw_nth` is OPEN, and the whole goal
leaves two residuals, one per conjunct.

**The engine change.**  `seeds/pred_setAutoSeedScript.sml`:
`SURJ_IMAGE_AUTO[simp]`, `pred_set$IMAGE_SURJ` restated --
`SURJ f s t <=> IMAGE f s = t`.  The bridge equation is ambient here
for the reason the notation is ambient there.

**Ablation.**  Probe p66 run A: the `SURJ` half closes in 0.013s with
`IMAGE_SURJ` supplied as a rewrite, and run B takes the goal's two
residuals down to one.  Ablation ab6: the new row FAILED with the
`[simp]` attribute off -- the one failure in the suite -- OK restored,
marker count 0.

**Regression test** (`seeds/selftest.sml`, "a surjectivity is read
through the image membership"): not a corpus entry and not the rule --
it asks for the clause on the goal side and on the assumption side at
once, a surjectivity onto an image and a membership read out of a
surjective assumption.

**Goals it moved.**  Sweep sw9, six families: list/map 542 -> 544, the
other five unchanged (sets 330, classical 27, linarith 48, presburger
36, algebra 3), nothing lost anywhere.  Visible corpus 1005 -> 1007.
The two are `product_type_L1329_bij_betw_map_prod` and
`product_type_L988_bij_swap`, which is the whole of two shortfall
classes: "the surjective half is an atom" and "the inlined swap".  The
second is a surplus rather than parity -- its record states, measured,
that Isabelle's own `auto` does not close the inlined form.

**Goals it did not.**  `list_L3919_bij_betw_nth`, the goal the
diagnosis came from, still has its injective half open; that is a
second and independent root cause, recorded in the queue.

## D-50 -- a reversal stands between a law and the append it is stated on

**Diagnosis.**  Isabelle declares `rev_append [simp]`
(`src/HOL/List.thy:1222`); HOL4 exports `listTheory.REVERSE_APPEND` to
no simpset and no seed declared it.  The three goals of the `fold
direction` class all cite `foldr_conv_fold`, which rewrites `FOLDR`
into the translation's `source_fold` over a `REVERSE`, and that is
where Isabelle's own proofs continue into the fold laws.  Measured
(probe fold1, the three goals with diagnostics): `list_L3421_foldr_append`
leaves

    source_fold f (REVERSE (xs ++ ys)) a =
    source_fold f (REVERSE xs) (source_fold f (REVERSE ys) a)

with `source_fold_append` already in the recipe and already ambient --
`benchAmbient`'s declared results carry it.  The one step missing is
the reversal moving past the append, which is what puts the append
where that law is stated.  The earlier record read this as A1
withholding the append law because the goal is it; the measurement
refutes that, the law the source route needs being
`source_fold_append` and not `FOLDR_APPEND`.

**The engine change.**  `seeds/listAutoSeedScript.sml`:
`REVERSE_APPEND_AUTO`, `listTheory.REVERSE_APPEND` declared `simp`.

**Ablation.**  ab7 with the declaration commented out behind an
`ABLATION-D50` marker: the new row is the suite's one FAILED, 51 OK
before it; restored, 67 OK and 0 FAILED; marker count 0 in both files.
A first attempt at the test used `AUTO_TAC` and stayed green under the
ablation -- the search closes those goals by an induction the
simplifier does not take -- so the test is the simplifier alone, which
is what the source declares the rule to.

**Regression test** (`seeds/selftest.sml`, "a reversal is moved past
an append"): neither goal is a corpus entry and neither is the rule.
The first is a `FOLDL` over a reversed append with `FOLDL_APPEND`
supplied, which mirrors what the corpus recipe supplies and what the
citation leaves; the second puts the reversal where the ambient
involution reaches it.

**Goals it moved.**  Sweep sw12, six families: list/map 544 -> 545,
the other five unchanged (sets 330, classical 27, linarith 48,
presburger 36, algebra 3) and exit 0 in all five, so no goal anywhere
changed status but the one.  The listmap drift set is exactly
`+[list_L3421_foldr_append]`, nothing lost.  Visible corpus
1007 -> 1008.

**Goals it did not.**  `list_L3427_foldr_map` and
`list_L3430_foldr_filter`, the other two of the class, are a second
and independent cause and stay: Isabelle states `fold_map` and
`fold_filter` at the function level -- `fold (g o f)` and
`fold (%x. if P x then f x else id)` -- and the goal's own right-hand
side carries that spelling, so the rewrite lands on it.  The
translation states both applied to the accumulator, so what the
citation leaves is the goal's composition against a lambda agreeing
with it pointwise:

    source_fold (\value. g (f value)) (REVERSE xs) a =
    source_fold (g o f) (REVERSE xs) a

The layer's extensionality step has already taken the equation
pointwise in the accumulator -- the filter residual carries the `!x`
it leaves -- and what remains stands in an argument position of
`source_fold`, where no extensionality reaches it.  Restating the two
translated laws the way the source states them is corpus work and
outside Phase D's scope.

## D-51 -- an equation the search would have substituted, dissolved

**Diagnosis.**  `set_L1125_image_Pow_surj` is
`IMAGE f A = B ==> IMAGE (IMAGE f) (POW A) = POW B`, method
`by (blast elim: subset_imageE)`.  Isabelle closes it in under a
second.  Here it ran to the budget: 30.1s, 3055 tableau branches,
11062 inferences, expansions=0.

The rules are not missing.  `set_L1122_image_Pow_mono` is the same
statement with `SUBSET` for `=` and the same recipe closes it in
0.011s; `SUBSET_ANTISYM` is seeded `sintro` and
`SET_EQUALITY_CASES_AUTO` `elim`, which are Isabelle's `equalityI` and
`equalityCE`; and the cited `subset_imageE` is faithfully translated
as `source_subset_imageE` and does reach the recipe -- the assigned
recipe prints as
`BLAST_TAC[elim-unsafe(parityTranslation$source_subset_imageE)]`.

What separated the two goals was the corpus's own set-equality
pre-pass.  Under `HOLBENCHBLASTRESIDUAL=1`:

    set_L1122   IMAGE v_f0 v_A0 SUBSET v_B0 ==> ...   (pass never fires)
    set_L928    v_B0 SUBSET IMAGE v_f0 v_A0 <=> ...   (pass took the
                inner equation only)
    set_L1125   (!x. (?item. item IN v_A0 /\ x = v_f0 item) <=>
                     x IN v_B0) ==>
                !x. (?item. item SUBSET v_A0 /\ x = IMAGE v_f0 item)
                    <=> x SUBSET v_B0

The Blast recipe is the one recipe that runs `hurdUtils.SET_EQ_TAC`
raw where the others go through the guarded `set_equality_pass`, and
its `ONCE_DEPTH_CONV` reaches the *hypothesis*.  Dissolving it costs
two things at once.  The engine's `HypSubst` step
(`blastSearch.sml:1575`, oriented by `orient` at `:770` on a variable
side) loses the equation it would have eliminated; and with `v_B0` no
longer substituted by `IMAGE v_f0 v_A0`, the last `IMAGE` standing
under a `SUBSET` is gone -- which is exactly the major premise of
`source_subset_imageE`.  The supplied rule cannot match anywhere in
that residual, so the 3055 branches are blind search.  Isabelle's
`blast` never unfolds an equation at all; it substitutes it.

**The change.**  `benchLib.sml`, Blast recipe only: the pre-pass
leaves an equation with a variable on one side that does not occur in
the other -- the engine's own `orient` test for what `HypSubst` can
eliminate.  A shape test, not a goal name.  It is harness code, not an
engine file, so it is a corpus commit; the owner settled that scope
question on 2026-09-21.

**Ablation.**  Marker `ABLATION D-51` restores the unguarded pass.

**The regression test.**  `benchmarks/selftest.sml`, "a hypothesis the
search substitutes survives the blast pre-pass": a hypothesis equation
plus a supplied `subset_imageE`, neither the goal nor the rule a
corpus entry.

A second ablation was run against a neighbouring row and changed
nothing in the fix.  `stranded_rule_goal` exists to measure the
rule-carrying the pass needs, and `ABLATION D-51B` -- `carried` never
consulted -- leaves it green.  It does so at HEAD too, so the row had
already stopped measuring that mechanism before this change: the
30.3s against 3.9s its comment quoted has rotted, the ambient claset
now closing the membership reading without the carried rule.  Three
restatements were tried and none recovers it -- an intersection keeps
the pass on but puts the goal out of reach altogether, failing at a
60s budget, while an empty union and a singleton close without the
rule just as the variable does -- so the goal is left as it stood and
the comment now says what is true.  That the `carried` mechanism is
untested is a pre-existing corpus gap, recorded rather than widened
into this change.

**Goals it moved.**  `set_L1125_image_Pow_surj`, 30.1s timeout ->
0.016s.  Visible corpus 1008 -> 1009.  Six families exit 0; the eight
sets goals still open are exactly the eight registered shortfalls.

**Goals it did not.**  `set_L1847_is_singleton_the_elem` has the same
cause under a different recipe -- its record already says the
membership reading is what loses it, and that standing the pass down
"is a corpus decision to be measured across the families".  Its method
is `auto`, so it runs the guarded `set_equality_pass`, which this
change does not touch; extending the guard there is a wider change
wanting its own sweep.  `set_L1607_Pow_insert` and
`set_L1610_Pow_Compl` are the witness their method supplies, now
settled against Isabelle itself: its own `blast` closes `Pow_insert`
in under a second with `image_eqI [where ?x = "u - {a}" for u]` and
does not return in 300s without it, so the instantiation is
load-bearing and the recipe compiler's inability to represent it is
the whole gap.

## D-52 -- a fact assumed at a type the goal never states it at

**Diagnosis.**  `list_L6138_map_sorted_distinct_set_unique` is the one
listmap entry whose record said nothing but "the assigned tactic did
not return within the budget".  Source method
`using assms map_inj_on sorted_distinct_set_unique by fastforce`;
recipe `FASTFORCE_TAC[fact(source_map_inj_on),
fact(source_sorted_all_distinct_unique), ...]`; outcome `timeout` at
30.651s with `expansions=596` and `tableau_branches=0`.  Isabelle's
proof is two citations in a chain -- `sorted_distinct_set_unique` at
the mapped lists gives `MAP f xs = MAP f ys`, `map_inj_on` takes that
to `xs = ys` -- and both citations are represented and both reach the
recipe, so the gap is not a missing fact.  Stated one step at a time
the halves separate:

    injectivity step, source_map_inj_on as shipped   failed  1.338s
    injectivity step, the same fact on source_inj_on SOLVED  0.006s
    set xs = set ys ==> set (MAP f xs) = set (MAP f ys)
      with no extra rule at all                      SOLVED  0.047s
    sorted step, source_sorted_all_distinct_unique   failed  0.467s

The third row rules out a missing `set_map` seed: the ambient set
already makes that step.  Two separate causes remain, and this section
is the second of them.  (The first is a translation change -- Isabelle's
single `inj_on` is spelled `source_inj_on` at the goal's hypothesis and
`INJ f S UNIV` at `source_map_inj_on`'s premise, with
`source_inj_on_def` classed `Definition` and so not ambient, and the
two never meet.  It is a corpus commit of its own.)

The sorted step fails with everything it needs in front of it.  Under
`CLARSIMP_TAC [source_sorted_all_distinct_unique]` the residual carries
`transitive le`, `antisymmetric le`, both `source_sorted` premises,
both `ALL_DISTINCT` premises and `set (MAP f xs) = set (MAP f ys)` as
assumptions, with the rule itself beside them and the goal exactly its
conclusion; `FASTFORCE_TAC` still fails in 0.394s.  Measured against
the same goal:

    rule supplied as a fact                      failed  0.702s
    nothing supplied                             failed  0.042s
    rule declared an unsafe Intro rule           failed  0.047s
    rule declared an unsafe Dest rule            SOLVED  0.020s
    AMBIENT_METIS_TAC [rule]                     SOLVED  0.005s
    rule pre-specialised to the goal             SOLVED  0.293s

and, varying only the shape of the equation's two sides:

    two plain list variables                     SOLVED  0.018s
    MAP f xs and MAP f ys                        failed  0.363s
    REVERSE xs and REVERSE ys                    SOLVED  0.528s

The last three rows are what names the cause.  Compound conclusions as
such are not the trouble -- `REVERSE` closes -- and what separates
`REVERSE xs` from `MAP f xs` is the type: `REVERSE` keeps the goal at
the fact's own `:'a`, while `MAP f` puts the equation the fact must
close at `:'b`.

`clasetLib.goal_type_instances` is where a supplied fact's type
variables are settled, and it tested the goal's cover of them *by
name*: `source_sorted_all_distinct_unique` is at `:'a`, the goal
mentions `'a` and `'b` both, so nothing about the fact was alien, no
instance was built, and the fact was assumed at `:'a` -- a type no term
of the goal states it at.  The kernel fixes an assumption's type
variables, so nothing the goal states could ever meet it.  Every row
of the isolation above follows from that one test: the declared rule
closes the goal because a claset rule is instantiated per use, and
`metis` closes it for the same reason.

**The engine change.**  `src/auto/rules/clasetLib.sml`,
`goal_type_instances`.  Cover by name is dropped as the gate: the
instances the goal determines are now built whenever the fact has a
type variable the goal does not fix through a shared free variable.
What the fact's alien type variables now decide is narrower and is
what they can actually answer -- whether the citation *as written* is
worth keeping beside the instances.  A fact carrying a type variable
the goal never mentions states nothing at any type the goal is at, so
it is replaced; a fact whose type variables the goal does mention may
still be wanted as it stands -- `image_cong` meets an equality at the
element type and one at the image type, and the instance the goal
needs there is the citation itself -- so it is kept and the instances
are offered beside it.

This is engine code, not corpus or harness: `src/auto/rules` holds the
claset and fact infrastructure the `clasimp/`, `classical/` and
`blast/` procedures share, and the fix belongs at the shared
definition rather than in any one of them.  Phase D's scope sentence
enumerates the procedure directories and omits `rules/`; the change is
made there deliberately and is flagged here rather than pushed into a
consumer to satisfy the letter of the list.

**Ablation.**  Marker `ABLATION D-52` restores the by-name cover test
and the old tail.  The new regression row fails; the three
neighbouring `INSERT_FACTS_TAC` rows stay green, so what the marker
removes is exactly the new behaviour.  Marker grepped and removed.

**The regression test.**  `rules/selftest.sml`, "a fact is inserted at
a type the goal mentions elsewhere too": `REFL (FST ((x,x):'a#'a))`
against a goal at `:'b` that mentions `'a` through `g : 'a -> 'b`,
asserting both the instance and the citation among the assumptions.
Neither the fact nor the goal is a corpus entry.  The neighbouring row
"a fact the goal's type variables cover is inserted as written" was
widened in the same pass: it had asserted a singleton assumption list,
which this change falsifies, and its own comment argues only that the
citation must not be displaced, which is what it now asserts.

**Goals it moved.**  None, and the number is unchanged: visible corpus
1009, all six families exit 0 with the fix in place, so nothing
regressed either.  `list_L6138_map_sorted_distinct_set_unique` needs
all three of its causes closed and the third is still open -- with the
type repair now shipped and the spelling repair applied by hand the
goal still fails, at 8.299s, so the chaining of the two applications
plus the derived side condition remains undiagnosed.

What the fix is validated on is the measurement and the regression
row, not a status change.  Re-run through the rebuilt chain, from the
same objects the corpus binary loads, the sorted step that this
section is about goes from `failed 0.698s` to `SOLVED 0.324s` with the
fact exactly as the recipe supplies it; supplying the instance by hand
instead still closes it (0.047s) and the goal that pins the third
cause is unchanged at 8.3s either way, which is the cross-check that
the difference is the engine and not the probe.

One cost is worth recording.  Instances are search material, so a
search that used to fail against a frozen fact can now fail slower:
the corpus goal with the spelling repair alone and the sorted fact as
shipped runs 96.0s before failing, where its frozen predecessor had
nothing to chase.  No corpus goal changed status, so this buys nothing
and loses nothing today; if it ever shows up as a timeout it will show
up as one, and the answer is to narrow which instances are built, not
to restore cover by name.

**Goals it did not.**  `list_L6138` itself, per the third cause above.
Its shortfall record still says only "the assigned tactic did not
return within the budget", which says nothing; rewriting it to what is
measured is a corpus change and goes with the commit that carries the
spelling repair.

## D-53 -- an order premise the search cannot ask for

**Diagnosis.**  A translated goal states its order as a premise about
the relation -- `WeakLinearOrder le` -- where Isabelle reads the same
axioms off the `linorder` class, in scope wherever the type is.  The
`*_components_AUTO` family in `seeds/relationAutoSeedScript.sml` exists
to take that premise apart, and was declared `[simp]` alone.  A simp
declaration reaches one place: a conditional rewrite's side condition,
discharged by the simplifier's own condition solver.  It does not reach
a *rule's* premise.  A premise is not a subterm of the goal, so no
rewrite of the assumptions puts the component there, and where the rule
is a cited fact quantifying its own order variable -- the shape of the
sorted-unique chain `list_L6138` cites -- the component the goal owes it
stands under that fact's binder, out of every rewrite's reach.

Measured on that chain, with its two citations declared and the
`inj_on` spelling repaired by hand, so that the order premise is the
only thing left in the way (probes iso17-iso20):

    order premise as stated, components simp-only    failed   0.110s
    the same goal with the components declared       SOLVED   1.155s
    the order premise pre-decomposed by hand         SOLVED   0.966s

The last row is the control: writing `transitive le` and
`antisymmetric le` in place of `WeakLinearOrder le` closes the goal
with no new declaration at all, which is what says the gap is the
*reach* of the decomposition and not the decomposition itself.

**The engine change** (`seeds/relationAutoSeedScript.sml`).  All seven
`*_components_AUTO` theorems become `[simp, dest]`: `PreOrder`,
`Order`, `WeakOrder`, `StrongOrder`, `LinearOrder`, `StrongLinearOrder`
and `WeakLinearOrder`.  The rules are unchanged; only what the layer
declares them to changes.

Unsafe, and destruction rules, both halves measured on the same chain.
A `[forward]` declaration, which would leave the order premise standing
where a destruction takes it apart, delivers nothing -- the goal still
fails at 0.110s with it.  A safe declaration closes it just as the
unsafe one does (1.100s against 1.155s) and would take every order
premise apart on every goal that carries one, wanted or not, so the
unsafe declaration is the one that buys the reach without spending it
everywhere.

**Ablation** (marker `ABLATION D-53`, the seven attributes put back to
`[simp]`).  The new seeds row goes red -- "an order premise reaches a
rule's own premise ... FAILED", seeds selftest exit 1 -- while its
sibling row, "an order premise discharges an order side condition ...
OK", stays green: what the marker removes is the claset half alone and
the rewrite half is untouched.  Marker reverted and grepped: 0
remaining, 7 `[simp, dest]` in place.

**Regression test** (`seeds/selftest.sml`, "an order premise reaches a
rule's own premise").  An unsafe destruction rule whose own premise is
`transitive R`, declared for the invocation, against a goal carrying
`WeakLinearOrder le` and nothing else that offers transitivity.
Neither the rule nor the goal is a benchmark entry, and as with its
sibling the rule's content is beside the point -- only the premise it
asks for is under test -- so the two predicates it is stated over are
defined in the test and declared nowhere.  The declaration was
confirmed live end to end besides: the probe goal that failed at
0.110s closes at 0.271s from the ambient claset alone once the seeds
theory is rebuilt (iso29).

**Goals it moved.**  None, and the number is unchanged: visible corpus
1009.  All six families exit 0 with the change in place, so the solved
set is exactly the recorded one and nothing was lost either.  This is
one of the four causes `list_L6138` needs and closing it alone does not
close that goal.

**Goals it did not.**  `list_L6138` itself, which still needs the
`inj_on` spelling split closed -- the goal states
`parityTranslation$source_inj_on`, while the facts its method cites
(`source_map_inj_on`, `source_inj_onI`, `source_inj_onD`) are stated on
`INJ f s UNIV`, two spellings of the one Isabelle constant `inj_on`.
With everything else in place and the spelling as shipped the goal does
not return inside 240s; with the spelling repaired by hand it closes at
1.1s.  That is a translation change, not an engine one, and D-D13 puts
it outside this phase.

## D-54 -- a cited fact reaches the search only as an assumption

**Diagnosis.**  A corpus recipe gives the tactic the facts its Isabelle
method names, and `INSERT_FACTS_TAC` puts them in the assumptions.
Isabelle's `using f by fastforce` does more than that: the chained fact
is material its reasoner resolves against -- a rule whose premises
become the proof's own subgoals, instantiated per use.  An assumption
here is neither.  The classical engine builds its rule candidates from
the claset alone (`clasetStep.candidates`) and creates metavariables
for rules alone (`fresh`, via `Drule.SPECL`); an assumption is reached
only through the ambient quantifier and implication eliminations, a
step at a time, and a search that has to peel a five-premise citation
that way spends its budget before it can use it.

Measured on `list_L6138`'s chain -- its two citations supplied on
their own, which is *not* the goal's recipe: that also carries some
fifty ambient rewrites, and the difference turns out to matter (see
D-55) -- with D-53 in place and the `inj_on` spelling repaired by
hand, so that the routing is the only thing that varies:

    inserted only, as before this change     failed     75.2s
    declared as a rule and not inserted      SOLVED     1.136s

**The engine change** (`rules/clasetLib.sml`, `with_invocation_args`).
A supplied fact is routed by its shape.  One whose statement is an
implication is declared to the invocation claset as an unsafe
destruction rule and withheld from the assumptions; one that is not an
implication, and one the claset declines, is inserted exactly as
before, so the routing loses no fact.  A negation is not an implication
here -- `is_imp_only` keeps `~P` opaque -- which is what leaves a
negated fact where the tableau reads it as a literal.

The middle world is worth recording, because the decision took it first
(D-D14) and the measurement overturned it (D-D15):

    inserted *and* declared                  no return  >300s

The assumption is not redundant beside the rule.  It is a second route
to the same step, open at every node, and the search that carries both
does not come back.  D-D14 had read "declare as well as insert" off a
table whose declared rows had the facts declared and not supplied;
nothing in it had measured the two together.

**Ablation** (marker `ABLATION D-54`, the routing returning the claset
and the facts it was given).  Both new rows go red: `rules`, "a
supplied implication is a rule for the invocation too ... FAILED", and
`clasimp`, "a supplied implication shortens the search it is given to
... FAILED".  The neighbouring row "plain theorems are inserted before
the clasimp script" stays green, which is what says the marker removes
the routing and not the insertion.  Marker reverted and grepped: 0
remaining, both suites green again.

**Regression tests.**  Two structural, in `rules/selftest.sml`: a
supplied implication is a rule of the claset the body is handed, and is
not among the assumptions the body's goal carries; a supplied fact that
is not an implication declares nothing and is assumed as before.  One
behavioural, in `clasimp/selftest.sml`, "a supplied implication
shortens the search it is given to": a five-premise rule over
predicates defined in the test, reached once as an assumption and once
as a citation, with the shared work meter -- not the clock -- as the
measurement (12 expansions against 4 on the probe of this shape).  The
same file states the other half: an implication reaches the script as a
rule and the goal does not carry it as well.  None of the rules or
goals is a benchmark entry.

Their heads have to be constants.  A rule concluding an applied
variable is indexed under no constant and reaches nothing, which is a
property of the rule net rather than of the routing, and cost three
probe rounds to find.

**Goals it moved.**  None, and the number is unchanged: visible corpus
1009.  All six families exit 0, which is the condition the routing was
made subject to: no goal that relied on a citation standing in its
assumptions lost it.

**Goals it did not.**  `list_L6138`, still.  With D-52, D-53 and D-54
all in place and the spelling as the corpus ships it, the goal does not
return inside 300s; with the spelling repaired by hand and *only its
two citations supplied* it closes at 1.136s.  That last measurement was
read at the time as "the recipe as written", and it is not: D-55 takes
both spellings through the recipe itself and neither closes the goal.

## D-55 -- the `inj_on` spelling is not what holds `list_L6138`

**Diagnosis.**  D-52's record named a fourth cause for
`list_L6138_map_sorted_distinct_set_unique`: Isabelle's one `inj_on` is
spelled `source_inj_on` at the goal's hypothesis and `INJ f S UNIV` at
`source_map_inj_on`'s premise, the two never meet, and closing the
split "is a corpus commit of its own".  Both halves of that split have
now been closed, one at a time, and measured through the corpus recipe.
Neither moves the goal.

    goal source_inj_on, fact INJ _ _ UNIV (as shipped)
      hand probe, two citations only        no return in 600s
      corpus recipe                         timeout, expansions=256
    goal INJ _ _ UNIV, fact INJ _ _ UNIV (goal restated)
      hand probe, two citations only        no return in 600s
      corpus recipe                         timeout, expansions=256
    goal source_inj_on, fact source_inj_on (fact restated)
      hand probe, two citations only        SOLVED 1.154s
      corpus recipe                         timeout, expansions=317

The first and third rows are the pair D-52 read as the spelling split,
and on the hand probe they do separate -- 1.154s against no return.
Through the recipe they do not: the recipe supplies the two citations
*and* some fifty ambient rewrites, and under those the restated fact
closes nothing.  The hand measurement was recorded as "the recipe as
written"; it was the two citations alone, and that line is corrected
where it stands.

**What each repair cost.**  Restating the goal costs an owner-signed A6
hash (List/map `507D17D7` -> `BE594EAB`) and buys nothing; reverted.
Restating the fact is a net loss of two goals -- `source_map_inj_on` is
cited by `list_L1193_inj_on_map_eq_map` and `list_L1213_inj_on_mapI`,
whose own hypotheses are written `INJ _ _ UNIV`, and both are solved
today:

    list_L1193   solved 0.006s   ->  failed 0.129s, 252 branches
    list_L1213   solved 0.048s   ->  timeout, 8260 branches
    list_L6138   timeout         ->  timeout, expansions 256 -> 317

The family reports solved/shortfall drift on that world.  Reverted.

Both goals that lose their citation state injectivity the transparent
way, which is what D-D13 settled: `INJ_DEF_AUTO[simp]` stays, so an
`INJ` hypothesis is dissolved into its pointwise reading, and a fact
stated on the opaque `source_inj_on` then matches nothing in them.  The
split cannot be closed at either spelling without moving the goals that
depend on the other -- and moving goal statements is A6 work, not this
phase's.

**Engine change.**  None.  The hypothesis this section tested was a
corpus change, and it is refuted in both directions.

**Where the goal actually stands.**  Four causes were found for
`list_L6138` and three are fixed (D-52 type freeze, D-53 the order
premise, D-54 the fact routing).  What is left is not the spelling: at
the shipped spelling, with all three fixes in, the recipe runs a live
search -- `expansions=256`, no residual -- and spends the budget.  Its
shortfall record now says that instead of "the assigned tactic did not
return within the budget", which was true but said nothing.

**Goals it moved.**  None; the corpus is back at the number it stood at
after D-54, visible corpus 1009.
