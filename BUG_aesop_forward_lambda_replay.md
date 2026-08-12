# Bug: aesop replay fails when a forward rule's premise variable is
# instantiated with a lambda

Found while writing `src/auto/examples` (2026-08-06).

## Status

Two root causes found and fixed (2026-08-07), both of which produced
"winning forest has no proof of goal N":

  - **root cause 1, metavariable identity** — the reported bug;
  - **root cause 2, cluster state read as a disjunction** — surfaced
    while validating the first fix.

Three more were identified and are NOT fixed: root causes 3 and 4 are
`Wrapper`-record replay mismatches, root cause 5 is a rule-assembly gap.
The items from "A safe elimination rule loses an aesop proof" onwards
are untouched.

`bin/build -t --seq=tools/sequences/upto-auto` is green after both
fixes, with all six `src/auto` selftest logs clean.

## Reproduction

With `clasetExamplesTheory`'s declarations in force
(`subp_I[sintro]`, `subp_D[dest]`, `subp_inhab[forward]` where
`subp s t <=> !x. s x ==> t x` and `inhab s <=> ?x. s x`):

    val g = ([“inhab (\x. x = (a:'a))”],
             “subp (\x. x = (a:'a)) s ==> inhab s”);
    aesopLib.AESOP_TAC [] g;

fails with

    aesopSearch.REPLAY_TAC: kernel replay of a proved search tree
    failed; this is an aesop engine bug:
    Exception raised at aesopSearch.extract: winning forest has no
    proof of goal 3

## Root cause 1 (FIXED): a metavariable had two spellings

`aesopTree`'s dependency sets were keyed on `Term.compare`.  One
metavariable reaches those sets under two different term spellings:

  * `clasetMeta.bindings` — the source of `assigned_between` — reports the
    redex exactly as `new_meta` created it, so a metavariable created at a
    type that was still a *type* metavariable keeps that type forever;
  * `dependencies_of` goes through `clasetMeta.metas_of`, which normalizes
    the goal first, so the same metavariable carries the *refined* type
    once that type metavariable has been bound.

Under `Term.compare` those are different terms.  In the reproduction the
`[dest]` rule `!s t x. subp s t ==> s x ==> t x` matches
`subp (\x. x = a) s`, and matching the lambda binds the rule's type
metavariable — respelling the premise metavariable `x` that couples the
rule's two child goals:

    assigned   = %%genvar%%591 : 'claset_tymeta_31
    goal deps  = %%genvar%%591 : 'a

so `relevant_assigned` came out empty, `copying_sources` found no coupled
sibling, `install_rapp` created no copy obligation, and the cluster went
`Proved` with the sibling still open.  `extract` then had no proof of it.
An opaque atom in place of the lambda leaves the type metavariable
unbound, which is why it replayed fine — the trigger is the type binding,
not the lambda as such.

Fix: `clasetMeta.meta_compare` orders metavariables by NAME (a
metavariable's identity is its name; its type is only refined over time),
and `aesopTree`'s dependency sets plus `aesopNorm.member_term` use it.
Regression tests: `src/auto/classical/selftest.sml` (identity across a
type binding) and `src/auto/aesop/selftest.sml`.

What this fixed, of the failures listed below:

  - the reproduction above — now proved;
  - `subp r s /\ subp s t ==> subp r t` — now proved;
  - Pelletier 24, the three-premise Forward marker, and
    `AESOP_TAC [Simp trans_def]` no longer crash in replay; the search
    now honestly reports NO_TAC on them (they were never real proofs —
    the tree had claimed a cluster proved with a sibling open).

## Root cause 2 (FIXED): cluster state was a disjunction where the copy
## design needs a conjunction

`aesopTree.derive_cluster` makes a cluster `Proved` as soon as *one* of
its goals is proved.  That is only sound because of the copy mechanism:
proving one member is supposed to assign the shared metavariables, and
`install_rapp` then copies every coupled sibling into the assigning
branch, where it must be proved too.

The invariant fails whenever a member is proved *without* assigning the
shared metavariables — then no copy exists and nothing carries the
sibling's obligation.  Pelletier 30 is a clean instance (`AESOP_TAC []`,
no declarations needed):

    (!x. P x \/ Q x ==> ~R x) /\ (!x. (Q x ==> ~ss x) ==> P x /\ R x)
    ==> !x. ss x

    r3 = IMP_CELIM on goal 2 emits goals 4 and 5, both mentioning
         %%genvar%%589, so `components` puts them in one cluster c3
    goal 5 is NormProved — normalisation finds the contradiction
         P m /\ R m  with  !x. P x \/ Q x ==> ~R x, assigning nothing
    c3 = Proved (goal 5), goal 4 still Unknown, no copy of it anywhere
    => "winning forest has no proof of goal 4"

Pelletier 31 fails the same way (goal 25).  A `NormProved` goal has no
rapp at all, so it can never copy anything.

Pelletier 24 is the same defect hiding behind the rapp cap: at the
default `max_rapps = 200` it reports `RappLimitReached`, but at 1000 the
search returns `SearchProved` (969 rapps) and replay dies with "winning
forest has no proof of goal 112".  Reconstructing the selection outside
the engine shows *three* winning rapps with an undischarged direct
child — `R14`/`G20`, `R50`/`G60`, `R97`/`G112` — each a two-goal cluster
sharing one metavariable, marked `Proved` on one member while the other
is `Unknown` and none of its copies elsewhere is `Proved`.  The proved
members' rapps assign only their own freshly created metavariables,
never the shared one, so `copying_sources` correctly computed
`copying = {}` and installed nothing: the fault is `derive_cluster`, not
the copying.

The current semantics is asserted by the selftest
"aesop proof lazily removes every kind of irrelevant queued node", which
closes one coupled goal with an unchanged store and expects the root to
become `Proved` — i.e. the test encodes the unsound rule.

Fix (owner's choice of three options, 2026-08-07): derive `Proved` for a
goal from its copies as well.

  - `aesopTree.derive_goal` gains "or some copy of this goal is Proved".
    `Stuck` deliberately ignores copies: a goal whose own alternatives
    are exhausted stays stuck until a copy is actually proved, and that
    copy's branch may still be under search.
  - `aesopTree.derive_cluster` becomes the plain conjunction "every
    member Proved", which is exactly what `extract` already requires.
    `Stuck` stays the conservative all-members reading.
  - The copy links are inverted into a new `copy_children` map inside the
    existing `parent_index`, because `derive_goal` reads them on every
    node of every `refresh` round and `refresh` runs on every install;
    scanning the goal table for `copy_of` there would be quadratic.
    `aesopTree.sig` is unchanged.
  - `aesopSearch.winning_forest` follows: `proved_cluster_goal` is gone,
    replaced by selecting *every* independently proved member of a
    cluster (state `Proved` and either `NormProved` or some proved child
    rapp).  Members proved only by copy are picked up where the walk
    meets the copy.  `select` now dedups instead of raising "winning
    forest selects goal N twice" — one obligation can hold both its own
    proof and a proved copy, and replay must take exactly one, or
    `clasetMeta.absorb` folds two stores for one goal.

The selftest "aesop proof lazily removes every kind of irrelevant queued
node" was reshaped to take its irrelevance from a settled ancestor (two
alternative rapps under the root, one closed) instead of from the
unsound cluster rule.  Regression checks: two unit checks on the tree
(a member that assigns nothing must not close the cluster; the copy
route must) and end-to-end checks on Pelletier 30 and 31.

Effect: Pelletier 31 goes from the crash to a clean `NO_TAC`; Pelletier
30 reaches kernel replay and stops there on root cause 4 instead.

### Residual risk, not introduced by this fix but now reachable

If a cluster member `O` is proved only by a copy `C`, and the sibling
whose subtree contains `C` also has a second proved rapp that
`proved_rapp` picks first, the walk never reaches `C` and
`selected_goal` raises "winning forest has no proof of goal O".  Making
`proved_rapp` prefer the rapp that keeps the forest coherent is a
further design decision.  The same fragility exists in the pre-fix code.

## Root cause 3 (OPEN): replay does not beta-eta normalize the goal

`clasetGoal.render` hands tactics the store-normalized goal, and
`clasetMeta.norm` beta-eta normalizes.  A `Wrapper` record therefore
stores a result proved about the *normalized* conclusion, while kernel
replay reaches the goal in whatever spelling the previous kernel steps
left.  `clasetReplay.fixed_action` grounds that result but never
transports it back across the normalization, so `Tactical.VALID` rejects
it:

    (?y. !x. P x y) ==> !x. ?y. P x y
    Replay failed at wrapper on [?y. !x. P x y] ?- ?y. P x y:
    Invalid tactic: theorem has wrong conclusion $? (P x)

`$? (P x)` is the eta-contraction of `?y. P x y`.  The other replay step
kinds already bridge this with
`clasetNorm.normalize_conv` + `clasetReplay.restore_target`; the
`Wrapper` kind is the one that does not.  Fixing it changes the replay
contract for every `Wrapper` producer (`clasetGoal`, `clasetStep`,
`aesopTree`), so it is an owner decision too.

This is the same phenomenon as the "Related observation" originally
recorded here: the classical engine cannot use `EXISTS_INTRO_THM` on an
eta-contracted existential, because unification does not eta-expand when
matching `\y. P y` against an unapplied operator.

## Root cause 4 (OPEN, not yet pinned down): Wrapper hypothesis mismatch

Pelletier 29 and 33 fail in a `Wrapper` record on the hypothesis side,
not the conclusion side, and the mismatch is not an eta-contraction:

    P29  Replay failed at wrapper on
         [~(ff x' /\ G y), ff x', G y, ff x] ?- H x':
         Invalid tactic: theorem has bad hypothesis ~G y
    P33  Replay failed at wrapper on
         [(P c \/ P c) /\ (~P b \/ P c), ~P x, P a] ?- P c:
         Invalid tactic: theorem has bad hypothesis P c

In both the recorded validation leans on a hypothesis the replayed goal
does not carry (`~G y` where the goal has `G y`; `P c`, which is the
goal's own conclusion).  Pelletier 30 now lands here too, once root
cause 2 is fixed:

    Replay failed at wrapper on
    [~(Q x ==> ~ss x), !x. P x \/ Q x ==> ~R x] ?- ss x:
    Invalid tactic: theorem has bad hypothesis Q x

and there the mechanism is pinned down.  Goal 4 is normalised while
`%%genvar%%588` is still unbound; the `assumption` rapp below it then
binds `588 := x` and copies the sibling.  At replay,
`clasetReplay.fixed_action` grounds the child *goals* and
`INST_TY_TERM`s the validation's *output*, so the recorded validation —
which discharges `Q %%genvar%%588` — is handed theorems whose hypotheses
have already been grounded to `Q x`.  The `DISCH` misses and `Q x`
survives as a hypothesis the goal does not carry.  So this is a wrapper
record taken *before* an assignment being replayed *after* grounding: a
`clasetReplay` issue, adjacent to root cause 3 but not the same one.

## Root cause 5 (OPEN): aesop never indexes the swapped-intro form

The Forward-marker chains and `AESOP_TAC [Simp trans_def]` above stopped
crashing in replay and now report `SearchExhausted` honestly — and the
exhaustion is honest: the copies the fixed code produces are exactly
right.  What blocks them is a rule-assembly gap.  For the three-link
chain the search stalls on

    [~(R a ?628 /\ R ?628 c) ; R b c ; R a b ; trans R] ?- R a c

and nothing in aesop's rule set can consume a negated compound
assumption.  `clasetRules.ext_info` builds the swapped-intro form for
every `Intro` declaration — `AND_INTRO_THM` carries
`|- !t1 t2 r. ~(t1 /\ t2) ==> (~r ==> t1) ==> (~r ==> t2) ==> r` as
`#2 (#rl info)` — and `clasetLib.insert_rl` puts it into the classical
elim net, which is why `FAST_TAC` decomposes `~(A /\ B)`.  But
`clasetLib.insert_aesop_decl` indexes an `Intro` declaration only in the
`target` net, keyed on its conclusion, and never puts the swapped form
into `hyp`; `aesopRule.canonical_source = #1 (#rl info)` then drops it a
second time.  Measured:

    aesop_hyp_rules     ~(p /\ q)  ->  (nothing)
    aesop_target_rules   p /\ q    ->  bool$AND_INTRO_THM

Confirming the diagnosis: declaring `clasetSeedTheory.NOT_ELIM_THM` as an
ordinary elim rule makes `AESOP_TAC` prove the three-link chain at the
default 200-rapp budget (0.05 s).  The four-link chain still fails.
`FAST_TAC`, `BEST_TAC` and `BLAST_TAC` all prove the expanded three-link
chain from the same claset, so this is aesop-specific and systematic:
raising `max_rapps` to 2000 does not help (it exhausts in 0.02 s).

## Remaining failures (unchanged, re-measured 2026-08-07)

`AESOP_TAC []` over the blast selftest's Pelletier corpus, after both
fixes: 1-17, 22, 32, 43 proved; 29, 30 and 33 still crash in replay
(root cause 4); 18-21, 23-28, 31, 35, 36, 39-42 report NO_TAC.

Progress across the two fixes, for the goals that used to crash:

    goal          before        after fix 1     after fix 2
    P24           winning-forest NO_TAC (cap)   NO_TAC (cap)
    P29           bad hypothesis bad hypothesis bad hypothesis
    P30           winning-forest winning-forest bad hypothesis
    P31           winning-forest winning-forest NO_TAC
    P33           bad hypothesis bad hypothesis bad hypothesis
    subp_trans    winning-forest proved         proved
    lambda repro  winning-forest proved         proved

Nothing that `AESOP_TAC []` proved before either fix stopped being
proved.

Search failures (strength limits rather than replay bugs):

  - `(p ==> q) /\ (~p ==> q) ==> q`
  - Pelletier 18, 27

## A safe elimination rule loses an aesop proof

With `clasetExamples`' declarations in force, `AESOP_TAC []` proves

    subp r s /\ inhab r ==> inhab s

(via the `subp_inhab[forward]` rule).  Adding the *safe* elimination

    inhab_E[selim]:  !s P. inhab s ==> (!x. s x ==> P) ==> P

makes it fail with NO_TAC.  Confirmed by isolation: with `inhab_E`
declared the goal fails, and `temp_delrule "clasetExamples.inhab_E"`
alone restores it (the `[intro=40]` and `[norm]` declarations made at
the same time are innocent — deleting them changes nothing).

A safe rule is by definition provability-preserving, so eager
application of one must never lose a proof.  Either the safe-saturation
phase commits to the eliminated form without keeping the original
assumption available to the forward rule, or the forward saturation
runs before/after the wrong phase.  Failing-first test belongs in
`src/auto/aesop/selftest.sml`.

## `Del` marker is not honoured by AESOP_TAC

In the same setup, `AESOP_TAC [Del "clasetExamples.inhab_E"]` still
fails, while `temp_delrule "clasetExamples.inhab_E"` followed by
`AESOP_TAC []` succeeds.  The invocation-scoped `Del` is documented to
hide a named rule for that call, and it does work for `FAST_TAC`
(`clasetExamplesScript.sml`'s `subp_D_marker_demo` relies on it), so
the aesop path appears to build its rule set from something other than
the `Del`-filtered claset.

## Classical-searcher strength gap

`(?y. !x. P x y) ==> !x. ?y. P x y` is not solved by any of
FAST/SLOW/BEST/ASTAR/DEEPEN_TAC (BLAST_TAC gets it instantly).
Pelletier 18 is solved only by DEEPEN_TAC; 19 only by
DEEPEN_TAC (of the classical searchers tried: FAST, BEST).
Isabelle's fast solves the swap goal, so this is below parity.

Pelletier 22 (`(!x. p <=> f x) ==> (p <=> !x. f x)`) and 23
(`(!x. p \/ q x) <=> (p \/ !x. q x)`) are solved by *no* classical
searcher — FAST_TAC and DEEPEN_TAC both report NO_TAC.  Both are
trivial for Isabelle's fast, and BLAST_TAC gets them (they are in the
blast selftest's Pelletier corpus, which passes 48/48).  The common
shape is a propositional variable that must be lifted through a
quantifier; the classical engine appears not to case-split on a
propositional atom that occurs on both sides of the equivalence.

## Examples

The examples were reshaped to avoid the buggy shapes
(`clasetExamplesScript.sml`: `inhab_fact_demo` uses `sing a` instead
of the lambda).  With root cause 1 fixed, the lambda form works and the
example could be restored.
