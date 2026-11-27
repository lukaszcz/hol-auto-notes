# Review of PLAN_parity_1.md

Reviewed 2026-09-22 at HEAD `6099df52d`. No production sources changed.

Verdict: substantial progress, but the plan is not satisfactorily complete.
The engine work contains general mechanisms, while the measurement pipeline
still has enforcement gaps, lost argument semantics and citation-specific
policies. The reported 1009/1070 is a visible-corpus result, not evidence that
the acceptance contract or generalization requirement has been met.

## 1. High: the semantic recognition detector does not govern measurement

`src/auto/benchmarks/benchLib.sml:625` (`permitted_for`), `:721`
(`simpset_analogues`), `:750` (`clean_simpset`) and `:789`
(`prepare_goal`) use `theorem_is_goal`, the syntactic filter.
`benchGuards.recognition_route` supplies the stronger semantic test, but the
whole-corpus semantic sweep is a separate `guards.exe` command. The ordinary
selftest checks synthetic detector cases and syntactic corpus circularity,
not semantic A1 across the corpus. This falls short of A1 and B4.

Reproduced with a synthetic theorem obtained by adding the premise `T` to
`LENGTH_REVERSE`: semantic A1 recognizes it, but `permitted_for` permits it.
The existing selftest itself records this distinction at `selftest.sml:1328`.
A further probe passes that theorem through `prepare_goal` and `run_goal`
as an Auto rewrite argument; the ordinary measurement accepts and solves it.

The syntactic filter also has false positives. The actual valid theorem
`arithmeticTheory.LESS_IMP_LESS_OR_EQ` is classified as the false goal
`!x y:num. y < x ==> x <= y`. At `benchLib.sml:563`, premises are matched
independently of the conclusion, so incompatible variable renamings are
accepted. This is a measurement/exclusion bug, not kernel unsoundness.

Improve: share one detector implementation between validation, exclusions
and measurement; retain a single consistent substitution across a theorem's
premises and conclusion; require proof-producing confirmation of recognition.
Cache semantic decisions to make this affordable. Add regression tests for
both the wrapped theorem and inconsistent premise-variable matching.
Detector changes remain subject to the plan's owner-signoff requirement.

## 2. High: benchmark facts bypass the D-54 engine change

`benchLib.sml:867` discards `FactAdd` when producing clasimp arguments;
`:917` does the same for blast, and the classical route also omits facts.
`with_facts` at `:991` instead calls `INSERT_FACTS_TAC` directly before the
tactic. `clasetLib.sml:1550` performs the new implication-to-destruction-rule
routing only on facts supplied to the engine's invocation processor.
Consequently ordinary benchmark `using ...` facts never reach that routing.

This invalidates interpreting an unchanged six-family solved set as a test
of D-54's integration or its effect on callers of the recipe pipeline.
It also provides another concrete explanation to investigate before declaring
`list_L6138`'s engine work finished. I have not established that routing the
facts correctly would solve that benchmark goal.

Improve: make the recipe compiler pass facts through the public invocation
path, exactly once. Add an integration regression that goes from parsed
`using ... by fastforce` through the compiled recipe and observes the new
behavior; the existing direct engine regression is insufficient for wiring.

## 3. High: B1/B2 implement citation-string cases, not general attributes

`benchRecipe` reads an attribute as opaque bracketed text. `benchNames`
looks up the whole citation by exact string (`benchNames.sml:1123`), including
attributes and argument spellings. Some cases have hand-written bindings,
including a dependency on the translator's `v_<name>0` variable convention.
Others silently return the general theorem without applying the attribute.

Concrete example: both `image_eqI` and
`image_eqI[where ?x = "u - {a}" for u]` map to the same unchanged
`pred_set$IMAGE_IN` theorem (`benchNames.sml:924`). The plan's own D-51
record says the missing witness is load-bearing for `Pow_insert` and
`Pow_Compl`. This is an incomplete method translation, not an engine limit.
The required semicolon composition is also rejected by the scanner;
`by (simp; blast)` fails with `Unparseable`.

Improve: parse citations into base name plus a typed attribute AST; resolve
the base theorem once; implement generic symmetry, resolution and
instantiation with explicit source/HOL variable correspondence. Unsupported
attributes should be an explicit translation gap, never an accepted citation
whose relevant effect is discarded. Test equivalent spacing, variable
renaming and novel instances of already supported attributes.

## 4. Medium/high: the proof adapter still supplies benchmark-only strength

`benchLib.sml:1005` implements restricted predicate abstraction; `:1058`
constructs least-fixed-point witnesses; `:1296` onwards implements a large
blast preprocessor, direct acceptance of supplied rules, normalization of
rules/facts and choice steps. These are proof procedures, beyond selecting
an engine and translating its arguments. Ordinary public tactic users do
not receive this whole pipeline.

These mechanisms are expressed as general shapes, and I found no runtime
branches keyed by corpus identifiers in the engine directories. Nevertheless,
this is not the plan's promise that gap-closing strength resides in reusable
engines/seeds. It also creates divergent behavior: D-51's substitutable
set-equation safeguard applies to the blast adapter but not the auto adapter;
`set_L1847` remains a documented casualty of the latter.

Improve: put generic proof search/normalization in shared public components,
leave representation conversion explicitly identified in the adapter, and
measure both layers when attributing gains. Test the public API and the
recipe route on the same synthetic inputs.

## 5. Medium: rewrite traversal has a one-citation whitelist

