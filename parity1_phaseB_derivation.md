# Phase B: the derived recipe

## What now exists

    benchRecipe    B1  Isabelle method string -> parsed method
    benchNames     B2  Isabelle name -> HOL4 theorem (global table)
    benchTactics       Isabelle method head + goal carrier -> tactic_id
    benchAmbient   B3  the translation's definitional equations
    benchDerive        the four composed: corpus_goal -> method_recipe

`benchDerive.recipe` reads exactly two things from an entry: the
`source_method` string and the goal's type.  Nothing else about the
goal reaches it.

## Results

**Every translated goal's recipe derives.**  1061 of 1072 entries come
from `src/HOL/`; all 1061 parse, resolve and dispatch with no fallback
anywhere.  The remaining 11 are the HOL4 integer regression goals,
which have no Isabelle method to derive from.

**907 of 1061 authored recipes differ from the derived one** (measured
before the ambient set was wired in; string comparison of the rendered
recipe, so ordering counts).  The set-comparison figures replace this.

## B3: what "ambient" means here

`benchAmbient.definitions` is read out of `parityTranslationTheory`
with `DB.definitions`, filtered to those stating equations -- 100 of
the 101 entries, the exception being `source_literal_TY_DEF`, which is
an existential and would sit in every rewrite set matching nothing.

The line this draws:

  * **in** -- definitional equations of translated constants.  Isabelle
    puts `fun` and `definition` equations in the theory's default
    simpset, so the source proof never names them.
  * **out** -- every `parityTranslation` *lemma*.  A lemma is the thing
    an Isabelle method would have had to name, which is exactly what A2
    exists to catch.

It is one list for the whole corpus rather than one per theory.  Read
from the theory rather than authored, so it cannot be tuned: adding an
entry means adding a definition.

This is stricter than the measured B3 census suggested.  That census
found 208 of 333 Set goals sharing `SPECIFICATION, SUBSET_DEF,
EXTENSION, FUN_EQ_THM, DISJOINT_DEF`.  Of those, only `SPECIFICATION`
has an Isabelle counterpart that is genuinely ambient (`mem_Collect_eq`
is `[simp]` in `Set.thy`); `subset_eq` and `set_eq_iff` are
deliberately *not* simp in Isabelle.  Granting them here would credit
HOL4 with context the Isabelle proof did not have.  They are dropped,
and the goals that needed them become honest Phase C shortfalls.

## A limitation the derivation introduces

Isabelle's `[of ...]` and `[where ...]` instantiate a named fact:

    using split_option_all[of "\<lambda>x. ~ P x"] by blast

The authored recipe carried the *instantiated* statement as a
specialized fact.  The derivation resolves the name and supplies the
**general** theorem, leaving the instance for the tactic to find.

This under-credits HOL4: the instantiation is something the Isabelle
proof does name, so modelling it is not rigging.  It is left
unimplemented for now and recorded here; goals that fail only for want
of it belong in the Phase C ledger as a measurement limitation, not as
an engine limitation.

## The corpus rewrite

`benchLib.source_goal` is what a corpus file authors:

    {id, goal, source_method, provenance, representative}

No recipe field, no exclusion field.  `benchLib.prepare_goal` takes the
derived recipe as an argument and starts its exclusion fold from the
empty list, so exclusions are derived as well -- the fold was already
computing them from the live claset and simpset; it was merely being
seeded by hand (B4).

`benchDerive.prepare` is the only route from an authored entry to
something the harness will run.  `benchDerive.native` is the single
exception, and it refuses any entry with `src/HOL/` provenance: it
exists for the eleven HOL4 integer regression goals, which have no
Isabelle proof and so no parity claim for a named procedure to
inflate.

Removed in the process:

  * 7,987 lines of authored recipe and exclusion across the six
    literal corpora (759 entries)
  * 151 helper call sites, plus every bespoke family helper
  * `benchSets.common_arguments` and `benchSets.fixed_point_arguments`,
    which supplied seven and seven translation lemmas respectively to
    every goal in their families
  * `benchClassical`'s per-goal `excl` lists, now derived

`benchExplicit` survives only as a test fixture in `benchGuards`.

## Two process notes

`Holmake` in this directory exits 0 on static SML errors; so does
`load` in `bin/hol`, which will happily use a stale `.uo`.  Only
`./selftest.exe` compiles the sources it runs, and it does so by
`quse`ing them at run time -- which means editing any file in this
directory while a run is in flight corrupts that run with static
errors at lines the edit shifted.

## Phase B is green

    every translated goal runs the recipe its source method denotes  OK
    a translated goal cannot be given a named tactic                 OK
    no benchmark recipe supplies its measured theorem                OK
    only the HOL4 regression goals lack an Isabelle method           OK

