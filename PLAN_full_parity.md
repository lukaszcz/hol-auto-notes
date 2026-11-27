# Plan: principled full automation parity

Date: 2026-08-16. Baseline commit:
`17fe51fb4cc60319c0c015898daf4522c1fbdeec`.

This plan replaces count-driven gap closing with a root-cause programme.
Benchmark identifiers are acceptance coverage only. No tactic, rule selector,
preprocessor, seed, or translation helper may inspect an identifier or recognize
one of the 74 concrete statements.

## 1. Required outcome

The work is complete only when the generated parity report contains:

| Final measurement | Required value |
|---|---:|
| Executable benchmark goals | 1,072 |
| Goals solved by their assigned HOL4 recipe | 1,072 |
| Accepted scope exclusions | 0 |
| Assigned-tactic limitations | 0 |
| Unavailable translations | 0 |
| Unaccounted source results | 0 |

Every assigned attempt retains the existing 30-second limit. A proof obtained
only by a battery tactic, a larger timeout, a goal-shaped theorem, or a
benchmark-specific tactic does not count.

The expected milestone totals are:

| State | Assigned solutions | Remaining limitations |
|---|---:|---:|
| Audited baseline | 998 | 74 |
| After milestone 1 | 1,051 | 21 |
| After milestone 2 | 1,070 | 2 |
| After milestone 3 | 1,072 | 0 |

These intermediate totals are gates, not permission to force a result into a
particular milestone. If diagnosis shows that a goal belongs to a later root
cause, move it with a written explanation; do not add a special-case proof to
preserve the table.

## 2. Audited baseline and exact worklist

The baseline has 11 set failures and 63 list/map/product failures. Classical,
linear arithmetic, Presburger arithmetic, and algebra already have full
assigned-recipe parity.

The current 74 divide into two historically distinct groups:

1. Forty-nine goals were already failures after direct recipe theorems were
   filtered. Their recipes are dominated by missing or incorrectly translated
   source dependencies.
2. Twenty-five more were exposed when target-shaped ambient simp and claset
   declarations were removed. Four of those are basic recipe/normalization
   omissions, nineteen require general search or domain support, and two need
   higher-order fixed-point or predicate reasoning.

All current shortfall records use the generic `EngineLimitation` cause. During
implementation, maintain a generated diagnostic manifest with these more
useful working classifications:

- `MissingSourceDependency`;
- `RepresentationNormalizationGap`;
- `SearchWitnessGap`;
- `SearchControlGap`;
- `HigherOrderReasoningGap`.

The public shortfall datatype need not change merely to support planning. If it
does change, generated documentation and exact accounting tests must change in
the same commit.

## 3. Non-negotiable correctness and generality constraints

### 3.1 No circular or target-shaped proof inputs

- A recipe may not contain the measured theorem under any name.
- A recipe may not contain a theorem whose beta/eta-normalized conclusion is
  the measured proposition or that proposition wrapped as equality with `T`.
- A persistent simp or claset declaration with that shape remains excluded.
- Do not split a forbidden equivalence into two bespoke implications whose
  only use is to reassemble the benchmark result.
- Do not replace a forbidden target theorem with a lemma having extra vacuous
  hypotheses and the same stripped conclusion.
- A registered definition is admissible only when the source method genuinely
  unfolds that definition. It is not a general exemption for arbitrary named
  theorems.

### 3.2 No benchmark recognition or overfitting

- Production code may not inspect benchmark identifiers, provenance lines,
  source-method strings, or pretty-printed goals.
- A new search rule must be stated as a schema over logical constructors or a
  domain operation. A rule that names a final benchmark proposition is
  rejected.
- A new engine capability needs at least one synthetic positive regression
  unrelated to the corpus and one negative or resource regression.
- A new persistent seed needs source provenance, a generality justification,
  safe/unsafe classification, and seed-audit coverage where applicable.
- Transitivity, symmetry, and forward-closure rules must not be installed in a
  way that creates unbounded fact generation.
- A stronger battery tactic may help diagnose a gap but may not silently
  replace the assigned tactic. If an assigned tactic reuses a common internal
  search component, that integration must be a documented general tactic
  improvement with independent tests.

### 3.3 Faithful source context

- Translate the actual facts, definitions, splits, and rule declarations named
  by the pinned Isabelle proof.
