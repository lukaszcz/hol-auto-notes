# Plan: close every automation parity gap

Date: 2026-08-12. Baseline commit: `e3b0ed7fe239`.

This plan is self-contained. It does not rely on numbered decisions,
project phases, or documents outside the repository.

## 1. Required outcome

The parity suite compares a pinned set of Isabelle/HOL results with HOL4.
For each source result it records the Isabelle method invocation, a faithful
HOL4 statement, and the corresponding HOL4 method invocation.

The work is complete only when all of the following are true:

| Final measurement | Required value |
|---|---:|
| Executable benchmark goals | 1,072 |
| Goals solved by their assigned HOL4 method invocation | 1,072 |
| Executable goals excluded from the supported scope | 0 |
| Executable goals recorded as tactic limitations | 0 |
| Source results without faithful HOL4 translations | 0 |
| Source results missing from the accounting | 0 |

The existing 30-second limit remains a limit for each tactic attempt. A
result does not count as closed merely because it succeeds with a larger
limit.

Every existing direct-analogue exclusion remains effective. A benchmark
must not pass because the theorem being measured was placed in its own
simplifier or classical-reasoner context.

## 2. Verified baseline

The committed report currently accounts for 1,072 results:

- 874 executable HOL4 goals;
- 198 results without executable HOL4 translations; and
- no unaccounted source results.

Of the 874 executable goals, the assigned tactics solve 490. There are 383
assigned-tactic failures and one accepted scope exclusion.

### 2.1 Failures by source area

| Source area | Tactic failures | Translation gaps | Scope exclusions |
|---|---:|---:|---:|
| Sets and relations | 123 | 4 | 0 |
| Lists | 137 | 178 | 0 |
| Maps | 36 | 0 | 0 |
| Options | 12 | 0 | 0 |
| Product types | 73 | 2 | 0 |
| Strings | 1 | 11 | 0 |
| Presburger examples | 1 | 0 | 0 |
| Algebra | 0 | 3 | 1 |
| **Total** | **383** | **198** | **1** |

The exact identifiers are the entries in:

- `src/auto/benchmarks/benchSetShortfalls.sml`;
- `src/auto/benchmarks/benchLibraryShortfalls.sml`;
- `src/auto/benchmarks/benchPresburger.sml`; and
- `src/auto/benchmarks/benchAlgebra.sml`.

Those four lists are the exhaustive implementation manifest. The final
selftest must assert that all four lists are empty.

### 2.2 Failures by assigned tactic

| Assigned tactic | Failures |
|---|---:|
| Simplifier | 124 |
| `BLAST_TAC` | 113 |
| `AUTO_TAC` | 111 |
| `FORCE_TAC` | 20 |
| `FASTFORCE_TAC` | 13 |
| `CLARSIMP_TAC` | 1 |
| `LINARITH_TAC` | 1 |
| **Total** | **383** |

The records show 336 attempts returning unsolved goals and 47 attempts
reaching the time limit. Raising the limit cannot close the 336 ordinary
failures and is not an accepted fix for the other 47.

### 2.3 A confirmed benchmark-fidelity defect

The corpus preserves complete Isabelle method text such as:

```text
simp add: hd_append split: list.split
blast dest: map_inj_on
auto intro!: inj_onI
```

The HOL4 dispatcher uses only the base tactic and a fixed four-definition
translation fragment. It does not translate the per-result rewrite,
deletion, split, introduction, elimination, destruction, congruence, fact,
or method-composition arguments.

A mechanical audit of the 383 failures found 174 whose Isabelle invocation
has explicit method arguments. This includes 104 of the 124 simplifier
failures. The current result therefore mixes tactic weakness with missing
invocation context. Engine changes must not be selected from the current
failure list until that context is represented and rerun.

### 2.4 A confirmed algebra fix

The sole scope exclusion is the integer theorem:

```text
(exists d. a*y - a*x = n*d) ==>
(exists u v. a*u + n*v = 1) ==>
exists e. y - x = n*e
```

