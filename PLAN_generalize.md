# Plan: generalize the tactics in src/auto

Date: 2026-09-22.
Reviewed baseline: `6099df52d972e191364661c0d8f9b7383fbebc1f`.
Status: proposed implementation plan; implementation has not started.

## 1. Objective and scope

Make the public tactics in `src/auto` behave according to explicit,
reusable contracts for facts, normalization, inference and resource use.
Fix the reproduced violations of those contracts, then replace the
fragmented policies that made them possible.

Success is an engine property: the same mechanism works for arbitrary
predicates, types and rule declarations within its documented fragment.
There is no solved-count target. A mechanism is not justified by the
particular theorem that first exposed its absence.

Primary scope:

- `rules/`: invocation arguments, fact provenance and rule declarations.
- `classical/`: matching, unification, candidate enumeration, search and
  replay.
- `clasimp/`: simplification/search integration and public method policy.
- `aesop/` and `blast/`: fact consumers, resource accounting and resumable
  search interfaces where needed.
- `seeds/`: reusable declarations and their interaction with normalization.
- `linarith/`, `linarith/instances/` and `order/`: integration contracts,
  cancellation and extension tests; preserve their theorem-driven engines.
- `src/simp/src/`: narrowly scoped, reusable, opt-in support if the chosen
  normalization contract cannot be expressed by existing interfaces.

The benchmark parser, recipes, recognition detectors and translation
theory are not the subject of this plan. Existing benchmark tests remain
downstream regression checks. Do not repair a tactic regression by
changing a goal, supplying another fact, or weakening a detector. Do not
mine new Isabelle goals or seek the withheld corpus.

This plan does not call for replacing the classical, tableau or Aesop
engines with one engine, implementing unrestricted higher-order
unification, or proving termination of arbitrary user rewrite systems.

## 2. Starting evidence

The engine-only review reproduced the following defects through public
or explicitly parameterized tactic interfaces. Existing `rules`,
`clasimp` and `aesop` selftests nevertheless passed.

### E1. Bound-variable spelling changes fact instantiation

`rules/clasetLib.sml`, `goal_type_instances`, calls `SPEC_ALL` before
deciding which variables are shared with the goal. A formerly quantified
variable can then be mistaken for a fixed goal variable with the same
name and type.

With the target

```text
(FST ((u,u):'b#'b) = u) /\ ((x:'a) = x)
```

inserting `!x:'a. FST (x,x) = FST (x,x)` produces one assumption;
inserting its alpha-equivalent version with binder `z` produces two,
including the instance at `'b`.

### E2. A search optimization removes a fact from a safe consumer

`rules/clasetLib.sml`, `declare_invocation_facts`, turns a supplied
implication into an unsafe destruction rule and withholds the assumption.
The policy also applies to `CLARSIMP_TAC`, which performs no unsafe
search.

For fresh opaque predicates and a proved fact `!x. P x ==> Q x`, on
`P a |- Q a`:

- `ASSUME_TAC fact THEN CLARSIMP_TAC []` closes.
- `CLARSIMP_TAC [fact]` does not close.
- `AUTO_TAC [fact]` closes through the unsafe rule route.

### E3. Forward chaining clips useful work behind redundant work

`classical/clasetStep.sml`, `forward_rule_results`, takes 200 candidate
applications before filtering consequences already in the assumptions.

Use one safe forward rule `P x ==> Q x`, assumptions `P a0` through
`P a200` and `Q a0` through `Q a199`, and target `Q a200`. Aesop misses
the proof with a 1000-application budget. Moving `P a200` first makes
the same proof succeed.

The reproduction sources are in
`auto_engine_review_2026-09-22/selftest.sml`, beside this plan. They
currently assert that the defects occur. Convert them into assertions of
the intended behavior; do not copy their expected outcomes unchanged.

### Architectural risks requiring design work

- Fact types are instantiated eagerly from currently visible terms.
  This is an approximation of schematic facts, not their representation.
- `clasimpLib` combines context-first simplification, overlap heuristics,
  permutation instances, bottom-up reducers and extensionality policies.
  The individual mechanisms have no single stated traversal contract.