- Prefer an existing statement-correct HOL4 theorem. Otherwise add a faithful
  representation theorem in the benchmark translation theory.
- A representation bridge must relate operations uniformly. It must not assert
  the final source result being benchmarked.
- Preserve polymorphism, assumptions, quantifier order, and source-defined
  operations. Do not replace a difficult source theorem with a convenient
  concrete specialization.

### 3.4 Proof and performance integrity

- Every success is checked through `Tactical.VALID` and kernel replay.
- The timeout surrounds the complete tactic invocation.
- Do not solve a timeout by raising the 30-second budget.
- Search-strength changes need adversarial tests for branching, looping, and
  deterministic candidate order.
- Exact shortfall accounting remains bidirectional: a stale limitation is a
  test failure, as is a new unregistered failure.

## 4. Foundation work before milestone 1

### 4.1 Make raw recipe validity explicit

The family-level exported goals are currently prepared before execution.
Refactor this boundary so preparation cannot conceal a bad raw recipe:

1. Validate every raw corpus entry before deriving ambient exclusions.
2. Stop deleting forbidden method arguments in `prepare_goal`. A forbidden raw
   argument must produce a diagnostic containing the goal ID and argument name.
3. Restrict preparation to deriving goal-shaped ambient claset and simpset
   exclusions and constructing the clean local context.
4. Validate the prepared entry again before compilation.
5. Keep the compiler check as a final invariant, not as the normal filtering
   mechanism.

Add regressions for a direct theorem, a truth-wrapped theorem, an implication
with the measured conclusion, a theorem falsely labelled as a definition, and
a direct theorem nested in `Then` and `AllGoals`.

### 4.2 Add a reproducible resolution manifest

Add a diagnostic mode to the benchmark harness that emits, for each selected
goal:

- ID and source method;
- assigned recipe after legal argument translation;
- names of excluded ambient simp and claset analogues;
- residual goals or timeout;
- elapsed time;
- search statistics where the backend exposes them; and
- the working root-cause classification.

The diagnostic mode must not alter tactic behavior. Generate a baseline
manifest for the 74 goals and retain it under `.agent-files/` as a development
artifact. Use it to review each batch, but do not load it from production code.

### 4.3 Per-goal dependency audit procedure

For every milestone-1 goal:

1. Read the pinned Isabelle declaration and its surrounding named lemmas.
2. Expand `using`, `unfolding`, `simp`, `intro`, `elim`, `dest`, `split`, and
   congruence arguments into an explicit dependency list.
3. Locate the corresponding HOL4 definition or theorem.
4. If absent, state and prove a general translation lemma from lower-level
   definitions and existing library theorems.
5. Check the candidate with `benchLib.theorem_is_goal`; it must not be a target
   analogue unless it is the explicitly unfolded registered definition.
6. Add the dependency to the structured recipe with its real role.
7. Add a negative test when omission of the dependency is expected to expose
   the same capability boundary.
8. Run the selected goal at 30 seconds, then its whole family.

Manual proofs in `parityTranslationScript.sml` are proof leads, not automatically
admissible recipe inputs. Decompose any final-result proof into the definitions
and reusable lemmas that the assigned tactic should actually receive.

## 5. Milestone 1: faithful dependencies and normalization

### 5.1 Objective and exit state

Close 53 goals without changing the core search algorithms:

- replace the invalid dependency strategy for 49 goals; and
- fix four general simplifier/recipe normalization omissions.

Expected exit state: 1,051/1,072 assigned solutions and exactly 21 remaining
limitations.

If a cluster demonstrably requires a general engine capability, leave it open
for milestone 2 rather than embedding search into a benchmark recipe.

### 5.2 Batch M1-A: set dependency reconstruction (3)

Goals:

- `set_L869_doubleton_eq_iff`;
- `set_L928_subset_image_iff`;
- `set_L1604_Pow_singleton_iff`.

Implementation:

1. Remove final-result bridges from `benchSetCorpus.source_args`.
2. Translate the actual `equalityE` and `subset_imageE` behavior as general
   elimination rules over arbitrary set equalities and image inclusions.
3. Supply general membership normalization for insertion, image, subset, and
   powerset through definitions or existing library theorems.
