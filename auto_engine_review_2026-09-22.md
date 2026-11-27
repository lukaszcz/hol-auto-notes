# Tactic implementation review

Reviewed at `6099df52d`, 2026-09-22. This review concerns the implementation
of `src/auto` tactics, excluding benchmark measurement and recipe code.
No production sources were changed.

Assessment: the underlying architecture is substantially principled and
reusable. Some recent fact-handling, normalization and resource policies
are incomplete approximations whose interaction is insufficiently tested.
I would not characterize the whole implementation as fixture overfitting,
but I would not regard its generality as satisfactory yet.

## Confirmed engine defects

### 1. Fact instantiation violates bound-variable renaming invariance

Location: `src/auto/rules/clasetLib.sml:1367` (`goal_type_instances`).

The code calls `SPEC_ALL` and then determines fixed type variables by
comparing variables of the specialized fact with free variables of the
goal. Specialization has erased the distinction between a formerly bound
variable and a genuinely shared free variable. A coincidentally equal name
and type therefore fixes a type that should still be schematic.

Reproduction through `clasetLib.INSERT_FACTS_TAC`:

- The fact `!x:'a. FST (x,x) = FST (x,x)` yields one assumption.
- Its alpha-equivalent version with bound variable `z` yields two.
- The same target in both cases is
  `(FST ((u,u):'b#'b) = u) /\ ((x:'a) = x)`.

The additional assumption in the second case is the useful type instance
at `'b`. The facts have the same logical statement up to bound-variable
renaming, so this difference has no principled justification.

Improve: retain actual free-variable provenance before specialization and
freshen quantified variables apart from the goal. Longer term, keep
polymorphic facts schematic until application rather than eagerly guessing
all instances from currently visible subterms. Add alpha-renaming and
type-renaming tests alongside tests for genuinely shared free variables.

### 2. An optimization for unsafe search removes facts from safe consumers

Location: `src/auto/rules/clasetLib.sml:1493`
(`declare_invocation_facts`), called at `:1550`.

Every supplied implication accepted as an unsafe destruction rule is
removed from the assumptions. That common policy is also applied to
`CLARSIMP_TAC`, whose implementation simplifies and clarifies without an
unsafe search phase (`clasimpLib.sml:1956`). The newly declared rule is
therefore unavailable to the phase that could use the original fact.

Synthetic public-API reproduction, with freshly defined opaque predicates
and a proved theorem `fact = |- !x. P x ==> Q x`:

- On `P a |- Q a`, `ASSUME_TAC fact THEN CLARSIMP_TAC []` closes.
- `CLARSIMP_TAC [fact]` does not close.
- `AUTO_TAC [fact]` closes, confirming that the unsafe rule route can use
  the fact and that the regression is in routing to the consumer.

The predicates' definitions are not supplied to any of these tactics.

This is precisely the kind of overgeneralization that can arise when an
optimization that helps one long search is applied to every tactic.
It does not show goal recognition or an invalid proof.

Improve: make fact availability a consumer-aware contract. Simplification
and safe reasoning must retain access to supplied facts, while unsafe
search can use compiled rule views. Avoid blindly inserting and declaring
every fact into the same search, which duplicates search paths. Test the
same fact through CLARSIMP, SAFE/CLARIFY and unsafe search entry points.

### 3. Forward chaining silently truncates before discarding duplicates

Location: `src/auto/classical/clasetStep.sml:821` and `:984`.

`forward_rule_results` takes the first 200 candidate applications, then
filters consequences already present among assumptions. Therefore 200
redundant candidates can hide the only useful one. Increasing the public
Aesop work budget does not lift this internal cap.

Reproduced using only `aesopLib.CS_AESOP_TAC`, an empty simpset and one safe
forward rule `P x ==> Q x`. The assumptions contain `P a0` through
`P a200`, plus `Q a0` through `Q a199`; the goal is `Q a200`.
With a 1000-application budget the proof is missed. Reversing only the
order of the P assumptions makes it succeed.