- `FORCE_TAC` uses a fixed 500-expansion first-best turn, followed by
  fixed-depth alternatives. Work within one expansion is not bounded by
  that number, and suspended frontiers are not generally preserved.
- Seed soundness and safe-rule preservation are checked, but those checks
  do not establish a coherent normal form or good interaction with rules
  stated over an abstraction that the simpset unfolds.

These are not evidence of kernel unsoundness. They concern tactic
strength, composition, predictable resource use and generality.

## 3. Invariants and acceptance contract

### 3.1 Logical and representation invariants

1. Every success reconstructs a kernel theorem. Validate its conclusion
   against the original target and its hypotheses against the permitted
   context, including the support hypotheses of supplied theorems.
2. Bound-variable renaming cannot change fact eligibility, fixed-variable
   classification, available type instances or logical rule views.
3. Fresh schematic variables are distinct from goal parameters and from
   schematic variables in other rule applications. Fixed variables stay
   fixed; occurs checks and eigenvariable scope checks remain effective.
4. A supplied fact remains available in a form usable by the consumer
   that received it. Classification as a search rule cannot silently
   remove the fact from simplification or safe reasoning.
5. Derived views retain their source theorem, support, instantiation and
   reconstruction evidence. They are never treated as new axioms.
6. Simplification and search agree on the representation of goals and
   applicable rules. Changing representation must not silently strand a
   rule on the other side of an equivalence.

### 3.2 Operational invariants

1. Safe methods retain their documented boundary. Restoring access to a
   fact does not authorize unsafe witness guessing or arbitrary search.
2. A candidate sequence distinguishes exhaustion from a resource cutoff.
   Resource-limited incompleteness must be observable to its caller.
3. Already-known consequences do not consume the useful-application
   budget. Enumerating and rejecting them still consumes enumeration work.
4. Resource ownership is per invocation. Nested tactics share or receive
   explicitly allocated budgets; they cannot accidentally reset them.
5. Cancellation and exceptions clean up mutable search state. A user
   interrupt is not converted into ordinary tactic refusal.
6. Invocation-local facts, caches and declarations do not escape into
   another invocation, theory or explicit proof context.
7. Rule priorities, argument order, declaration provenance and persistence
   behavior remain stable except for documented, intended changes.

### 3.3 What invariance does and does not promise

Alpha-equivalence is a hard semantic requirement. Type-variable renaming
must preserve the same fixed/schematic relationships and admissible
instances. Compare semantic results modulo fresh-name choices.

Assumption order can legitimately affect a heuristic search trace and its
cost. Do not require identical node counts or identical proof scripts for
every permutation. Require that finite, deliberately bounded test
fragments reach the same closure when given enough resources, and that
reordering cannot expose a hidden, unreported candidate cutoff.

Likewise, adding irrelevant material may increase search cost. The
guarantee is correct accounting, fair continuation where promised and no
semantic loss caused by classification or duplicate filtering. It is not
universal proof success at a fixed wall-clock limit.

## 4. Architectural decisions and compatibility

The recommendations below make the plan concrete. They are proposed
architecture, not claims that these interfaces already exist.
`src/auto/CLAUDE.md` reserves architectural decisions for the owner.
Resolve a decision at the first phase that depends on it, with the
contract, alternatives and API impact prepared for review. Do not add
approval gates for ordinary tests, local fixes or evidence collection.

| Decision | Alternatives | Recommendation |
|---|---|---|
| D1: fact representation | More eager insertion heuristics; theorem-backed invocation facts with consumer views | Use invocation facts; keep literal insertion as an explicit compatibility operation |
| D2: normalization | Accumulate wrapper passes; opt-in mode in the existing simplifier | Reuse the simplifier and give automation one explicit traversal contract |
| D3: resource API | More global limits; invocation budget and typed search outcomes | Add an invocation budget with separate work dimensions and compatibility wrappers |
| D4: portfolio scheduling | Restart engines with larger constants; resumable bounded turns | Resume frontiers where possible; make any restart and its cost explicit |
| D5: abstraction handling | Unfold definitions eagerly everywhere; preserve heads or transport rules by certified views | Preserve abstractions by default and transport rules where a chosen normal form requires it |