4. Preserve the source `blast` assignment. Search must derive element
   equalities and witnesses after normalization; it must not receive the final
   doubleton, subset-image, or powerset equivalence.
5. Add non-corpus tests using a three-element insertion equality, an image
   subset with a different codomain predicate, and a powerset membership
   obligation. These establish that the rules are schemas rather than
   three-goal patches.

### 5.3 Batch M1-B: rotation and indexed selection (2)

Goals:

- `list_L5241_rotate_conv_mod`;
- `list_L5409_nths_drop`.

Implementation:

1. For rotation, expose `source_rotate_def`, `FUNPOW_MOD`, and a genuinely
   general periodicity theorem. The final `source_rotate_conv_mod` theorem is
   never a recipe input.
2. Validate that periodicity is proved independently from split rotation and
   function iteration, then let the assigned simplifier perform the
   specialization.
3. For `nths`, expose the recursive definition and a general index-shift/image
   normalization theorem. Do not provide `source_nths_drop`.
4. If recursive unfolding alone cannot close arbitrary `count`, add a reusable
   DROP/index-shift theorem or a general induction-derived rewrite, not a
   theorem mentioning the final equality.
5. Test rotation on an unrelated periodic function and index shifting on a
   predicate other than the benchmark set.

### 5.4 Batch M1-C: sorted-list dependency graph (22)

#### Structural preservation (3)

- `list_L6101_sorted_remove1`;
- `list_L6104_sorted_butlast`;
- `list_L6146_sorted_dropWhile`.

Translate the more general source dependencies such as mapped removal,
sorted prefixes, sorted drops, and sorted filters. Specialization to identity,
`FRONT`, or `dropWhile` belongs to the assigned recipe. Reuse HOL4
`SORTED_APPEND`, `SORTED_FILTER`, and transitivity facts where statement-correct.

#### Sorting operations (9)

- `list_L6211_sorted_upto`;
- `list_L6292_sorted_insort`;
- `list_L6298_sorted_sort`;
- `list_L6312_sorted_sort_id`;
- `list_L6315_sort_replicate`;
- `list_L6384_sorted_insort_insert_key`;
- `list_L6389_sorted_insort_insert`;
- `list_L6433_sorted_indexed_from`;
- `list_L6444_stable_sort_key_sort_key`.

Create one coherent translation API for source sorting:

- definitions and representation theorems for source sort, keyed sort,
  insertion, stable sort, and numeric ranges;
- generic sortedness, permutation, and idempotence lemmas;
- explicit WeakLinearOrder projections into reflexivity, transitivity,
  antisymmetry, and totality; and
- specializations performed by recipe-local simplification.

Do not prove twenty-two isolated bridge theorems. Each operation should have a
small algebra of reusable laws, exercised by multiple corpus goals and direct
translation-theory tests.

#### Uniqueness and injective mapping (4)

- `list_L6138_map_sorted_distinct_set_unique`;
- `list_L6690_distinct_if_distinct_map`;
- `list_L6761_anon_L6761`;
- `list_L6770_sorted_key_list_of_set_unique`.

Use general HOL4 results about `ALL_DISTINCT`, injective `MAP`, sorted-list
uniqueness, and list-to-set equality. Translate source `inj_on` only through a
uniform representation definition. Ensure the tactic constructs the required
specialization rather than receiving an equality theorem for the target lists.

#### Transpose and indexed access (2)

- `list_L6453_sorted_transpose`;
- `list_L6487_nth_nth_transpose_sorted`.

Build reusable transpose shape lemmas: column-length monotonicity, filtered-row
membership, and indexed lookup under bounds. Keep arithmetic side conditions
in the normal arithmetic solver. Add rectangular and ragged matrix tests not
present in the corpus.

#### Finite numeric ranges (4)

- `list_L6835_sorted_list_of_set_lessThan_Suc`;
- `list_L6839_sorted_list_of_set_atMost_Suc`;
- `list_L6847_sorted_list_of_set_nonempty`;
- `list_L6873_nth_sorted_list_of_set_greaterThanAtMost`.

Use a general finite-set enumeration interface with theorems for minimum,
deletion, successor intervals, length/cardinality, and indexed enumeration.
Avoid rules tied to the four printed interval expressions. Validate the API on
a separate finite interval and on an arbitrary finite WeakLinearOrder set.