The first of those is the whole of Phase B in one line: for all 1,061
translated entries, what the harness runs is what the Isabelle method
denotes, and a corpus file has no field in which to write anything
else.

## The first honest casualty

`list_L8167_list_all_iff` -- `EVERY P xs <=> !x. MEM x xs ==> P x`,
proved in Isabelle `by (simp add: list.pred_set)`.

Isabelle's `list.pred_set` and `list_all_iff` are two facts; HOL4
states both as `EVERY_MEM`, which *is* this goal.  Under the old
corpus the entry supplied `EVERY_MEM` and was recorded as solved.  A1
caught it the moment the recipe was derived.

The citation is dropped, the goal stays in the corpus, and it is now
unsolved -- a `TranslationGap` for the Phase C ledger.

Two selftest assertions went with it:

  * `invocation-local list predicate normalization closes its
    assignment` asserted precisely the circular closure.
  * `list predicate normalization handles existential and nested
    forms` reused that entry's recipe on synthetic goals.  The
    property is real engine coverage and should survive, but it needs
    an explicit fixture recipe rather than one read out of the corpus.

## The selftest rewrite

`selftest.sml` read `#recipe` off a corpus goal in **108** places.
Every one was an assertion about an authored recipe that no longer
exists.  They fell into three kinds, and were treated separately.

**Assertions that a corpus goal is closed by its own recipe** --
`translated X executes exactly`, `X matches corrected accounting`,
`X translations execute exactly`, and the like.  These duplicate the
ledger, which already checks the exact solved set in both directions,
and they encode the inflated per-goal expectations the audit found.
Deleted.  Level-1 coverage of specific goals is not lost in principle:
the representative slice is derived from the corpus's own
`representative` flags and still runs at level 1, and level 2 runs the
whole corpus against the ledger.

**Assertions that some argument is essential to a corpus goal** --
`X needs its source bridge`, `Y is essential to AUTO`, `Z needs
normalized W`.  Each ran an ablated copy of the authored recipe and
asserted the goal was *not* closed without a supplied
`parityTranslation$source_*` lemma.  These were the written-down
justification for the very arguments A2 rejects; with nobody supplying
the argument they assert nothing.  Eight of them destructured the
authored recipe's *shape* to build the ablated variant and aborted the
run with `raise Fail "unexpected ... recipe"` once the shape changed.
Deleted.

They are also against the directory's own testing rules, independently
of Phase B: `src/auto/CLAUDE.md` says a goal that is merely too hard is
never asserted to fail, and checked-to-fail is only for documented
method boundaries.

**Genuine engine coverage that borrowed a corpus recipe.**  Kept, with
the recipe written down as a fixture where the engine mechanism under
test is the tactic rather than the derivation:

  * the `lfp witness` family now names `Invoke (Blast, [])`, because
    `lfp_witness_tac` lives in `tactic_for _ Blast` and not in any
    argument;
  * the `predicate abstraction` family now names `Invoke (Auto, [])`
    for the same reason;
  * `absolute recurrence uses the deterministic pruned split tree`
    now names `Invoke (Linarith, [])` and runs on the corpus goal's
    term through `recipe_goal`.

Where the test's claim genuinely is "the recipe the source method
denotes also closes a generalisation of the goal" -- `retarget_goal`
and the `nths` and `four_square` schema tests -- the derived recipe is
still read, and that is now safe: there is no per-goal recipe field to
tune, so the recipe cannot be shaped around the generalisation.

Result: 4,224 lines to 2,067; the 108 `#recipe` reads to 9, of which
two are the Phase B derivation check itself and one is a hand-built
soundness fixture.

## Two decisions the owner took during the rewrite

**The ambient context reaches only the methods that consult a
simpset.**  It was attached to every derived recipe, which is wrong on
Isabelle's side -- `blast`, `safe`, `clarify`, `metis` and the
arithmetic and algebra decision procedures never see the theory
simpset -- and not inert on ours: `tactic_for _ Blast` runs a full
simplification pass whenever its argument list is non-empty, so 100
ambient rewrites silently switched on a preprocessing pass and
switched off the argument-free path.  Roughly 227 of the 1,061
translated entries use a non-simpset method.  `benchLib.consults_simpset`
now gates the attachment in `benchRecipe.to_recipe`; entries that lose
the context and stop closing become honest Phase C shortfalls.

**`SimpFragmentAdd` is gone from `method_arg`.**  It was the A1 blind
spot: `named_theorem` returns `NONE` for it because the theorem is
sealed inside a conversion closure, so `permitted_for` could never see
that a fragment supplied the measured goal -- which is exactly how
`list_L8167_list_all_iff` was closed.  Nothing constructed one after
the corpus rewrite, and `benchExplicit.fragment` and
`list_predicate_normalization_frag` are deleted with it.  A1 now sees a
theorem for every argument by construction, so the hole cannot reopen
without a signed change to the type.