D1 must account for the prior decision to avoid inserting and declaring
an implication into the same search: restoring all duplicate paths would
reintroduce its performance problem. E2 is new evidence that the blanket
policy is incorrect for safe consumers. Preserve the optimization's
purpose while correcting the consumer contract.

Preserve existing uppercase tactic entry points and marker meanings.
Introduce configuration or detailed-result entry points additively; do not
silently change the interpretation of existing depth and application
limits. Update stale signature comments when behavior changes.

The current tree carries explicit tactic contexts. New invocation state
must use the context passed to the tactic, not capture a fresh ambient
`Context.snapshot()` in the middle of a run. Audit touched callbacks and
tests for this distinction. A legacy convenience wrapper can take its
snapshot at its documented boundary.

Keep the existing dependency layers. In particular, `rules/` must not
depend on `simp` or on higher engine modules. Put theorem/fact metadata
and generic callback contracts below their consumers; put simplifier
views in `clasimp/`. Check the actual `Holmakefile` dependencies before
placing a new module. Use portable Standard ML, not Poly/ML-specific
continuations or threading as the implementation of search resumption.

## 5. Phase G0: turn the review into executable contracts

Purpose: establish failures independently of the implementations that will
replace the current policies.

Work:

1. Add E1 to `rules/selftest.sml`, E2 to `clasimp/selftest.sml`, and E3
   to `aesop/selftest.sml`. Add a lower-level candidate test in
   `classical/selftest.sml` if needed to isolate E3's cutoff.
2. Assert the corrected behavior. Keep the facts proved and the test
   predicates opaque to the tactics under test. Do not use axioms,
   admitted proofs, exported simplification definitions or benchmark
   modules to make the synthetic goals close.
3. For E1, compare the set of type instances modulo alpha-equivalence
   and add a small behavioral consequence requiring the second carrier.
   Do not pin a redundant-assumption count as the long-term contract.
4. For E2, include both the explicit-insertion control and direct public
   invocation. Inspect residual goals for safe methods as well as
   checking closing cases.
5. For E3, vary the amount of clutter around the old boundary, not only
   exactly 200: include 0, 1, 199, 200, 201 and a larger finite case.
   Rotate the useful premise through early, middle and late positions.
6. Record the public methods' intended behavior with plain facts,
   `Simp`, `Intro`, `Dest`, `Forward`, and safe variants. Distinguish a
   fact argument from a request to change a rule's safety or orientation.
7. Run the relevant existing engine suites and save the baseline results.

Acceptance:

- The new assertions fail at the reviewed baseline for the stated causes.
- Positive controls pass, so a broken fixture or missing theory load is
  not mistaken for a tactic defect.
- The failures are independent of names from the visible corpus.

Keep failing-first evidence with the fixing commits; do not leave the
integration branch permanently red while later phases are developed.

## 6. Phase G1: repair hygienic fact instantiation

Primary files: `rules/clasetLib.sml`, its signature and selftest.

This is a bounded correctness fix before the larger fact redesign.

Work:

1. Classify the original theorem before `SPEC_ALL`. Record its genuine
   free variables, hypothesis support and quantified variables separately.
2. Specialize quantified variables freshly, avoiding all goal parameters,
   assumptions, theorem support and other facts in the invocation.
3. Determine fixed type variables from genuine fixed/shared variables
   and theorem support, never from names introduced by specialization.
   A support hypothesis may only be instantiated when that transformed
   support is justified in the invocation context.
4. Freshen schematic type variables apart before matching. Preserve the
   relationships among argument and result types; do not identify types
   merely because independently constructed terms use the same spelling.
5. Deduplicate resulting instances by theorem content and support, not
   only by conclusion. Preserve the documented ordering of literal
   insertion and do not discard the original fact without justification.
6. Correct the signature's description of fixed and schematic variables.
   Explicitly document the legacy convention for genuinely free variables
   that a supplied fact shares with the goal.

Tests:

- E1 under several bound-variable names, including deliberate collisions.
- Renamed type variables, different domain/result carriers and nested
  product/function types.
- Two separate citations with coincidentally equal variable names.
- A genuinely shared free variable that must remain fixed.
- A theorem with hypotheses: no generalized or instantiated support may
  disappear from validation.
- Facts with no quantified variables and facts needing no specialization.