### 5.5 Batch M1-D: recovered list concepts (7)

Goals:

- `list_L3349_anon_L3349`;
- `list_L3381_anon_L3381`;
- `list_L3385_anon_L3385`;
- `list_L5527_Nil_in_shufflesI`;
- `list_L5470_subset_subseqs`;
- `list_L5441_distinct_set_subseqs`;
- `list_L6972_mono_lists`.

Implementation:

- give `source_abort_empty_set` a uniform definitional semantics and simplify
  through emptiness, rather than using `source_set_empty_abort`;
- state one general fold/map homomorphism theorem usable for both INF and SUP;
- expose recursive shuffle rules and derive the empty shuffle case;
- expose the general relationship between subsequences and finite subsets,
  plus separate cardinality/distinctness lemmas; and
- prove monotonicity of the set-of-lists constructor from `SUBSET_DEF` as an
  operation-level theorem.

Each supporting theorem must have a translation-theory test with a different
function, relation, or list shape from the benchmark instance.

### 5.6 Batch M1-E: code, well-foundedness, lexicographic, and relation
dependencies (15)

#### Code and finite closure (2)

- `list_L8673_these_set_code`;
- `list_L8701_trancl_set_ntrancl`.

Normalize `these` and `map_filter` through their definitions. For finite
transitive closure, translate the general stabilization theorem with an
explicit finite carrier/cardinality bound; do not supply the final list-set
instance.

#### Well-founded relation constructors (2)

- `list_L7922_wf_listrel1_iff`;
- `list_L7771_wf_measures`.

Provide reusable accessibility-preservation theorems for one-step list
relations and lexicographic lists of measures. Prove the constructor laws by
induction in the translation theory; expose only general constructor theorems
to the assigned recipes.

#### Lexicographic relations (6)

- `list_L7247_lex_conv`;
- `list_L7256_lenlex_conv`;
- `list_L7387_lexord_same_pref_if_irrefl`;
- `list_L7508_lexord_trans`;
- `list_L7537_lexord_irrefl`;
- `list_L7570_asym_lenlex`.

Build a relation-lifting API for source lex, length-lex, and lexord:

- definitional conversion to HOL4 list relations;
- prefix cancellation under irreflexivity;
- preservation of transitivity, irreflexivity, and asymmetry; and
- length-order interaction.

Test property preservation with fresh relations. Never add the six final
property statements individually as simp rules.

#### List/set relation reasoning (5)

- `list_L7054_set_trans_list_step_subset_trancl`;
- `list_L7954_listrel_iff_nth`;
- `list_L7995_equiv_listrel`;
- `list_L8709_wf_set`;
- `list_L8999_set_Cons_transfer`.

This subsection has five goals; together with the two code, two
well-foundedness, and six lexicographic goals, batch M1-E contains fifteen
goals. The milestone total remains 49 dependency goals because Sections
5.2--5.5 contain the other thirty-four.

Use general relation-constructor laws:

- edge inclusion and monotonicity of transitive closure;
- recursive and indexed characterizations of `LIST_REL` derived from its
  constructors, without feeding the final iff;
- separate reusable preservation of reflexivity, symmetry, and transitivity;
- the finite-relation connection between acyclicity and well-foundedness; and
- relator composition for set-valued list construction.

Do not evade the target check by creating two target-specific directions of an
iff. The directional laws must be independently useful constructor theorems or
the assigned tactic must derive them from recursion.

### 5.7 Batch M1-F: general simplifier/recipe omissions (4)

Goals:

- `list_L8167_list_all_iff`;
- `product_type_L785_curry_conv`;
- `product_type_L797_curry_case_prod`;
- `product_type_L800_case_prod_curry`.

For CURRY/UNCURRY, translate `curry_def` and `case_prod_unfold` to
`pairTheory.CURRY_DEF`, `pairTheory.UNCURRY_DEF`, function extensionality, and
beta/eta normalization. The existing neighboring curry goals are mandatory
regressions, ensuring the fix is a method-argument correction rather than a
three-ID exception.

For list predicates, do not reinstall `EVERY_MEM` as a goal-shaped rewrite.
Provide a general recursive normalization path for `EVERY`, membership, and
`LIST_TO_SET`, or a reusable simplifier conversion justified for all list
predicate occurrences. Test both universal and existential list predicates,
empty/cons cases, and a nested predicate.

