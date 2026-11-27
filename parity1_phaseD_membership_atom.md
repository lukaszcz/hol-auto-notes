# Phase D root cause 2: membership and application are different atoms

## Symptom

Ten Sets goals fail, all with the same shape: one side of the goal
says `x IN P` and the other says `P x`.  The residual goals name it
directly, e.g. `set_L108_Collect_eqI` under AUTO leaves

    x IN v_P0, !b_x. v_P0 b_x <=> v_Q0 b_x |- x IN v_Q0

and `set_L1646_ball_simps_8` leaves

    v_Q0 b_x, !b_x. b_x IN v_Q0 ==> v_P0 b_x |- v_P0 b_x

The six goals earlier recorded as needing a set-comprehension rule are
of this kind too: the translation renders Isabelle's `{x. P x}` as the
bare predicate `v_P0`, so no comprehension survives to need a rule.

## Root cause

`IN` is a boolTheory constant, `IN = \x f. f x`, so `x IN P` and `P x`
are the same proposition.  The engines read them as different atoms:
`clasetNorm.normalize_conv` normalises beta and eta only, and blast's
translation carries `IN` into the pterm as an ordinary constant.
Isabelle has no such gap because a set there is a distinct type and
`Collect` is a syntactic marker its `mem_Collect_eq [iff]` keys on.

## Payoff, measured before implementing

Probe: rewrite each goal's opaque applications into memberships, then
run the goal's own recipe unchanged (`/tmp/claude-1003/phaseD2/probe_in.sml`).
Nine of the ten close, in under 0.3s each; the tenth
(`set_L1321_Int_Collect`) needs eta before the crossing, which the
engine's normaliser already does and the probe's conv did not.

## Finding: a boundary rewrite cannot close this gap

Three configurations were implemented and measured.  All three fail,
and they fail for one reason: blast moves atoms between the two forms
*during* search, so a normal form imposed where terms enter the engine
does not survive one step.

1. **Membership form, membership before eta.**  `P x` becomes
   `x IN P` everywhere, including under a binder, so `!x. P x` stays
   `!x. x IN P` and instantiation beta-reduces to a membership.  Blast
   is consistent; the cost is that eta-equal terms stop being
   identified -- `\x. f x` no longer contracts to `f` -- which the
   classical pin `assumption closing uses shared beta-eta equality`
   catches.

2. **Membership form, eta before membership.**  Eta is preserved, but
   `!x. P x` contracts to `! P`, and blast instantiates that by
   *applying* `P` to a witness.  One branch then carries `P w` and its
   partner `w IN P`, and they never close: the classical (Pelletier)
   family falls from 25 solved to 5, every loss a search that closed no
   branch at all.

3. **Applied form, restricted to opaque sets.**  `x IN P` becomes
   `P x` when the set is a variable or an abstraction, and a set former
   keeps its membership so the claset's rules keep their net keys.
   Pure logic is untouched by construction and the classical, clasimp
   and aesop selftests stay green -- but a rule's *schematic* set is a
   variable too, so `SET_SUBSET_I`'s premise `!x. x IN A ==> x IN B`
   becomes `!x. A x ==> B x`, and instantiating `A` with a former
   yields `(BIGUNION (IMAGE f C)) x`, an atom no rule can see.  The
   blast Table-1 problem `Union-image` dies after two inferences, and
   FASTFORCE's set battery fails.

The common lesson: the crossing has to be maintained by whatever
machinery instantiates and reduces terms.  The classical engine already
does this -- it re-normalises every rule instance through
`normalize_conv`, which is why configurations 1 and 3 left it green --
and blast does not: its pterm normaliser (`norm`, `wkNorm`) knows beta
and eta and nothing about `IN`.

## Options

  A. Teach blast's pterm machinery the membership normal form: beta
     through `IN`, and wrap an atom whose head is a variable or Skolem
     when it enters a branch.  This is Isabelle's model -- there every
     set atom is first-order because a set is a distinct type -- and
     the classical side already agrees with it.  It touches the search
     port's inner loops.
  B. The applied normal form maintained the same way.  Worse: it also
     needs the claset nets re-keyed, because a former in the set
     position is exactly what the rules index on.
  C. Cross at unification and closing time only, leaving terms as
     written.  No normal-form leak and no net changes, but two
     matchers to extend and a reconstruction that must insert the
     crossing where the search used it.
  D. Leave the gap and record the ten goals as an engine limitation
     with this analysis.


## Implemented: option A, with the crossing split by purpose