Acceptance: instance eligibility is invariant under bound-variable and
schematic-type renaming; support and fixed-variable tests remain sound.
Re-ablating the hygiene fix restores E1's failure.

## 7. Phase G2: represent facts once and expose consumer-specific views

Depends on G1 and D1. Primary files: `rules/clasetLib`, the invocation
front ends in `classicalLib`, `tableauLib`, `clasimpLib` and `aesopLib`,
plus their selftests. New module names are to be chosen at implementation.

### 7.1 Invocation fact representation

Introduce an invocation-local fact environment containing, conceptually:

- The original theorem and its hypothesis support.
- Fixed term/type parameters and freshly scoped schematic variables.
- Stable source identity within the invocation.
- Derived literal, rewrite, introduction/destruction or forward views.
- The theorem conversions and instantiations needed to replay each view.

Keep facts schematic until a consumer has an actual application site.
Do not infer the complete set of useful instances once from the initial
goal: later rewrites and search steps can expose new terms and carriers.
Generate instances lazily at query sites and cache only under keys that
include the relevant substitution and context generation.

Derive views using existing rule canonicalization and theorem operations.
Do not create a second unifier or a second rule index merely for facts.
Hypotheses remain fixed support unless the context justifies a transformed
instance. Proof replay must discharge that support explicitly.

### 7.2 Consumer contract

| Consumer | Required access to a plain supplied fact |
|---|---|
| `INSERT_FACTS_TAC` | Literal insertion with its documented residual order and hygienic instance policy |
| `SAFE_TAC`, `CLARIFY_TAC`, safe Aesop | Fact availability through existing safe assumption/inference behavior; no implicit promotion of an unsafe rule |
| `CLARSIMP_TAC` | Context facts available to safe simplification and clarification |
| `AUTO_TAC`, `FORCE_TAC`, `FASTFORCE_TAC` | Facts available to simplification and to schematic rule search at their respective phases |
| `BLAST_TAC` | Schematic tableau facts/rules without importing a simplification phase |
| Aesop search | Views appropriate to normalization, safe and unsafe phases, with shared provenance |
| Linarith/order interfaces | The supported arithmetic/order reading of supplied facts, retaining their theorem support |

The contract does not require every method to prove every consequence of
a supplied fact. It requires that the method's documented reasoning is
not deprived of that fact by another consumer's optimization.

### 7.3 Avoid duplicate search without losing information

Give simplification a context view and search a rule view of the same
fact. Avoid sending both through equivalent unsafe expansion paths.
Deduplicate identical applications using source identity, instantiated
view, consumed premises and relevant substitution. Do not suppress
distinct applications merely because they originate from one theorem.

Retain a literal route where it has different logical uses: a fact may be
needed as a premise, under a connective, or by a consumer that cannot
apply its rule view. Establish that distinction from the representation
and consumer contract, not from a goal name or a list of exceptions.

A small consumer-policy correction may land first to fix E2. It must be
removed or absorbed by the shared fact environment; do not retain two
permanent independent routing systems.

Tests and acceptance:

- E2 passes through public `CLARSIMP_TAC` without enabling unsafe search.
- Plain facts, implications, negations, equivalences, quantified facts,
  conjunctive facts and facts with hypotheses retain the expected uses.
- A fact can be used at two distinct types in one proof, including a
  type/application exposed only after a preceding inference.
- Safe methods reject cases requiring an undetermined witness.
- A search using a compiled rule does not also pay for the same assumption
  expansion at every node; test semantic work, not one exact node count.
- No invocation modifies the persistent claset, simpset or fact store.
- Existing argument markers and observable declaration behavior survive.

## 8. Phase G3: make candidate enumeration honest and resumable

Primary files: `classical/clasetStep`, `classical/clasetSearch`,
`aesop/aesopRule`, `aesop/aesopSearch`, and relevant signatures/tests.
Depends on G0; can be implemented independently of G2's fact redesign.

Work:

1. Remove the unconditional `take_seq forward_alternative_limit` as a
   semantic endpoint. Do not replace 200 with a larger magic number.
2. Filter already-known and duplicate consequences before charging the
   useful-application budget. Compare in the arriving substitution store,
   preserving the current safeguard against sibling-dependent filtering.