`benchNames.sml:1149` sets `normalised_subjects = ["set_zip"]`.
The low-priority rewrite facility is reusable, but selecting it by this exact
citation name encodes the observed example rather than the documented
rule-shape/traversal property. Renaming an equivalent rule or adding an
attribute does not inherit the policy.

Improve: make traversal policy part of the general simplifier contract or
an explicit reusable rule attribute, with tests using independently named
rules and the same nesting/overlap shape. Avoid growing the whitelist as
more examples arrive.

## 6. High: the detector acceptance claims do not hold on the current corpus

A fresh all-family A2/A4/A5 sweep, with only A1 and A3 skipped, reports:

| Detector | Findings |
|---|---:|
| A2 | 639 entries |
| A4 | 25 entries |
| A5 | 7 legacy aliases |

The generated sweep exits successfully despite these findings. Many A2
findings are ambient declarations, so these counts are not counts of
illegitimate proofs. They show that the current ambient representation and
the original provenance detector no longer agree, and that B's promised
zero-violation acceptance condition is not enforced. A5 still audits the
legacy `benchExplicit` table; it does not establish that live recipes use
those seven aliases.

A3 likewise exists as a reporting sweep rather than a normal measurement
gate. A fresh sweep of all 353 Sets entries reports 108 solved search-method
goals with zero work, and exits successfully. Moreover `AMBIENT_METIS_TAC` delegates to METIS without updating the
shared meter (`clasimpLib.sml:2171`). A synthetic successful METIS proof
reports all-zero work. Therefore the report's interpretation of zero work
as rewriting is not reliable for every backend.

Improve: represent provenance explicitly (source citation, definition,
audited ambient declaration), validate it at derivation time and gate the
current corpus using the actual execution data. Expose METIS work or report
it as unavailable rather than zero. Distinguish legitimate simplifier-only
`auto` proofs from recognition: artificial search just to meet A3's floor
would defeat the purpose. Any change to that acceptance rule needs an
explicit owner decision.

## 7. Medium: completion and ablation evidence still have known gaps

The current `benchLibraryShortfalls.sml:97` class is literally "over budget
with no residual". Its note reports work counts and refutes one hypothesis;
it does not name the remaining root cause. That falls short of section 1.2,
and D-54's disconnected recipe path makes declaring this exhausted especially
premature.

The D-51 record explicitly says the `carried` normalization mechanism's old
regression stays green when that mechanism is removed. The record also
acknowledges a vacuous D-23 test. Those are valuable honest disclosures,
but not completion of the plan's ablation discipline.

B5 also called for deleting rejected translation lemmas. The original
`source_subset_image_witness_iff`, `source_finite_bounded_lookup_graph`,
`source_predicate_set_witness` and `source_powerset_extensional` remain in
`parityTranslationScript.sml`. Their presence alone does not show they are
supplied to current recipes; it means the requested cleanup is incomplete.

Improve: repair mechanism-sensitive regression tests, repeat the ablations
through the actual recipe pipeline, and distinguish an observed timeout
from an identified cause. Remove or quarantine obsolete translation support
after checking dependencies.

## What is satisfactory

- Authored corpus entries use `source_goal`, without recipe/exclusion fields.
- A single resolver and derived exclusions replace the old per-goal lists.
- Unknown methods/names raise errors instead of silently falling back.
- Source-location/import-based ambient visibility is a principled refinement
  of a fixed theory context; it is not goal-ID tuning.
- There are real generic engine fixes: fact type instantiation, rule routing,
  metavariable handling, normalization and order-component declarations.
- The report states its scope and records 61 limitations and 2 unavailable
  translations instead of maintaining a solved-count quota.
- Root-cause records contain negative experiments and reversions as well as
  successes. No active ABLATION markers were found in SML/signature sources.

Overall, the main overfitting risk is in citation interpretation, traversal
selection and the separate benchmark proof adapter. The engine mechanisms
are substantially more general than those interfaces. No hidden corpus was
available or sought, and no new Isabelle goals were mined.

## Validation

Focused checks run as a separate `selftest.sml` with `testutils` and Holmake,
not by piping SML into `bin/hol`. Sources and output are retained beside this
report in `parity1_review_2026-09-22/`. The tests assert the observed defects,
so an OK means the defect was reproduced.

Production sources, detector thresholds and pins were left unchanged.

Completed checks (all commands exited 0):

- `Holmake selftest.exe guards.exe` in the benchmarks directory.
- `HOLSELFTESTLEVEL=1 ./selftest.exe`: routine benchmark selftest passed,
  including A6 pins. Its generated-report comparison is explicitly skipped
  at this level.
- Separate synthetic `selftest.sml`: eight checks reproduced the findings,
  including actual acceptance/solution of the recognized recipe.
- All-family A2/A4/A5 sweep: 639, 25, 7 findings respectively.
- Sets-only A3 sweep: 108 findings over 353 entries.

Sweep commands, run from `src/auto/benchmarks/`:

```sh
HOLGUARDSSKIP=A1,A3 HOLGUARDSOUT=/tmp/parity-review-provenance.md ./guards.exe
HOLGUARDSSKIP=A1,A2,A4,A5 HOLGUARDSFAMILY=Sets \
  HOLGUARDSOUT=/tmp/parity-review-work.md ./guards.exe
```

The full level-2 measurement, full distribution build, historical ablations
and whole-corpus semantic A1 sweep were not rerun. The 1009/1070 score is
quoted from the committed report, not independently regenerated here.
The review is not a certification of the withheld validation corpus.