The owner chose option A.  Implementing it showed that "the classical
side already agrees with it" was true of *comparison* but not of the
engine's state: putting the crossing into `clasetNorm.normalize_conv`,
which is what shapes rule instances and therefore residual goals,
rewrites every residue a user sees (`SAFE_TAC` on `P a` would leave
`a IN P`).  Three classical pins caught it.  So `clasetNorm` now has
two conversions:

  * `reduce_conv` -- beta and eta, and nothing else.  This shapes the
    engine's terms: `normalize_thm`, `normalize_rule_thm` and
    `normalize_assumption_thm` all use it, so a residual goal comes
    back written the way it was posed.
  * `normalize_conv` -- `reduce_conv` plus the crossing, for comparing
    only: the matcher, the candidate query and `align_conclusion`.

`membership_conv_with` exposes the crossing alone and takes the
caller's test for which variables are *holes* rather than sets.  A hole
is `?P` in `?P x`: writing that as `x IN ?P` destroys higher-order
pattern unification, and each engine names its own -- the classical
engine's metavariables, blast's rule variables.

### Classical engine (crossing where forms are compared)

  * `clasetUnify.unify` unfolds a membership that faces an application,
    one side only, so what a metavariable binds to is still a subterm
    the other side contains.
  * `clasetStep.candidates` queries the rule index in three spellings
    (as posed, all-membership, all-applied).  The index is keyed on the
    rules as stated, and a rule that mixes the two spellings in one
    conclusion is still reached only as written.
  * `clasetNorm.align_conclusion` carries a proof of a target's normal
    form back to the target; every closing and validation point uses
    it, and so does `clasetReplay`, whose `rule_tac_with` also matches
    the crossed target when the goal as posed does not match.

### blast (membership form in the pterms)

`blastRule` crosses everything on its way into a pterm -- the goal in
`initialBranchMeasured`, the rule in `canonical_dataMeasured`, with the
rule's outer variables as holes.  A tableau cannot re-derive the
crossing the way the classical engine does, because it compares pterms
it has already built.

Two blast selftest pins moved, both towards a shorter search, and both
were traced before being re-signed:

  * `completed measured searches have exact phase counters`: the
    unsafe run enumerates 3 candidate rules, not 4.  A var-headed
    application was a wildcard in the index and matched every intro
    rule; `x IN phase_exact_ep` carries a head the index discriminates
    on, and the dropped enumeration is one whose conclusion could never
    unify.
  * `quantified stored major reaches production reconstruction`: the
    script is 4 steps, not 5.  The goal after the delta step is now the
    first-order literal `sk IN S`, closed by `CloseAssume` against the
    derived assumption; the applied spelling left a Skolem-headed
    application that the search deferred and closed by contradiction.

### Measured

All ten goals close, each under 0.16s:

    set_L108_Collect_eqI       0.142   set_L1321_Int_Collect      0.071
    set_L1192_Collect_empty_eq 0.062   set_L1646_ball_simps_8     0.157
    set_L1195_empty_Collect_eq 0.062   set_L1659_bex_simps_6      0.156
    set_L1213_Collect_mono_iff 0.068   set_L1722_Collect_mono     0.067
    set_L1245_insert_Collect   0.157   set_L1725_Int_Collect_mono 0.091

The classical change alone closed four of them (108, 1245, 1646, 1659);
the remaining six all failed inside `BLAST_TAC`, which is what the
blast side then closed.

### Not implemented: beta through IN in blast's pterm normaliser

Option A also named "beta through `IN`" -- reducing `x IN (\y. b)` to
`b[x]` inside `blastTerm.norm`/`wkNorm`.  That branch would be dead.
A set position in a pterm is never a bare abstraction: HOL4's set
formers (`GSPEC`, `INSERT`, `UNION`, ...) are constants, and the one
place an abstraction could appear there is a term written `x IN \y. b`,
which `clasetNorm.membership_conv` beta-reduces on the way in, for the
goal and for every rule alike.  Adding an unreachable case to the
search's inner loop buys nothing, so it is left out; if a set position
ever can hold an abstraction, this is the place to put it.

### Regression, and what it exposed

The change closed thirteen goals and cost one:
`map_L874_map_le_implies_dom_le` under `fastforce`, which stopped
answering at all.  The cause is not in the crossing.  FAST search's
depth-first driver had no loop check on expansion, and the crossing
routed this goal into a two-state cycle -- classical `~` introduction
and the unsafe simp wrapper undoing each other -- that the engine could
not leave whichever route reached it.  Written up as root cause 3 in
`parity1_phaseD_fast_loop.md`; the goal closes again in 0.131s once
`DEPTH_SOLVE` drops a state repeating one of its own ancestors.