3. Charge raw candidate examination separately. Duplicate filtering must
   not turn an infinite or enormous stream into unmetered computation.
4. Expose the distinction between a yielded candidate, sequence
   exhaustion and a scan-budget yield. Preserve the enumeration cursor
   when work remains, including partial multi-premise matching state.
5. Carry the cursor through the Aesop rule application/search layer.
   Resuming must not repeatedly examine the same first 200 candidates.
6. Invalidate or refresh cursors when assumptions or substitutions change.
   A cursor is valid for a particular goal/context/store generation;
   stale duplicate caches cannot hide newly enabled consequences.
7. Until a caller supports resumption, propagate an explicit cutoff
   result or diagnostic. Do not translate it into ordinary exhaustion.

Tests:

- E3 and the boundary/permutation family from G0 all close with enough
  examination budget, using only the declared forward rule.
- Many duplicate derivations with few unique consequences.
- Multiple premises producing a Cartesian product of candidates.
- A deliberately insufficient budget reports cutoff, not exhaustive
  failure; repeated bounded resumptions reach the same consequences as
  one adequately funded run.
- Changing the context/store enables a previously inapplicable rule.
- Forward application retains its major premise; destruction retains its
  distinct consumption semantics.

Acceptance: the hidden prefix cap is gone, useful and examination work
are distinguished, and interruption cannot masquerade as saturation.

## 9. Phase G4: define one automation normalization contract

Depends on D2 and D5; integrate with G2 fact views. Primary ownership is
`clasimp/`, with narrowly scoped `simp` support if required.

### 9.1 Inventory and specification

Inventory the current passes by input, output, traversal position,
context access, progress measure and consumer:

- `context_first` and `refining`.
- Conditional witness solving and miniscoping recovery.
- Permutative-rule instantiation and orientation.
- Bottom-up declarations and invocation-local reducers.
- `membership_heads`, pointwise conversion and extensional normalization.
- Assumption/conclusion fixpoints and cascade-specific simplification.
- Fact/rule normalization before a search engine consumes them.

Write the intended contract before replacing a pass:

1. Congruence rules decide which children may be simplified and under
   which local assumptions. In particular, weak conditional congruence
   must not eagerly unfold both recursive branches.
2. In the recommended opt-in traversal, normalize permitted children
   before applying ordinary parent rewrites, then revisit changed terms
   subject to the work budget. Explicit congruence behavior takes priority
   over a generic traversal slogan.
3. Local and ambient rules share explicit, deterministic precedence at
   the same redex. A rule's registration name does not select a different
   traversal algorithm.
4. Conditional rewriting respects fixed parameters and uses the shared
   fact environment to find witnesses. Open variables are not guessed
   outside the supported matching/unification fragment.
5. Permutative rules obey a documented term order. A grounded contextual
   instance may have a different justified orientation, but this is
   derived from its support and rigidity rather than a theorem whitelist.
6. Context simplification does not let a fact prove itself or erase its
   only useful content before dependents can read it. Track support and
   context generations through the mutual fixpoint.
7. Extensionality is an inference at a documented goal boundary. Do not
   expand every nested function equality, rewrite a substitutable
   hypothesis away, or add unsafe extensionality to a safe-only method.

### 9.2 Implement within the existing simplifier

Prototype an opt-in policy using existing traversal interfaces. If they
cannot express it, add the smallest reusable mode or hook to `simp`.
Keep the ordinary HOL4 simplifier's default behavior unchanged unless a
separate compatibility decision authorizes a broader change.

Reuse canonicalization, congruence, conditional rewriting and theorem
construction. Do not fork the simplifier into `src/auto`.

Maintain the distinction between membership and application in public
goals while providing a certified internal comparison/normalization view.
Build on existing `clasetNorm` and unifier support for this equivalence.
The public target and its reconstructed proof must agree exactly modulo
the existing permitted normalization conversions.

For larger definitional bridges, normalize a rule's view consistently
with its target vocabulary, retaining conditions and the identity of its
major premise. Do not simplify a rule using itself. Recheck the derived
rule's role and replay obligations after transport. Preserve the original
view when it has uses that the normalized view does not subsume.

### 9.3 Migrate and delete superseded policy