The benchmark currently assigns `intLib.INT_RING_TAC`, which only performs
ring normalization. HOL4 already has ideal-cofactor and existential
polynomial support in `intLib.INTEGER_TAC`. The exact benchmark goal was
run with `intLib.INTEGER_TAC` on this baseline and was proved successfully.

The implementation for this entry is therefore fixed: add an assigned
tactic identifier for the existing integer ideal procedure, map this goal
to it, and remove the scope-exclusion record. No new algebra algorithm is
needed for this goal.

## 3. Correctness constraints

These constraints apply to every task below.

1. Preserve the source theorem. Do not weaken a polymorphic or abstract
   result to one convenient concrete instance.
2. Preserve source-method arguments. Report a proof by a different, stronger
   HOL4 tactic as an additional observation; it does not
   establish assigned-method parity.
3. Keep direct-analogue exclusions in force in every step of a composed
   method invocation.
4. Add reusable rules, definitions, and algorithms. Do not recognize goal
   identifiers or insert the target theorem as a rewrite.
5. Keep benchmark-only representations in a benchmark translation theory.
   Do not change HOL4's default simplifier merely to improve the table.
6. Every representation change requires a two-way theorem connecting the
   source-model operation with its HOL4 representation.
7. Every tactic result is accepted only through kernel validation under
   `Tactical.VALID` and the normal benchmark timeout.
8. A failure record is removed in the same change that adds and tests its
   proof. Bulk deletion of recorded failures is forbidden.

## 4. Make the benchmark execute complete method invocations

This work precedes tactic tuning because it separates missing context from
actual engine limitations.

### 4.1 Replace the base-tactic field with a checked method recipe

Retain `source_method` for provenance and reporting. Replace the executable
meaning of the current `mapped : tactic_id` field with a structured recipe.
The recipe needs the following operations:

```sml
datatype method_arg =
    RewriteAdd of named_thm
  | RewriteDelete of string
  | SplitAdd of named_thm
  | IntroAdd of rule_strength * named_thm
  | ElimAdd of rule_strength * named_thm
  | DestAdd of rule_strength * named_thm
  | CongruenceAdd of named_thm
  | FactAdd of named_thm
  | DefinitionAdd of named_thm

datatype method_recipe =
    Invoke of tactic_id * method_arg list
  | Then of method_recipe * method_recipe
  | AllGoals of method_recipe * method_recipe
```

The final names must follow local conventions, and the representation must
distinguish each operation above. `Then` and `AllGoals` are required for
included source calls in which simplification leaves goals for a following
method.

`named_thm` contains a stable diagnostic name and the HOL4 theorem. The
name appears in failure output and generated documentation.

### 4.2 Compile recipes without persistent state mutation

Implement recipe compilation in `benchLib`:

- `RewriteAdd` creates a local `simpLib.rewrites` fragment.
- `RewriteDelete` creates a local named exclusion.
- `SplitAdd` creates a local split-rule fragment.
- introduction, elimination, and destruction arguments extend a temporary
  claset with the requested safe or unsafe strength;
- congruence arguments extend only the local simpset;
- facts are supplied to the invocation as facts, not installed globally;
- definitions are unfolded through a local rewrite fragment; and
- method composition uses HOL4 tacticals with the same subgoal semantics as
  the corresponding Isabelle composition.

The current direct-analogue controls must be applied after all local
extensions so that a recipe cannot reintroduce an excluded theorem under a
derived private name.

Add a selftest for each recipe constructor and for combinations of
constructors. Each test must also have a negative version showing that the
same goal fails when the required argument is omitted.

### 4.3 Translate every recorded method argument

Migrate all corpus entries, not only the 174 current failures. For every
named Isabelle fact in a method invocation:

1. locate a statement-equivalent HOL4 theorem;
2. otherwise prove a representation bridge in the benchmark translation
   theory;
3. record both source and HOL4 names in the recipe; and
4. add a selftest that removing that argument recreates the recorded
   residual goal when the argument is semantically essential.

Add a validator that rejects a corpus entry when `source_method` contains a
recognized argument or method composition but its recipe is a bare
`Invoke`. This prevents the same fidelity defect from returning.