### 5.8 Milestone-1 acceptance gate

The milestone is complete only when:

- raw and prepared corpus validation pass;
- the 49 recipes contain no final-result bridge;
- the four normalization fixes have non-corpus regressions;
- set shortfalls contain exactly the eight milestone-2/3 set IDs;
- library shortfalls contain exactly the thirteen milestone-2 map/product
  IDs;
- the exhaustive assigned-only run reports 1,051/1,072; and
- routine selftests and `bin/build -t --seq=tools/sequences/upto-auto` pass.

## 6. Milestone 2: general extensional, witness, and case search

### 6.1 Objective and exact worklist

Close nineteen goals by improving reusable normalization and search:

Set goals (6):

- `set_theory_L180`;
- `set_L1125_image_Pow_surj`;
- `set_L1593_ex_bool_eq`;
- `set_L1610_Pow_Compl`;
- `set_L1844_the_elem_eq`;
- `set_L1967_pairwise_image`.

Map goals (9):

- `map_L519_map_upds_twist`;
- `map_L723_ran_map_upd`;
- `map_L810_graph_map_add`;
- `map_L816_fst_graph_eq_dom`;
- `map_L822_snd_graph_ran`;
- `map_L828_finite_graph_map_of`;
- `map_L849_inj_on_fst_graph`;
- `map_L857_upd_None_map_le`;
- `map_L863_map_le_imp_upd_le`.

Product-image goals (4):

- `product_type_L1162_fst_image_times`;
- `product_type_L1165_snd_image_times`;
- `product_type_L1168_fst_image_Sigma`;
- `product_type_L1171_snd_image_Sigma`.

Expected exit state: 1,070/1,072 assigned solutions, with only
`set_theory_L79` and `set_theory_L199` remaining.

### 6.2 Proof-producing extensional normalization

Implement a reusable normalization phase for the clasimp family:

1. Turn set equality into pointwise membership equivalence once.
2. Turn function equality into pointwise equality once.
3. Normalize membership in insertion, union, intersection, difference,
   complement, image, preimage, powerset, Sigma, and comprehensions.
4. Normalize pair projections and option case expressions after appropriate
   case splits.
5. Preserve assumptions for `asm_full_simp` and avoid repeatedly applying
   extensionality to already pointwise goals.

Every transformation must return a kernel theorem or ordinary tactic
validation. Add termination tests for nested set/function equalities and ensure
the phase does not oscillate between extensional and constructor forms.

Do not add final equalities such as graph-domain or image-projection theorems to
the default simpset. The point is to reduce whole families to first-order
membership obligations.

### 6.3 Invocation-aware FORCE search

`CS_FORCE_TAC` currently clarifies, simplifies, and then relies on classical
best-first search. Strengthen it with the same temporary claset and simpset
used by the invocation:

1. clarify safely;
2. run assumption-aware full simplification;
3. saturate deterministic safe rules;
4. fairly interleave classical best-first search with tableau search capable
   of existential witness instantiation;
5. simplify newly exposed subgoals; and
6. require complete closure.

Do not implement this as an unconditional serial fallback that repeats an
exponential search. Prefer a shared lazy search frontier or bounded staged
schedule under the outer timeout. Preserve deterministic rule order and expose
statistics for candidate expansion and maximum depth.

Synthetic regressions must include:

- construction of a pair witness through `IMAGE`;
- construction of a complement or subset witness;
- an option update requiring a `NONE`/`SOME` split;
- a satisfiable branching problem that must terminate without exploring an
  exponential irrelevant prefix; and
- a failure case that returns normally rather than timing out.

### 6.4 Resource-bounded AUTO deepening

Replace reliance on one fixed shallow depth with fair staged search:

- reuse work between increasing bounds where the engine representation allows;
- interleave tableau and classical depth search instead of exhausting one
  first;
- keep simplification wrappers invocation-local;
- retain the complete outer timeout; and
- report which stage found the proof.

Add adversarial tests analogous to the linarith disjunction regression: several
irrelevant satisfiable branches before one decisive branch must not cause an
exponential timeout.

### 6.5 General witness construction