Replace one mechanism at a time. Compare old and new behavior on the
same independently written inputs, then remove each obsolete pass after
its contract is covered. A temporary compatibility adapter has a named
deletion condition; it must not become a permanent second normalizer.

Do not promise a unique normal form or termination for arbitrary user
rules. For the built-in fragment, state a decreasing measure or an
explicit cycle/budget policy. For user rewrite cycles, return a controlled
resource outcome with cleanup rather than hanging or claiming saturation.

Tests and acceptance:

- Local/local, local/ambient and ambient/ambient overlap cases.
- Conditional rules, recursive equations and weak conditional congruence.
- A rule beneath a parent rewrite; equivalent behavior under independently
  named declarations with the same role and priority.
- Permutations, nested binders, membership/application spellings, and
  applied/point-free equations within the supported conversion fragment.
- A rule whose abstraction head would otherwise be unfolded away.
- Safe negative cases and exact residuals where the method is not closing.
- Idempotence on the declared built-in normalization fragment.
- Finite failure/cutoff for an explicitly cyclic synthetic rule set.
- Public engine tests need no benchmark-local preprocessing to exercise
  the generalized mechanism.

## 10. Phase G5: give search a shared resource protocol

Depends on G3 and D3. The normalization consumer from G4 must participate;
G4 and G5 should agree on this interface before either is finalized.

Introduce invocation-owned operational accounting. Reuse existing meters
where appropriate, but do not confuse cumulative diagnostic counters with
the budget that admits new work.

Keep distinct dimensions for at least:

- Candidate examinations/unification attempts.
- Admitted rule applications or node expansions.
- Normalization/side-condition work.
- Existing semantic depth limits.

These units are not interchangeable. Document each backend's checkpoints
and counting policy. Reconstruction must also be cancellable; work-limit
handling must not report success before validation has finished.

Use internal outcomes equivalent to:

```text
Proved(proof)
Exhausted
Yielded(continuation, usage)
LimitReached(kind, usage)
```

Cancellation is propagated distinctly, using the established interrupt
mechanism rather than silently treating it as a failed tactic. Preserve
existing public tactic success/failure conventions through adapters while
making detailed resource outcomes available to engine composition.

Work:

1. Audit expensive inner loops, including lazy sequence forcing, safe
   saturation, rule conversion, unification and conditional simplification.
   Polling only at an outer node boundary is insufficient.
2. Thread the operational budget through those loops without introducing
   process-global mutable ownership. Nested solvers charge their parent
   invocation or an explicitly allocated sub-budget exactly once.
3. Define zero, finite, unbounded and invalid configuration values. Keep
   old APIs' meanings through adapters; reject invalid new configurations.
4. Bound cache lifetime and key caches by all relevant context, rule-set
   and substitution generations. Verify nested calls and interleaved
   explicit contexts do not share stale mutable state.
5. Integrate existing blast cooperative checkpoints instead of adding a
   competing polling channel. Preserve its trail cleanup guarantees.

Tests and acceptance:

- A broad shallow search and a narrow deep search charge different work
  correctly; neither evades the applicable limit.
- Duplicate candidate floods and recursive simplifier side conditions
  reach checkpoints inside one expansion.
- A nested arithmetic/order solver cannot reset or double-charge its
  parent's budget.
- User interrupts survive exception handlers; failures, yields and
  interrupts leave no bindings, declarations or stale context behind.
- Raising a public examination budget can reach a formerly clipped
  candidate. Hidden fixed sublimits are removed or explicitly exposed.

## 11. Phase G6: replace FORCE's fixed turns with explicit scheduling

Depends on G5 and D4. Primary files: `classical/clasetSearch`,
`classical/classicalLib`, `blast/blastSearch`, `blast/tableauLib` and
`clasimp/clasimpLib`.

Work:

1. Factor search state from execution. Classical frontier state includes
   pending alternatives, visited-state information, substitutions and
   reconstruction state; resumption must preserve all of them.
2. Give each selected engine a bounded work slice and retain its cursor
   when it yields. Use a deterministic fair schedule, with configurable
   initial slices and a documented growth policy.
3. Account for priority and phase boundaries. A scheduling change must not
   turn safe methods into unsafe search or make a configured depth bound
   disappear.