### 4.4 Re-establish the baseline after recipe migration

Run all 874 existing executable goals with additional-tactic observations
disabled. Produce a generated resolution manifest containing, for every
former failure:

- identifier;
- source method;
- compiled HOL4 recipe;
- old outcome;
- new outcome; and
- elapsed time.

Remove only the failure records solved by faithful recipes. The remaining
records become the verified engine-work manifest for Section 7.

## 5. Translate the 198 unavailable source results

Create
`src/auto/benchmarks/parityTranslationScript.sml`. This theory is the
formal translation boundary for benchmark-only definitions and bridge
theorems. Every declaration must cite its pinned Isabelle source path and
line. Nothing in this theory is added to a default HOL4 simpset or claset.

After each group below is translated, move its entries from the translation
list to the executable corpus immediately. Its assigned method recipe must
then pass before the group is considered complete.

### 5.1 Recover the 19 source statements missing from the Isabelle image

There are 18 list results and one product-type result whose current note
says that the installed Isabelle image does not export the pinned fact.

Implement a small Isabelle extraction theory that imports the pinned source
theory, gives stable names to anonymous or grouped results, and prints their
fully elaborated propositions. Check the extraction output into the source
mining data with:

- pinned commit identifier;
- source declaration line;
- extracted proposition; and
- a digest of the proposition text.

Translate those propositions normally. Do not treat failure of a theorem
lookup as absence of a mathematical translation.

Completion check: all 19 identifiers are executable and no note contains
"does not export the pinned fact".

### 5.2 Translate all 160 list results with missing constant mappings

The following partition is exact and totals 160:

| Source concept group | Results |
|---|---:|
| Basic sorted and strict-sorted views | 5 |
| Numeric list operations and inclusive ranges | 11 |
| Adjacent distinctness | 11 |
| Extraction, removal, and list/set subtraction | 13 |
| Rotation, selected indices, subsequences, and shuffles | 21 |
| Sorting, insertion, transposition, and stable sorting | 30 |
| Sorted lists constructed from finite sets | 4 |
| Monotone lists and list-step closure | 2 |
| Lexicographic and length-lexicographic orders | 18 |
| Lists of measures | 5 |
| One-step and pointwise list relations | 17 |
| Unique existence over lists | 2 |
| Order-bounded quantifiers and interval sets | 12 |
| Filtering, set views, closures, and transfer rules | 9 |
| **Total** | **160** |

For each group, first use the existing HOL4 representation where it is
extensionally equivalent. Confirmed starting points include:

- `COUNT_LIST`, `GENLIST`, and the list-range theories for numeric ranges;
- `sortingTheory.SORTED` and existing sorting theorems;
- `listTheory.LLEX` and `listTheory.SHORTLEX` for lexicographic orders;
- `listTheory.LIST_REL`, `rich_listTheory` relation theorems, and relation
  closures for pointwise list relations; and
- `LIST_TO_SET`, finite-set operations, and relation theories for set and
  transfer views.

When the source operation has no existing counterpart, define it in
`parityTranslation` from primitive HOL4 list, set, option, and relation
operations. Prove these obligations before adding any benchmark goal:

1. constructor or recursion equations matching the pinned source
   definition;
2. an extensional equality theorem if the HOL4 representation differs;
3. preservation of all source-side preconditions; and
4. a non-circular proof that does not use the result being benchmarked.

Use one corpus module per concept group rather than extending the existing
9,000-line generated list module further. The umbrella list/map family
concatenates those modules for reporting.

Completion check: exactly 160 new executable goals, no list translation
records, and a two-way bridge theorem for every representation mapping.

### 5.3 Translate the three simplifier-implication set results

The source connective `simp_implies` is defined in the pinned source as a
copy of Isabelle's meta-level implication. Its special role controls
simplifier behavior; it does not add a new logical axiom.

Translate its logical content to a HOL4 theorem with hypotheses and
universal variables, and translate its operational role to a local
congruence recipe. For each of `ball_cong_simp`, `bex_cong_simp`, and
`image_cong_simp`, test both properties:

- the translated theorem is kernel-proved; and
- installing it locally causes the simplifier to simplify the premise
  before rewriting the enclosing bounded quantifier or image.

This closes the three results without pretending that an Isabelle
simplifier directive is an ordinary Boolean constant.

### 5.4 Translate the polymorphic additive-image result

Represent the Isabelle commutative additive monoid explicitly. Use either
HOL4's existing algebra record or a benchmark-local record whose laws state
associativity, commutativity, and the additive identity. Quantification over
an Isabelle type becomes quantification over the explicit carrier, and the
translated set is required to be a subset of that carrier.

Prove a representation theorem showing that the explicit-carrier statement
is equivalent to the source statement under the carrier interpretation.
Then benchmark the image theorem with the translated `auto` recipe.

Do not close this entry by testing only `num`, `int`, or `real`; that would
discard the source theorem's polymorphism.

### 5.5 Translate unit order

Define the source unit-order operations in `parityTranslation`:

```text
unit_le _ _ = true
unit_lt _ _ = false
```

Prove that these are the unique preorder and strict-order operations induced
by the one-element carrier. Translate and run both the non-strict and strict
order consequences needed by the pinned result. This is a representation
bridge, not a new global order instance for HOL4's unit type.

### 5.6 Translate all 11 string and character results

Use the existing 256-element HOL4 character representation:

```text
source of_char c   = ORD c
source char_of n   = CHR (n MOD 256)
source ascii_of c  = CHR (ORD c MOD 128)
```

Prove both directions of the character isomorphism using `ORD_BOUND`,
`CHR_ORD`, and `ORD_CHR_RWT` before translating the source equations.

Model `String.literal` as the subtype of character lists whose elements have
codes below 128, matching the pinned source typedef. Define its empty value,
constructor, append, conversion to integer codes, and conversion from
integer codes. Prove the subtype invariant for every constructor and
operation.

Code-generation equations remain ordinary logical theorems in the
benchmark. No HOL4 code generator support is required unless the theorem's
statement itself refers to such support.

Completion check: all 11 results are executable, constructor equality and
empty-constructor distinction are proved from the subtype representation,
and round-trip conversions are tested in both directions.

### 5.7 Translate the three abstract integral-domain results

Translate Isabelle's integral-domain type class to HOL4's explicit
`IntegralDomain` ring record. Source variables become carrier-restricted
variables; source addition, multiplication, subtraction, zero, one, and
powers become the corresponding record operations.

Add a ring-normalization entry point that accepts an explicit ring record
and proves its normalization steps from `IntegralDomain` and carrier
membership hypotheses. Reuse the existing polynomial and certificate code;
only the interpretation and replay layers depend on the record.

Required tests:

- the three translated source results;
- the same identities instantiated to HOL4 integers;
- rejection when the integral-domain assumption is absent;
- rejection when a variable lacks a carrier-membership hypothesis; and
- replay rejection for a deliberately corrupted polynomial certificate.

Do not instantiate the three results only to integers. Their abstract
generality is part of the source statement.

## 6. Close the integer ideal-membership exclusion

Add an `IntIdeal` or equivalently descriptive tactic identifier to
`benchLib`. Its implementation is the existing `intLib.INTEGER_TAC`.

Map `groebner_L113` to that identifier, remove its scope-exclusion entry,
and add a focused selftest using the exact corpus term. Also add a negative
test showing that `INT_RING_TAC` alone leaves the existential goal, so the
distinction between normalization and witness construction remains visible.

The generated report must describe this as integer polynomial witness
construction. Remove the undefined label currently present in the source
record.

## 7. Close the remaining executable tactic failures

Run this section only after complete recipe migration. The remaining list
will then contain actual HOL4 invocation failures rather than omitted
source context.

### 7.1 Use an exact per-goal reduction loop

For each remaining identifier:

1. run only that goal with `HOLBENCHFAMILY` and `HOLBENCHGOAL`;
2. record the residual proof state or timeout location;
3. compute the smallest local change that proves it;
4. classify that change as a reusable rule, preprocessing improvement,
   search improvement, arithmetic improvement, or translation correction;
