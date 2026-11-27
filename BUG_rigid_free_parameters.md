# Free rule parameters were rigid, so the rule never fired

Found 2026-08-27 while closing PLAN_parity_1 step 5.

## Symptom

`list_L7256_lenlex_conv` left five residual subgoals, one of which was

    LENGTH xs < LENGTH ys |- SHORTLEX relation' xs ys

which is *literally* `listTheory.LENGTH_LT_SHORTLEX`, a rule the seed
file had just declared `[intro]`.  Switching the companion rule between
`forward` and `dest` produced a byte-identical residual, so the rules
were not merely losing a search race: they were never applying.

## Mechanism

HOL4 states a rule's parameters free where Isabelle stores them
schematic:

    LENGTH_LT_SHORTLEX : !l1 l2. LENGTH l1 < LENGTH l2 ==> SHORTLEX R l1 l2

`R` is free, not bound by the outer `!`.  `clasetRules.form_of` builds a
rule's pattern variables from `strip_forall (concl th)` alone, so `R`
was not a pattern variable and the matcher could not instantiate it.
The rule matched only a goal that spelled the parameter `R`.

Nothing generalised before that point: `canonical_rule_with` only
curries conjunctive premises, and neither `ext_info` (the claset) nor
`canonical_form_of_measured` (blast) bound free parameters.

## Evidence

Probe against the built state, before the fix:

    PROBE no-rule:       FAILED
    PROBE free-R-intro:  FAILED
    PROBE gen-all-intro: PROVED

on `!rel xs ys. LENGTH xs < LENGTH ys ==> SHORTLEX rel xs ys`.  The
ambient claset alone cannot close it; the rule as stated cannot either;
the same rule with `R` bound closes it.

The `free-R-intro` attempt also logged "Ignoring duplicate unsafe
introduction rule", confirming the seed's copy was already ambient and
equally inert.

## Blast radius

A census of the ambient claset found 6 of 302 rules with a rigid
parameter:

    listAutoSeed$LENGTH_LT_SHORTLEX_AUTO      : R
    listAutoSeed$SHORTLEX_TRANSITIVE_AUTO     : R
    listAutoSeed$SHORTLEX_LENGTH_LE_AUTO      : R
    sorting$SORTED_TL                         : xs, x, R
    sorting$PERM_EVERY                        : P
    sorting$SORTED_ALL_DISTINCT               : R

`SHORTLEX_TRANSITIVE_AUTO` was committed in 27d76a8f6 as a transplant of
Isabelle's `[intro]` at List.thy:7279.  It has been inert since it
landed: the commit added a declaration that could never fire.

## Fix

`clasetRules.generalise_parameters`, applied at the head of
`canonical_rule_with` -- the single point both the claset (`ext_info`)
and blast (`canonical_form_of_measured`) canonicalise through.  A free
variable no hypothesis pins is universally quantifiable, so `GENL` is
always available.

## Consequences the test suite made explicit

Binding parameters makes two rules that differ only in a parameter's
*name* the same rule, which `canonical_key` then deduplicates.  Several
`src/auto/rules/selftest.sml` fixtures relied on name-only variation for
distinctness -- including ones using a dedicated variable name for
isolation -- and now have to differ as propositions.  That is the fix
working, not collateral damage; the fixtures were restated, not relaxed.

## Pins

`src/auto/rules/selftest.sml`:

  - "canonical_rule binds a rule's free parameters"
  - "a free parameter matches a goal that names it otherwise"

Both verified ablation-sensitive: with `GENL rigid th` replaced by `th`,
each fails (abl1.log, abl2.log).

## Fixture fallout beyond src/auto/rules

`src/auto/classical/selftest.sml`: one test.  A rule parameter occurring
only in a premise becomes an engine metavariable on application, so the
two-binder assertion had to name the metavariable rather than a fixed
argument, and `valid_open_replay` had to ground both sides before
comparing -- it grounded only the replay, a latent mismatch that no node
had previously exposed.

`src/auto/aesop/selftest.sml`: three tests failed and one top-level
binding raised.  The forward-rule fixture was `p ==> q ==> p /\ q` over
free `p`, `q`; generalised it is `!p q. p ==> q ==> p /\ q`, which
matches *any* pair of assumptions, so the first match was no longer the
intended one, and `safe_saturate` never saturated -- each forward step
produced a hypothesis the rule matched again, to the depth limit.  That
is the rule the fixture actually states; a wholly schematic forward rule
does apply everywhere.  The four `assembly_*` rules collided for the
same reason as in `rules` (`extend_decl` warned).  Both were restated
with closed propositions built from `ARB`, since what the fixtures need
is *particular* propositions and a particular proposition is a closed
one.