Witnesses must be inferred from logical constraints, not selected by goal ID.
Implement witness handling in the internal unsafe search representation with
metavariables and kernel replay:

- unification may synthesize pair constructors and applications from image or
  graph membership;
- set witnesses may be lambda abstractions, `EMPTY`, complements, images, or
  comprehensions only when those terms arise from general introduction rules
  or unification constraints;
- option witnesses follow datatype cases;
- occurs checks and type checks are mandatory; and
- candidate enumeration must be fair and resource bounded.

HOL4 kernel subgoals themselves do not contain goal metavariables. Do not
instantiate unknowns directly in kernel goals; follow the existing BLAST/MESON
pattern and replay the resulting proof.

### 6.6 Domain rule packages

Add only reusable constructor/destructor rules, with source provenance when
persistent:

#### Sets

- image introduction and destruction;
- powerset membership and subset normalization;
- complement membership and variance;
- boolean datatype exhaustion;
- uniqueness-to-choice simplification; and
- pairwise/image transport stated over arbitrary relations and functions.

#### Function-valued maps

- pointwise update equations;
- option overlay and case normalization;
- domain, range, and graph membership definitions;
- graph uniqueness as a general functional property;
- `map_le` pointwise introduction/destruction; and
- finite graph construction from association lists.

Keep this representation distinct from HOL4 finite maps. Do not silently
translate function-valued source maps to `fmap` merely because its library is
stronger.

#### Product sets

- Sigma and Cartesian-product membership;
- pair projection simplification;
- image membership for `FST` and `SND`; and
- empty-fibre case analysis.

Rules that discard information are unsafe. Rules claimed safe must pass
`seedAudit`. Transitivity-like facts belong in controlled forward reasoning,
not the ordinary claset.

### 6.7 Milestone-2 acceptance gate

The milestone is complete only when:

- all nineteen goals close with their existing assigned recipe category;
- each engine change has independent positive, negative, and resource tests;
- no goal-shaped theorem was added to a global or local context;
- seed safety and stale-waiver tests pass;
- the exhaustive assigned-only run reports 1,070/1,072;
- only the two milestone-3 IDs remain in the shortfall files; and
- the `upto-auto` build passes without material search-time regressions in
  previously green families.

## 7. Milestone 3: higher-order fixed-point and predicate reasoning

### 7.1 Objective

Close the final two goals through general higher-order capabilities:

- `set_theory_L79`: fixed-point existence for a monotone set transformer;
- `set_theory_L199`: predicate/set instantiation needed for induction-style
  closure reasoning.

Expected exit state: 1,072/1,072 and empty execution shortfall lists.

### 7.2 Compositional monotonicity solver

Recommended design: add an internal proof-producing monotonicity solver rather
than a fixed-point theorem specialized to complement and image.

The solver should:

1. represent positive and negative variance;
2. prove monotonicity compositionally through lambda abstraction and function
   composition;
3. know general variance rules for image, preimage, complement, union,
   intersection, and constant functions;
4. handle the fact that complement is antitone, so two complement layers
   restore monotonicity;
5. discharge pointwise subset obligations through the existing set
   normalization and assigned classical search; and
6. produce a theorem accepted by `fixedPointTheory.lfp_fixedpoint`.

The fixed-point recipe should use the general HOL4 least-fixed-point theorem,
prove monotonicity of the operator, choose `lfp operator`, and finish through
the assigned classical tactic. It must not use
`source_compl_image_fixedpoint_iff` or any theorem stating existence for that
concrete operator.

Independent tests must cover:

- a monotone union transformer;
- an antitone transformer that is correctly rejected;
- a composition of two antitone transformers;
- a preimage/image transformer unrelated to the benchmark; and
- a nested lambda whose variance depends on a bound variable.

### 7.3 Higher-order pattern witness synthesis

The induction-style goal requires instantiating a quantified set or predicate
with a lambda abstraction assembled from the current proposition. Implement a
restricted, replayable higher-order pattern capability in unsafe search:

1. support Miller-pattern-style instantiation where an unknown predicate is
   applied only to distinct bound variables;
2. synthesize lambda abstractions from matching membership and predicate
   constraints;
3. keep occurs, scope, and type checks explicit;
4. delay non-pattern constraints rather than guessing arbitrary terms;
5. integrate with tableau proof replay; and
6. bound and instrument the search.