5. add an engine-level regression independent of the parity corpus;
6. rerun the complete affected source area; and
7. remove the failure entry only after both tests pass.

If an additional tactic solves the goal, use that result to identify a
missing capability in the assigned method. Do not simply change the
assignment unless the original method-to-HOL4 mapping was wrong.

### 7.2 Work in the measured source-area order

Use the following initial partition. Counts will only decrease after recipe
migration.

| Source area | Simp | Auto | Blast | Force | Fastforce | Other | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Lists | 67 | 53 | 10 | 1 | 5 | 1 clarsimp | 137 |
| Sets | 16 | 26 | 75 | 6 | 0 | 0 | 123 |
| Products | 23 | 20 | 24 | 5 | 1 | 0 | 73 |
| Maps | 13 | 5 | 3 | 8 | 7 | 0 | 36 |
| Options | 5 | 6 | 1 | 0 | 0 | 0 | 12 |
| Strings | 0 | 1 | 0 | 0 | 0 | 0 | 1 |
| Presburger example | 0 | 0 | 0 | 0 | 0 | 1 linarith | 1 |

Within each source area, close simplifier failures before classical-search
failures. Classical tactics repeatedly invoke simplification, so this order
prevents diagnosing downstream symptoms of missing normalization.

### 7.3 Rules and preprocessing

Promote a theorem to a seed only when it is useful for a class of goals.
Before promotion:

- search existing simplifier, claset, TypeBase, and seed contributions for
  an alpha-equivalent rule;
- select a terminating rewrite orientation;
- classify safe and unsafe classical rules correctly;
- run the seed inversion audit for every safe rule; and
- add a negative loop or branching test for symmetric, transitive, and
  associativity-like rules.

The current residual goals involve list destructors and append, function and
set extensionality, finite-map lookup/update, option cases, product
projections, bounded set quantifiers, images, and relation membership. The
per-goal reduction loop determines which of these require reusable
normalization rules.

No item in that sentence is considered implemented until its exact residual
goal is shown to close under the normal budget.

### 7.4 Search-engine changes

When rules and faithful context are insufficient:

- for `BLAST_TAC`, capture the smallest tableau trace that demonstrates the
  missing inference or uncontrolled branch;
- for `AUTO_TAC`, identify whether the failure is in simplification, safe
  saturation, unsafe search, or their handoff;
- for `FORCE_TAC` and `FASTFORCE_TAC`, compare their configured depth and
  wrapper order on the same residual state; and
- for every timeout, add a search counter or trace-based regression so the
  fix measures reduced work, not only elapsed time.

An engine change is accepted only when its own existing corpus is unchanged
or improved and all proof replay remains kernel-checked.

## 8. Close the absolute-value recurrence timeout

The remaining arithmetic example contains nine successive absolute-value
recurrences. The current preprocessing expands all sign cases before enough
linear information has been used, producing the timeout.

Implement an interleaved split-and-solve path in `linarithLib`:

1. normalize the current linear assumptions;
2. ask the linear solver whether the current partial sign assignment already
   closes the branch;
3. only if it remains open, select one absolute-value split;
4. solve and prune each child before creating the next level; and
5. memoize canonicalized linear contexts so equivalent sign branches are not
   solved repeatedly.

Retain the existing eager splitter for ordinary small goals until the new
path has equivalent regression coverage. Select the interleaved path when
the number of pending arithmetic splits exceeds a tested threshold; the
threshold must be justified by branch counts, not wall-clock intuition.

Acceptance tests:

- the exact nine-step recurrence succeeds in less than 30 seconds in five
  fresh processes;
- existing integer and real absolute-value split tests still pass;
- a deliberately inconsistent early branch is pruned before later splits;
- the number of visited branches is deterministic and asserted; and
- `LINARITH_TAC` still returns failure, rather than an invalid theorem, for
  a satisfiable sign system.

Remove `presburger_L102` from its failure list only after these checks pass.

## 9. Reporting and regression enforcement

Extend the generated parity report while work is in progress. For each
remaining gap, publish:

- identifier and source location;
- complete source method invocation;
- complete HOL4 recipe;
- outcome (`unsolved` or `timeout`);
- elapsed time for a timeout;
- missing translation concept, when applicable; and
- the repository-local file containing the implementation task.

The summary must separately report:

- bare tactic failures;
- failures after complete translated method context;
- translation work not yet executable; and
- additional-tactic observations.

Do not call an additional-tactic success a fix for the assigned method.

At final closure, keep the detailed generator and assertions even though
all gap tables are empty. They are what make a future regression visible.

## 10. Implementation order and commit boundaries

Each numbered item is a reviewable commit with green focused tests.

1. Add structured method recipes, local compilation, and recipe unit tests.
2. Migrate every existing corpus entry and add the raw-text/recipe
   consistency validator.
3. Add source-statement extraction and translate the 19 inaccessible facts.
4. Add list translation support and executable corpora for all 160 list
   results, one concept group per commit where practical.
5. Add the set meta-implication, additive monoid, and unit-order
   translations.
6. Add character and literal representations and all 11 string results.
7. Add explicit integral-domain normalization and the three abstract
   algebra results.
8. Map integer ideal membership to `intLib.INTEGER_TAC` and remove the sole
   scope exclusion.
9. Close post-migration simplifier and seed-rule failures by source area.
10. Close remaining classical-search failures by source area.
11. Implement interleaved arithmetic splitting and close the recurrence.
12. Remove the final failure records, regenerate `PARITY.md`, and tighten
    the final zero-gap assertions.

Do not combine corpus migration with engine changes. The separate commits
show whether a result changed because its invocation
became faithful or because an engine became stronger.

## 11. Test gates

### 11.1 Per-change focused gates

Run the affected directory's `Holmake` and `selftest.exe`. Run each changed
parity goal individually with additional observations disabled:

```sh
HOLSELFTESTLEVEL=2 \
HOLBENCHNOBATTERY=1 \
HOLBENCHFAMILY=<family> \
HOLBENCHGOAL=<comma-separated-identifiers> \
./selftest.exe
```

For a newly translated group, also assert its exact identifier count and
that none of its identifiers remains in a translation list.

### 11.2 Source-area gates

After each source area reaches zero failures, run its entire family twice in
fresh processes. The two runs must have identical solved identifier sets.
Timeout-sensitive work additionally records branch or search counts.

### 11.3 Complete parity gates

From `src/auto/benchmarks/`:

```sh
Holmake
./selftest.exe
HOLSELFTESTLEVEL=2 ./selftest.exe
./genparity.exe
HOLSELFTESTLEVEL=2 ./selftest.exe
```

The first exhaustive run verifies all 1,072 goals and additional tactic
observations. `genparity.exe` regenerates the report. The second exhaustive
run verifies that the committed report is byte-for-byte reproducible and
that loading the generated artifacts did not change tactic state.

### 11.4 Repository gates

Run:

```sh
tools/h4pedant/h4pedant src/auto/seeds src/auto/benchmarks \
  help/Docfiles
git diff --check
bin/build -t --seq=tools/sequences/upto-parallel
bin/build -F -t
```

The full build is mandatory because the plan adds theories, extends tactic
interfaces, and changes benchmark ancestry.

## 12. Final review checklist

- [ ] The report says 1,072 executable and 1,072 assigned-method solutions.
- [ ] All four shortfall lists are empty.
- [ ] No source result is represented only by a concrete instance of a more
      general source theorem.
- [ ] Every source method argument has a structured HOL4 counterpart.
- [ ] Every changed representation has a proved two-way bridge.
- [ ] Direct-analogue exclusions remain effective for all recipes.
- [ ] No target theorem is installed to solve its own benchmark.
- [ ] The integer witness goal uses the verified existing ideal procedure.
- [ ] The absolute-value recurrence passes the repeated 30-second gate.
- [ ] Seed safety and duplicate-rule audits pass with no new waiver.
- [ ] Routine and exhaustive selftests pass after a clean reload.
- [ ] `PARITY.md` is generated, self-contained, and contains no undefined
      abbreviations or references to external planning documents.
- [ ] The partial and full repository builds pass.