4. Handle blast's mutable trails explicitly. A resumable tableau must own
   or save all state needed at a yield; another engine must never observe
   live temporary assignments. Preserve backtracking after a candidate
   proof fails reconstruction.
5. If an adapter must restart a depth stage, report and charge repeated
   work. Do not claim full frontier resumption until the implementation
   provides it. A documented restart adapter is an intermediate milestone.
6. Replace `first_best_turn = 500` as an embedded policy with the public
   configuration/default. A measured default is acceptable once it is a
   configurable schedule parameter, not an implicit boundary of ability.

Tests:

- Synthetic workloads where each engine is the only one that can finish.
- An engine that keeps yielding while another finishes quickly.
- All engines exhaust, and all engines reach a configured limit.
- Many small resumes versus one larger slice preserve completed work and
  proof validity on deterministic finite examples.
- Cancellation after partial progress and failed proof reconstruction.
- Test scheduling with controlled work-producing test engines as well as
  real theorem goals; do not make fairness a flaky wall-clock assertion.

Acceptance: every enabled engine receives work while budget remains,
subject to its declared phase/depth policy, and no engine monopolizes an
invocation merely by doing expensive work within one expansion.

## 12. Phase G7: align seeds and extension points with the contract

Depends on G2 and G4. Primary files: `seeds/*AutoSeedScript.sml`,
`seeds/seedAudit`, `seeds/selftest.sml`, seed theory tests and relevant
consumer documentation.

Work:

1. Audit declarations by role: structural normalization, contextual
   simplification, safe decomposition, unsafe search and bridge rules.
   Record the intended representation and why the role is appropriate.
2. Check whether blanket unfoldings, especially `INJ_DEF_AUTO`, destroy
   heads needed by user-supplied rules. Evaluate both preserving the head
   with specific general laws and certified rule transport under G4.
   Do not remove the unfolding until its legitimate uses have replacements.
3. Keep general MAP/CONS quantifier laws, order-component schemas and
   similar rules when they have a clear reusable role. Their discovery
   from one example is not a reason to remove them.
4. Check duplicate contributions against TypeBase and existing fragments.
   Test declaration retraction, aliases, reloads and diamond imports.
5. Keep safe-rule preservation checking. Add normalization interaction
   tests rather than claiming the safety audit proves rewrite termination
   or heuristic completeness.
6. Exercise an independently defined datatype and relation through the
   extension interfaces. For arithmetic, test renamed/independent carrier
   declarations through existing theorem kits rather than recognizing
   built-in constant names in generic code.

Acceptance: seed behavior follows the normalization and consumer
contracts, safe declarations remain audited, and user-defined vocabulary
can exercise the same mechanisms without changes to engine dispatch.

## 13. Phase G8: integration, evidence and removal of transitional code

Dependencies: all preceding acceptance criteria.

Create a compact generalization test matrix using deterministic,
kernel-provable families. Keep tests in the relevant engine selftests;
share helpers only where that removes real duplication and respects
dependency layering.

| Transformation or scenario | Required observation |
|---|---|
| Rename quantified variables into and away from goal names | Same semantic fact views and proof behavior |
| Rename schematic type variables or instantiate another carrier | Same supported inference, fixed support preserved |
| Rename user predicates and declarations with unchanged priorities | No theorem-name-dependent dispatch |
| Permute assumptions and add redundant consequences | Closure on finite adequately funded cases; honest cutoff otherwise |
| Expose a new term through rewriting or another rule | Schematic fact remains usable at that application site |
| Move between supported membership/application representations | Certified normalization and successful reconstruction |
| Combine overlapping, conditional and recursive rules | Contractual traversal; controlled cycles and limits |
| Reuse a tactic under two explicit contexts | No stale declarations, facts or cached decisions |
| Interrupt or fail during a nested solver or replay | Cleanup and correct exception/outcome propagation |

Use a small prespecified cross-product of these transformations. Do not
select only variants the new implementation happens to solve. Minimize
counterexamples while retaining the violated invariant. Do not require
identical heuristic costs where only semantic eligibility is invariant.

For each substantive mechanism:

1. Record the failing-first result and positive controls.
2. Run the corrected test family and the affected existing suites.
3. Ablate the mechanism at its shared definition behind a temporary
   `ABLATION` marker and confirm the designated tests fail for the stated
   reason. Exercise the public caller path as well as internal helpers.
4. Restore it, remove the marker, search for leftovers and rerun green.
5. Record failures elsewhere; do not disable neighboring assertions to
   manufacture clean ablation evidence.

An old test that still passes with its mechanism removed is insufficient
evidence. Replace or supplement it with an independent consequence that
actually distinguishes the behavior.

Remove obsolete routing, normalization and restart compatibility paths
once their replacement is validated. Update signatures, user-facing tactic
documentation and persistent-attribute documentation in the same phase.
Committed documentation must contain the contracts inline; it must not
refer readers to ignored `.agent-files/` evidence.

## 14. Build, regression and commit discipline

This plan edits no engine code. At implementation time, record the actual
starting revision and any divergence from the reviewed baseline. Follow
the repository branching rule: new branches start from `origin/develop`.
If the feature is not there, explicitly integrate its required prerequisite
commits; do not silently substitute an arbitrary local branch point.

For each affected engine directory, build the executable explicitly:

```sh
Holmake selftest.exe
./selftest.exe
```

The engine Holmakefiles pin their required heap. Bare `Holmake` in
`classical`, `blast`, `clasimp` or `aesop` is not evidence that changed
compiled sources or tests were checked. Run relevant `theory_tests`
whenever persistence or declaration behavior changes.

The normal integration gate is:

```sh
bin/build -t --seq=tools/sequences/upto-auto
```

After changes outside `src/auto`, and before final handoff:

```sh
bin/build -F -t
```

Use `-F` explicitly: bare build can reuse a previous partial sequence.
Run the exhaustive existing downstream suite for changes to public tactic
behavior. Its result is a regression observation, not a generalization
target. Keep necessary ledger updates separate from engine commits; never
weaken a statement, pin or detector to accommodate an engine change.

Suggested commit units:

1. G1 hygiene fix and its failing-first regression evidence.
2. G2 consumer-contract correction for E2 and public-method tests.
3. G3 duplicate filtering, explicit cutoff and continuation integration.
4. G2 shared fact representation, one consumer migration per reviewable
   commit, then deletion of the obsolete routing implementation.
5. G4 normalization contract/support, then one pass migration at a time.
6. G5 resource protocol and backend integrations.
7. G6 scheduler and resumable backend integrations.
8. G7 seed-policy changes with independent justification and tests.
9. G8 final compatibility cleanup, documentation and complete gates.

Land small bug fixes before the broad redesign. Do not make E1, E2 or E3
wait for a new scheduler or simplifier. Do not mix unrelated refactoring
into their correctness commits. Respect no-tabs/no-trailing-whitespace
style and prefer lines under 80 columns.

## 15. Completion criteria

The work is complete only when:

- E1, E2 and E3 are fixed through their real engine entry points and
  covered by invariant-based test families.
- Schematic fact handling has a shared representation and consumer
  contract; it no longer depends on incidental binder names or an eager
  initial-goal-only approximation as its sole route.
- Safe consumers retain supplied information without performing unsafe
  reasoning, and search avoids duplicate views without losing uses.
- Candidate cutoff, search exhaustion and cancellation are distinct.
  Public operational budgets reach expensive inner loops.
- Automation has a documented normalization contract, with superseded
  passes removed and rule/goal representations connected by proofs.
- FORCE's scheduling is explicit and configurable, with fair bounded
  turns and the declared resumption behavior actually implemented.
- Seeds and independently defined user vocabulary work through the same
  extension mechanisms, with safety and persistence checks intact.
- Existing API/declaration behavior is preserved outside the intended
  fixes, or a specific compatibility change has been documented and
  approved. No unresolved regression is hidden by test edits.
- Mechanism-sensitive ablations, affected suites, the integration gate
  and the full build pass, with no temporary markers or stubs remaining.

If a later phase exposes a new architectural obstacle, record the exact
unsupported behavior and revise that phase explicitly. Earlier fixes can
be delivered independently, but a list of passing examples or an improved
corpus score is not grounds to mark the whole generalization complete.