This capability must not recognize natural-number induction syntax. The
benchmark should become an instance of a general ability to instantiate a
quantified predicate/set with the property being proved.

Independent tests must include:

- instantiating a quantified predicate over a datatype other than `num`;
- instantiating a set comprehension from base and closure assumptions;
- a negative non-pattern unification problem that is rejected cleanly;
- a scope-escape case; and
- competing predicate candidates that exercise fair search.

If restricted higher-order unification proves too invasive, the acceptable
fallback is a general, proof-producing predicate-abstraction rule for
second-order universal assumptions. A rule specialized to `0`, `SUC`, or the
benchmark's printed proposition is not acceptable.

### 7.4 Milestone-3 acceptance gate

The milestone is complete only when:

- both final goals close under their assigned recipes;
- monotonicity and higher-order witness tests pass independently of the
  corpus;
- no benchmark-specific rule or theorem exists;
- all execution and translation shortfall lists are empty;
- exhaustive assigned-only execution reports 1,072/1,072; and
- exhaustive battery generation still completes and records observations
  without affecting the assigned count.

## 8. Testing and integration protocol

### 8.1 Per-change checks

For a recipe or translation-theory change:

```sh
cd src/auto/benchmarks
Holmake
HOLBENCHFAMILY=<family> HOLBENCHGOAL=<ids> \
  HOLBENCHNOBATTERY=1 HOLSELFTESTLEVEL=2 ./focus.exe
./selftest.exe
```

For tactic or seed changes, also build and run the changed directory's
`selftest.exe`. Persistence or attribute changes require the corresponding
`theory_tests/` scenarios.

### 8.2 Batch gate

After each coherent batch:

```sh
bin/build -t --seq=tools/sequences/upto-auto
```

Run `git diff --check` and confirm that no generated log or heap artifact is
tracked.

### 8.3 Milestone gate

At each milestone:

```sh
cd src/auto/benchmarks
HOLBENCHNOBATTERY=1 HOLSELFTESTLEVEL=2 ./selftest.exe
./genparity.exe
```

The assigned-only exhaustive run is the fast correctness gate. The generator
is the official 30-second assigned-plus-battery report and must reproduce the
committed `src/auto/PARITY.md` exactly.

Before final handoff, run `bin/build -F -t` if any change lands outside
`src/auto/`; otherwise the required project gate is `upto-auto`, followed by
the exhaustive parity generator.

## 9. Change and review structure

Use small commits with one root cause each. Recommended sequence:

1. raw recipe validation and diagnostic manifest;
2. set dependency reconstruction;
3. sorted-list translation API;
4. remaining list relation/closure dependencies;
5. pair and list-predicate normalization;
6. extensional normalization;
7. FORCE/AUTO search control and witness replay;
8. general set/map/product rule packages;
9. monotonicity solver;
10. higher-order pattern witness synthesis;
11. empty shortfall ledgers and regenerated parity report.

Every commit that removes shortfalls must include:

- the general implementation;
- synthetic regressions;
- the affected corpus regression;
- exact accounting updates; and
- measured before/after outcomes under the normal timeout.

Do not combine a tactic-strength change with unrelated report regeneration or
large mechanical corpus edits. This keeps regressions attributable and makes
it possible to revert an over-broad rule without losing independent progress.

## 10. Final definition of done

Full parity is established only when all of the following are simultaneously
true:

1. `PARITY.md` reports 1,072/1,072 assigned solutions.
2. Both execution shortfall lists and all translation-gap lists are empty.
3. Raw and prepared corpus validators find no measured theorem or target-shaped
   proof input.
4. No persistent simpset or claset analogue can close a measured goal by
   recognition.
5. Every new tactic capability has independent schema-level tests.
6. Every new persistent safe rule passes the seed audit.
7. The exhaustive generator completes with the 30-second per-attempt budget.
8. `bin/build -t --seq=tools/sequences/upto-auto` passes.
9. `bin/build -F -t` passes when required by change scope.
10. No implementation path reads benchmark IDs or provenance.

The number 1,072 is the final verification result, not the design input. The
implementation is accepted because it supplies faithful source dependencies,
general proof-producing normalization, reusable search strength, and
higher-order reasoning that continues to work on problems outside this corpus.