Improve: filter redundant results before charging a useful-application
budget, and account for raw enumeration work separately. Preserve a
continuation or report resource exhaustion when enumeration is cut short;
do not silently treat a truncated sequence as all the rule can do.
Add clutter and permutation tests with the same small useful derivation.

## Architectural weaknesses, distinct from the reproduced bugs

The simplification integration in `clasimpLib.sml` implements several
partial repairs for different traversal orders: `context_first` (`:728`),
`refining` (`:706`), permutation instances, bottom-up reducers and
extensionality choices derived from membership rules (`:758`, `:1778`).
These inspect general shapes, not goal identifiers, but the policy is
fragmented. Its own comments acknowledge that the early context pass is
not a general bottom-up traversal. New combinations of rewrites can fall
between these repairs even if each motivating example works.

Improve: specify the normal-form and traversal contract, centralize
representation changes and rule orientation, and test combinations:
conditional/recursive rules, overlapping ambient and local rules,
function/set equalities, and changed context assumptions. General theorem
schemas are appropriate; proliferating special preprocessing stages needs
a stronger invariant than one observed success per stage.

`FORCE_TAC`'s initial best-first turn is fixed at 500 expansions
(`clasimpLib.sml:1880`), explicitly justified by timings of particular
examples. It then tries fixed-depth alternatives before returning to
best-first. A search portfolio is reasonable, and a tuned default alone
is not evidence of overfitting. But expansion count does not bound the
work inside an expansion, and this is not a resumable fair scheduler.
Making work budgets explicit/configurable and preserving search frontiers
would give the policy a more general basis.

Seed declarations are mostly general mathematical schemas. For example,
the bounded-quantifier rules over MAP/CONS and the order-component rules
quantify arbitrary predicates, relations and elements. Their origin in an
example is not a defect. The risk is their interaction and normalization
policy: `INJ_DEF_AUTO[simp]` globally unfolds an abstraction that supplied
rules may need to match. The safe-seed audit checks preservation
obligations; it does not establish termination, good search order or
usefulness of every simp declaration.

## Principled parts worth preserving

- `clasetMeta` explicitly tracks metavariable ownership, type substitutions,
  eigenvariable scopes and permitted dependencies, with occurs checks.
- `clasetUnify` distinguishes safe matching from unsafe unification and
  handles a restricted higher-order pattern fragment.
- `clasetReplay` records actual inference actions and reconstructs kernel
  proofs instead of trusting search results or repeating heuristic search.
- `clasetSearch` makes pruning decisions from dependency closure of bindings
  still visible in remaining goals, rather than arbitrary problem shapes.
- Aesop separates normalization, safe and unsafe phases with an explicit
  search tree and proof replay.
- Linarith separates carrier-specific theorem kits, decomposition, arithmetic
  elimination certificates and theorem reconstruction. This is a genuine
  extension interface, not a list of recognized arithmetic goals.
- Seeds are declared through shared rule infrastructure, and safe rules
  receive preservation checks.

These support a general implementation. The three reproduced defects show
that the more recent policies do not consistently preserve that design's
invariants. They affect tactic strength and predictable composition; this
review found no kernel soundness defect.

## Validation and limits

The separate engine-only `selftest.sml` and Holmakefile are in
`auto_engine_review_2026-09-22/`, together with the output. Seven checks
confirm the reproductions and their positive controls. Tests use the normal
selftest/testutils mechanism and `Tactical.VALID`, with no benchmark code.
An OK on a defect reproduction means the defect was observed.

The existing rules, clasimp and aesop selftests were built and run as well.
They pass, showing that the current tests do not cover these invariants.
No fixes or changes to existing tests were made. This is a targeted review
of architecture and recent generalization-sensitive paths, not an exhaustive
proof of every engine's completeness or performance.
