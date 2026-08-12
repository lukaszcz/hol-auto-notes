# Simplify plan — architectural findings from the `/simplify` pass over `develop...HEAD`

Date: 2026-08-10.  Branch: `isabelle-tactics`.  Parent plan: `PLAN.md`
(record D73–D76 in §2).

The `/simplify` pass ran four review angles (reuse, simplification,
efficiency, altitude) over the whole branch diff against `develop`
(273 files, ~58 000 added lines).  It applied five mechanical cleanups
directly (§1) and deferred every architectural item for owner
decision.  D73–D76 were taken one-by-one on 2026-08-10 (§0.1); §0.2
settles the items that are not owner-level.

**Scope rule for this plan.**  Changes are confined to `src/auto/` and
`src/simp/`.  Findings outside those two trees are written up as bug
notes under `$PROJ_DIR/notes/` (§10) instead of being fixed here, per
the standing rule that upstream defects become notes rather than
branch fixes.

All `src/…:line` references were verified on 2026-08-10 against the
tree *after* the §1 fixes landed, so they do not match line numbers
quoted in the review output.

---

## 0. Decisions

### 0.1 Owner decisions taken 2026-08-10 (record in `PLAN.md` §2)

| # | Decision |
|---|---|
| **D73** | **The checkpoint forks are merged into one implementation with a threaded `checkpoint`, gated on the corpora.**  `clasetRules.canonical_form_of_with` (`clasetRules.sml:164–411`) is a checkpoint-instrumented clone of `clasetRules.sml:22–159`, and additionally re-implements `Term.free_vars`/`free_varsl`, `Drule.SPECL`, `Thm.GENL`, `boolSyntax.strip_forall`/`strip_imp_only` and `Lib.op_mem`.  The same shape recurs in `clasetNet.follow_m`/`edge_m`/`query_label_m` (`clasetNet.sml:128–216`) against `clasetNet.sml:57–126`, in `clasetLib.free_var_set_with` (a third free-variable walk), and in ~25 polled list recursions across `blastRule.sml`.  The fork exists so the plain path stays callback-free (`blastTerm.sml:269`, `clasetNet.sig:11–13`).  That guarantee is already void where it matters most: `clasetRules.canonical_form_of` and `clasetNet.unify` route through the `_with` versions with `fn () => ()`.  Each merge lands with the strength corpora and time budgets re-run; a merge that moves either the solved count or a budget is reverted and the fork kept with an agreement test instead.  Rejected: merging unconditionally (takes a hot-path cost on the tableau prover unmeasured); keeping the forks with property tests asserting plain/measured agreement (catches drift instead of preventing it, and leaves two definitions of the claset's indexing key — the value `clasetLib.indexed_brl` and `insert_aesop_decl` key the nets on).  **Consequence, accepted**: the no-op-callback cost is paid wherever the corpora do not object, and the measurement is per-merge rather than one global verdict. |
| **D74** | **Structural identities replace their string encodings, `blastTerm` included.**  Three sites: `clasetReplay.sml:344` guards "would instantiate a rigid variable" by comparing `parameters : string list` by name only, while the producer discards the terms at `clasetStep.sml:703,722,726` and `:1170` even though `clasetGoal.cgoal` carries `params : term list`; `clasetNet.sml:24–38,48–60` keeps free variables and constants in one `Cnst` label separated by `"c:"`/`"v:"` prefixes, allocating a prefixed string per node per query; `blastTerm.sml:21–28` and `blastRule.sml:141–149,697–709` encode constants and type operators as `"Thy$Name"` and re-parse them by substring search, with the goal marker and falsity witness as reserved-name `Const` nodes.  All three become datatype structure: `params` stays `term list`, `clasetNet` gains distinct labels, and `blastTerm` gains `Const of kernelname`, `Fvar`, `Goal`, `False` constructors.  Rejected: the narrow half only (leaves the tableau prover's soundness resting on `"$"` never appearing in a theory name, stated nowhere, plus two `raise Fail` paths — "bad type encoding", "pseudo-constant in net query" — that exist only because the encoding is unstructured); leave-and-document (the name-only parameter guard keeps admitting a same-named variable of unrelated type, and the eigenvariable-freshness filter at `clasetStep.sml:703–705` keeps misclassifying a shadowed same-named parameter).  **Consequence, accepted**: `blastTerm`'s core term datatype changes, so every module matching on it is touched, and `blastRule.sml:487–496` (which spells the same magic-string test three times in one function) is rewritten. |
| **D75** | **All five branch-new `Cond_rewr` names are withdrawn; the public surface returns to `develop`'s.**  `Cond_rewr.stack_limit` is pre-existing on `develop` and has external callers — `examples/arm/v7/arm_stepLib.sml:1248,1253`, `examples/logic/ltl/generalHelpersScript.sml:967`, `examples/logic/ltl/concrwaa2gbaScript.sml:11`, and `help/Docfiles/bossLib.SIMP_CONV.smd:54` — so it is untouched.  On `develop` there is no `term_ord` ref and no override machinery: `ac_term_ord` is a plain function called directly.  This branch added `term_ord`, `stack_limit_override`, `term_ord_override`, `cur_stack_limit`, `cur_term_ord`, and no consumer of any of them exists outside `src/simp` — only `Traverse.sml:389–390` and eight `src/simp/src/selftest.sml` assertions that read the knobs directly.  The simpset-scoped depth and ordering move onto the reducer/traversal record `Traverse` already threads, and the five names are deleted.  Rejected: keeping `term_ord` as a user-level ref beside `stack_limit` (a new user-facing knob nothing sets, and `develop` had none); leaving the design as-is (documented and working, but a `subgoaler`/`ssolver` that captures a conv and runs it outside the traversal's dynamic extent silently reads the wrong depth and ordering, and the "always bind, even to `NONE`" dance exists only to stop nested traversals inheriting).  **Consequence, accepted**: the eight selftest assertions are rewritten to observe behaviour — that a configured depth actually stops the side-condition search, that a configured ordering actually blocks a permutative rewrite — which the project's own testing rule ("test specified behavior, not internals") already required. |
| **D76** | **Unused exports are cut by plan evidence, not by module.**  Of the ~25 signature entries with no caller anywhere in the tree (selftests included), three tiers.  **Tier A, kept**: `NTactical.NFIRST`/`nEVERY`, specified in the planned `NTactical` signature at `PLAN_phase_0.md:112–113` as part of a complete Isabelle-`Seq` tactical algebra; and `clasetStep.instp_step`/`dup_step`, named at `PLAN_phase_1_2.md:406–407` as the port of the `classical.ML:633–645,708–709` step family over the safe0/safep/unsafe/dup parts — the family is the unit of the port.  **Tier B, removed** (named in a plan, but the mechanism was superseded): `clasetRules.has_decls`; `clasetReplay.open_goals`; `blastTerm.unifyMeasured`; `clasetGoal.set_goals`.  **Tier C, removed** (no plan justification): `clasetStep.target_of`, `clasetGoal.empty_binding_marks`/`cgoal_size`, `clasetReplay.blast_hyp_subst_action`, `clasetLib.add_dests`, `clasetRules.rule_premises`/`rule_conclusion`, `blastSearch.searchTerms`, `blastTerm.ins_term`, and the signature-only entries on `blastTerm`/`aesopTree`/`aesopRule`.  Rejected: trimming everything with no caller (deletes the Tier-A port correspondence and the tactical algebra); keeping everything (leaves scaffolding whose removal also deletes reachable-but-dead code); splitting by module (`NTactical` and `clasetStep` would land on the wrong side).  **Consequence, accepted**: `PLAN_efficiency_phase_0.md:304` must be corrected — it argues repeated TypeBase sweeps are idempotent *because* `add_tyinfo_rule` "tests `has_decls`", which it does not; `clasetLib.sml:693` uses `List.exists same_class (get_decls decls th)`, a kind-and-safety-aware refinement that is strictly stronger.  The argument is sound, the citation is stale. |

### 0.2 Decided in this plan (not owner-level)

- **M8 runs last.**  Every earlier milestone changes what is reachable
  — D73's merges delete one of each fork pair, D74 strands the
  magic-string helpers, M5 collapses four front-end pipelines — so the
  dead-export sweep is re-derived after them rather than from today's
  list.  The D76 tiers fix *policy*, not the membership list.
- **D73 precedes D74 in `blast`.**  Merging the polled combinators
  first reduces the number of copies the datatype restructure must
  rewrite; doing it the other way round restructures code that is
  about to be deleted.
- **`searchHeap` replaces `astar_insert`, `BEST_FIRST` and `ASTAR`
  share one skeleton.**  `clasetSearch.sml:383–397` hand-rolls an
  ordered-list priority queue with O(n) insertion while
  `searchHeap` — already this file's `BEST_FIRST` frontier at
  `clasetSearch.sml:340,354,360,376`, wrapping `mlibHeap` — sits 30
  lines above.  The extra behaviour is a dedup that fires only against
  a single equal-cost neighbour at the insertion point, which is
  near-arbitrary; it is dropped, not reproduced.  Folded into M8 (§9.5).
- **The `seq` materialiser is shared, not written twice.**
  `clasetSearch.list_of` and `aesopSearch.drain` are byte-identical
  four-line functions in two subtrees and `seq.sig` has no full
  materialiser.  One of them moves to the lowest common module rather
  than a third copy appearing.
- **Minor reuse items are folded into whichever milestone touches
  their file**, not scheduled separately: `linarithCorpus.outside` →
  `Lib.set_diff`; `linarithSolve.split` → `Lib.split_after`;
  `blastTerm.const_name` → `KernelSig.name_toString` (which the branch
  already uses at `linarithData.sml:365`); `clasetReplay.eta_atom_conv`
  → `Conv.QCONV (Conv.REPEATC Drule.ETA_CONV)`, the idiom
  `clasetNorm.sml:12` already uses; `clasetStep.eta_forall_bound` →
  `Option.map #1` of `clasetReplay.eta_forall_predicate`.
- **`simpLib`'s strategy API is not trimmed.**  `set_subgoaler`,
  `add_looper`/`set_looper`/`del_looper`, `looper_ss`,
  `add_safe_solver`, `safe_solver_ss`, `remove_solver`, `set_term_ord`,
  `clear_rules` and `congproc_ss` have no consumer outside `simpLib`
  and its selftest, but each has a `help/Docfiles/simpLib.*.smd` entry
  added by this branch.  Documented API is API.  Only `clear_rules`'
  implementation changes (M7).

---

## 1. Already applied by the `/simplify` pass (context, no work here)

Landed on 2026-08-10, all selftests green: four verbatim
re-implementations of `blastTerm`'s own exported de Bruijn primitives
removed; `clasetLib.fresh_outer_vars` folded into
`clasetRules.fresh_forall_vars`; `same_meta`/`same_tymeta`
consolidated from three copies into `clasetMeta`;
`clasetSearch`'s hand-rolled list utilities replaced with
`Lib.op_mem`/`op_insert`/`partition` and `List.tabulate`;
`clasetStep.settle_rule` extracted from the verbatim-duplicated
rule-settling block in `try_rule` and the forward `build`.
Net −172/+83 lines.

---

## 2. M1 — Merge the checkpoint forks (D73)

Sequenced first: it deletes code every later milestone would otherwise
have to edit twice.

1. **`clasetRules`.**  Thread `checkpoint : unit -> unit` through
   `has_canonical_premises`, `is_canonical`/`is_canonical_elim`/
   `is_canonical_forward`, `curry_conj_premises`,
   `curry_init_conj_premises`, `canonical_rule`, `canonical_elim_rule`,
   `canonical_forward_rule` and `form_of`; delete
   `canonical_form_of_with` (`clasetRules.sml:164–411`) and its private
   `free_vars`/`free_varsl`/`specl`/`genl`/`strip_foralls`/
   `strip_imps`/`member`/`union`.  `canonical_form_of` becomes the
   no-op-checkpoint instantiation.
2. **Collapse the three currying copies** while the file is open:
   `clasetRules.sml:41–146` writes one spine-currying algorithm three
   times, differing only in which premise is exempt (none for
   Intro/Norm, the first for Elim/Dest, the last for Forward).  One
   `curry_spine {exempt}` driving a single `canonical_rule_of`.
   `Forward` and `Norm` are new on this branch and each required a
   fresh triple; a fourth rulekind should not.
3. **`clasetNet`.**  Same treatment for `follow`/`edge`/`query_label`
   against `follow_m`/`edge_m`/`query_label_m`; correct
   `clasetNet.sig:11–13`, whose "ordinary queries do not pay for a
   callback" claim does not survive.
4. **`clasetLib.free_var_set_with`** becomes `Term.FVL [tm]
   Term.empty_tmset` at the two call sites
   (`clasetLib.sml:462,469`) — the idiom `clasetLib.sml:926` already
   uses — unless the corpora object to losing per-node polling inside
   free-variable collection, in which case it keeps a threaded
   checkpoint but stops being a third hand-written walk.
5. **`blast`.**  Add `{map,app,exists,find,append,partition,
   mapPartial}Measured` plus `wkNormMeasured` to `blastTerm` (the
   common ancestor of `blastRule` and `blastSearch`) and route
   `blastRule`'s ~25 polled recursions and `blastSearch.appendMeasured`
   through them.  Delete `blastSearch.sml:662`'s now-false comment
   about why the local copies exist.
6. **Remove the 11 identity aliases** of a `*With` body
   (`blastSearch.sml:226,249,444,465,477`; `blastRule.sml:329,352,467,
   567,634,1044`) by renaming `fooWith` to `fooMeasured`.

**Gate.**  Per merge: `src/auto` selftests plus the strength corpora
and their time budgets.  Revert-and-fork-with-agreement-test on any
regression, recording which merge regressed.

---

## 3. M2 — Structural identities replace string encodings (D74)

1. **`params` stays terms.**  `clasetGoal.cgoal` already carries
   `params : term list`; stop projecting to names at
   `clasetStep.sml:703,722,726,1170` and change `clasetReplay`'s
   `parameters` field to `term list`.  The rigid-variable guard at
   `clasetReplay.sml:344` and the eigenvariable-freshness filter at
   `clasetStep.sml:703–705` then compare terms.
2. **`clasetNet` labels.**  Replace the single `Cnst` label carrying
   `"c:"`/`"v:"`-prefixed strings with distinct constructors; the
   per-node prefixed-string allocation and full-string comparison go
   with it.  `clasetNet`'s divergence from `Ho_Net` is deliberate and
   stays — `Ho_Net`'s labels fold arity into the constructor, so it
   cannot express `skip_one_m`, which the `unify` direction needs.
3. **`blastTerm` constructors.**  `Const of kernelname`, plus `Fvar`,
   `Goal` and `False` in place of reserved-name `Const` nodes.  Removes
   the `"Thy$Name"` encoding, its substring re-parse, the two
   `raise Fail` paths, and the unstated "`$` never appears in a theory
   name" assumption.  `blastRule.sml:487–496` collapses.
4. **Regression tests** for the two guards that were imprecise: a rule
   variable named `x` of unrelated type must now fail the rigid-variable
   guard, and a shadowed same-named parameter must not be taken as
   fresh.

---

## 4. M3 — `Cond_rewr` configuration becomes traversal data (D75)

1. Move the simpset-scoped depth and permutative ordering onto the
   record `Traverse` hands each reducer at apply time — the same record
   carrying `stack`, which is what `cur_stack_limit ()` is compared
   against at `Cond_rewr.sml:171`.
2. Delete `term_ord`, `stack_limit_override`, `term_ord_override`,
   `cur_stack_limit`, `cur_term_ord` and `Traverse.with_dynamic_flags`
   (`Traverse.sml:386–390`).  `stack_limit` and `ac_term_ord` keep
   their `develop` signatures and semantics.
3. Rewrite the eight `src/simp/src/selftest.sml` assertions
   (`714–715`, `736`, `832–833`, `854–855`, `1006`, `1038–1039`) to
   observe behaviour rather than read the knobs, and keep a nested
   traversal case: an inner traversal whose simpset configures nothing
   must see the user-level default, not the outer traversal's setting.
4. Update `src/simp/src/notes.md:190–208`, which documents the
   withdrawn design.

---

## 5. M4 — Front-end and invocation layer (altitude §4)

The per-invocation pipeline — classify args, extend the simpset, build
iff declarations, fold into the claset, `process_claset_tags`,
`INSERT_FACTS_TAC` — is written out statement-for-statement in
`clasimpLib.sml:363–398` and `aesopLib.sml:166–205`, with degenerate
copies at `classicalLib.sml:258–267` and `tableauLib.sml:23–31,217`.

1. `clasetLib.with_invocation_args {iff_prefix, extra_markers} body`,
   with the simpset half optional; `clasetLib` already owns every part.
2. `clasetGoal.child_count : node -> node -> int`.  The computation is
   written four times and has **already drifted**:
   `clasetSearch.sml:135` clamps with `Int.max (0, …)`,
   `classicalLib.sml:51` and `blastReconstruct.sml:59` do not.
3. One exported `clasetReplay.trace`, in the thunked form.  The guard
   is written four times (`clasetStep.sml:25–28`,
   `clasetSearch.sml:49–53`, `clasetReplay.sml:1114–1118`,
   `classicalLib.sml:125–131`) and only one is lazy in its message.
4. Safe saturation is written three times
   (`clasetStep.safe_saturate_node`, `classicalLib.sml:59,166`) —
   one implementation.
5. `classicalLib.sml:241–256`'s 16 lines of `val CS_X_TAC = x_tac`
   aliases disappear by naming the definitions `CS_*`.
   `clasimpLib.sml:435–532`'s twelve wrappers over three shapes reduce
   to one `CS_of` plus a `simp_search` tuple.
6. Copy-support selection is implemented twice
   (`aesopTree.sml:399–430`, `aesopSearch.sml:692–741`) and the two
   **already disagree** — only the latter backtracks.  Reconcile
   deliberately, with a test pinning the chosen semantics.

---

## 6. M5 — Marker vocabulary, `src/auto` side (altitude §5)

`clasetLib.sml:1225–1234` (`theorem_markers`/`dest_rule_marker`) and
its second `(dest, name)` table below it, `aesopLib.sml:125–143` and
`linarithLib.sml:103–118` are four `(dest, payload)` tables with four
hand-rolled linear searches, two of them over the identical three
aesop markers.  Register each marker where it is constructed and export
one `marker_of : thm -> {name, spec, …} option` that the name-only
consumers project from.

The `src/marker` half — `markerLib.is_generic_simp_marker`
(`markerLib.sml:141–155`), whose own comment says "Owners of new such
markers must extend this predicate here" — is out of scope and becomes
a note (§10.2).  Until it gains a registration API, `src/auto` cannot
fully close this; a marker missed by that predicate is not rejected but
silently added to the claset as an ordinary rule.

---

## 7. M6 — `simpLib`: split identity, `Excl` namespaces, split policy

1. **Structured looper identity.**  `split_looper_name`
   (`simpLib.sml:640`) builds `"split " ^ nm` / `"split_asm " ^ nm`;
   `del_split` (`:648`) reconstructs both candidates; `splitter_looper`
   synthesises `"split.case " ^ full`; `process_tags0` (`:1376–1379`)
   then classifies by `String.isPrefix` on all three.  Give loopers a
   `kind` alongside the name, or hold split rules in their own
   `strategy_data` field that the one splitter looper reads, and
   dispatch on the kind.  Today a user looper named `"split …"` is
   silently swallowed by the split-exclusion path, and
   `Excl "split.case Foo"` for a nonexistent type is accepted with no
   diagnostic.
2. **`Excl` resolution.**  `exclude_rule` (`simpLib.sml:1385–1388`)
   runs `result -* [name]` and, on `HOL_ERR`, keeps the simpset
   unchanged if a looper or solver of that name exists — repurposing
   `munge_pat`'s "bad theory name" error as a "this is a strategy
   name" signal.  Replace with one resolution step over a combined
   registry that reports what it matched, so a genuine typo is
   diagnosed again and a rewrite and a looper sharing a name can be
   excluded independently.
3. **One split policy, one cache.**  `simpLib.sml:658–745`
   (`applied_arities`, `case_entry_cache` at `:704`, `case_types`) and
   `splitLib.sml:172–219` (`type_split_cache` at `:180`,
   `type_split_rules`) answer questions about the same `TypeBase` from
   two independently invalidated caches; the `simpLib` comment concedes
   its cache is written "in the manner of the datatype split cache in
   `splitLib`".  Add `splitLib.goal_split_rules : term list -> thm list`
   beside `type_split_rules`; `simpLib` keeps only the generic looper
   registration.  Document why the deliberate divergence from
   `TypeBase.is_case` stays: `TypeBasePure.is_case` delegates to
   `Pmatch.is_case`, which is stricter and far more expensive per
   subterm, while the new code admits any saturated application of a
   case constant.  That justification is currently unwritten.
4. **`clear_rules`** (`simpLib.sml:1171–1190`) replays the strategy by
   hand-enumerating seven `STRATEGY_EVENT`s, one per `strategy_data`
   field; a new field is silently dropped unless someone remembers the
   list.  One `SET_STRATEGY of strategy_data` event.
5. **`ssfrag` construction.**  Ten constructors (`simpLib.sml:224–283`)
   each spell out all nine `base_ssfrag` fields to set one; `name_ss`
   (`:216`) and `ssf_upd_rewrs` (`:172`) list all twelve.  Add
   `updfrag` (`makeUpdate12`) over `D empty_ssfrag` — the file already
   uses `FunctionalRecordUpdate` for `SS` (`:348`) and `strategy_data`
   (`:439`) — and delete `base_ssfrag`.  A thirteenth field then
   touches `updfrag` alone instead of ~15 sites.
6. **`process_tags0`** folds over `excludes` three times (`:1388`,
   `:1390`, `:1393`) plus two `List.filter`s of the same list; one fold
   applying rule-, looper- and solver-removal per name.
7. **`counted_pass`** (`simpLib.sml:1720–1755`) carries both `index`
   and `remaining` where `remaining + index = length asl` holds by
   construction; the termination test reads `#index state = n` with `n`
   captured, dropping the field from three sites.

---

## 8. M7 — `linarith` refusal identity, and the long tail

1. **`declined` stops matching on names and message prefixes.**
   `linarithLib.sml:85–100` classifies honest refusal versus engine
   fault by `(origin_structure, origin_function)` pairs plus
   `String.isPrefix search_failed message`.  `no_proof`
   (`linarithLib.sml:67`) is the single raise site under this
   structure's control, so a dedicated `exception Declined of string`
   is available.  Renaming `fwd_prove`, moving `no_proof` into a helper
   structure, or rewording the message currently turns an engine fault
   into "linear arithmetic found no proof" — a provable goal answered
   with a refusal and the diagnostic discarded.  Consumers at
   `linarithLib.sml:733,753,841`.
2. **`demult`** (`linarithDecomp.sml:116–190`) is 75 lines at ten
   levels of nesting, repeating `(SOME tm, multiplier)` four times as
   its give-up answer and recomputing `binary_parts` in both branches.
   Hoist the operator, add `give_up ()`, lift the option-juggling into
   named `rotate`/`rebuild` helpers.  This is the function most likely
   to be edited when a carrier gains an operator.
3. **Three-way copy-paste in the instances**: `nonneg`
   (`intLinarith.sml:71`, `realLinarith.sml:38`,
   `ratLinarith.sml:115`) and `dest_divmod` (`intLinarith.sml:49`,
   `linarithNum.sml:64`) become helpers in `linarithData`.

---

## 9. M8 — Record mechanics and unrepresentable states

1. **`blastSearch` worker tuples.**  `plainWorkers`
   (`blastSearch.sml:1006`) and `measuredWorkers` (`:1191`) are
   40-element positional tuples, destructured once at `:1261`, with
   slot correspondence maintained only by trailing `(* name *)`
   comments — swapping any two slots typechecks whenever the types
   match.  A record with the same field names keeps the stated
   invariant (`prv` closes over plain values, no field selection inside
   the recursion) while making misalignment a compile error.  The four
   `*Origin` slots become constants.
2. **`clasetLib.pending`** (`clasetLib.sml:536–539`) has three
   constructors that are all "a claset transformer";
   `replay_pending`'s three branches are textually identical apart from
   `apply_cdelta delta` / `batch_apply deltas` / `f`.  Nothing persists
   a `pending`, so keep only `Modify`.  `type cstate` (`:544`) admits
   the impossible `(…, true, _::_)`; every writer pairs `true` with
   `[]`, so `Ready | Pending of pending list` makes it unrepresentable.
3. **Whole-record rebuilds**: `aesopTree.sml:341,666,945,971` each
   re-list all 15 fields of `goal`; `clasetStep` rebuilds the
   nine-field `Direct` in full solely to replace `action`; `close_one_child`
   (`:1432`) writes two mirror-image branches differing only in an
   index.  `FunctionalRecordUpdate` or one `modify_*` taking overrides;
   `close_one_child` becomes `close_side index` tried at 0 then 1.
4. **`clasetStep` contradiction setup.**  `unifying_contradiction_in`
   (`:1635`) and `unifying_contradiction_results` (`:1689`) duplicate
   ~20 lines of metavariable allocation and unification.  The comment
   above `contradiction_direct` (`:1607`) says the shared closure was
   factored out precisely so the two cannot diverge; the setup half
   never got the same treatment.
5. **`searchHeap` replaces `astar_insert`** and `BEST_FIRST`/`ASTAR`
   share one `classify`/`next`/`start` skeleton (§0.2).
6. **`blastSearch.phase_statistics`** (`:946`) restates 12 of the 18
   fields of `statistics` (`:68`), each field name then appearing five
   times in the file; nest the record so a new counter is a one-line
   change.
7. **Re-derive the dead-export list** and apply the D76 tiers.  Runs
   last, per §0.2.

---

## 10. Out of scope — bug notes under `$PROJ_DIR/notes/`

Written up rather than fixed, per the scope rule.

1. **`notes/bug_computelib_reflexive_conv_divergence.md` — exists
   already** (status: open on `develop`).  Cross-referenced from
   `src/real/RealField.sml:449–489`, whose comment correctly
   generalises the hazard from the one operator where it was noticed to
   all sixteen real-rational entries but stops at the compset boundary.
   No action needed: the note is already current — it records that this
   branch guards every entry of `real_rat_compset`, notes that
   `RealArith.sml:528` is a pre-existing upstream single-operator guard
   of the same shape, and states that the branch deliberately does not
   attempt the mechanism fix.  The deeper fix — `reduce_cst` treating a
   no-op result
   as "done" rather than re-entering, so the ~150 other `add_conv` call
   sites across `src/` and `examples/` stop carrying the same hazard —
   stays an upstream matter.
2. **New: `markerLib` has no marker registry.**
   `markerLib.is_generic_simp_marker` (`markerLib.sml:141–155`) is a
   hand-maintained disjunction whose comment instructs owners of new
   markers to extend it there.  There is no enumeration or registration
   API, so every consumer restates the vocabulary; a marker missed by
   the predicate is silently added to the claset as an ordinary rule
   rather than rejected.  M6 fixes the four `src/auto` tables; the
   upstream half needs `genmktagged`/`genCong`/`mk_Req0` to register
   into one table.
3. **New: the attribute-value grammar is implemented twice.**
   `tools/parsing/HolLex:233` and
   `tools/parsing/HOLSourceParser.sml:333–352` both implement the
   widened attribute-value grammar this branch introduced, and now
   accept slightly different languages.  Compounded by the fact that
   `HolLex` is generated by configure, not by any Holmakefile rule, so
   a stale `bin/unquote` reports a mis-lex as a syntax error in the
   theorem rather than as a stale filter.
4. **New: `bin/build -t` cannot reach `src/auto`.**
   `tools/Holmake/tests/repl` `test5.out` fails on branch HEAD
   (reproduced with all working-tree changes stashed): the expected
   output lacks a `** Load path (see loadPath variable) now contains 2
   entries` banner the REPL now emits.  The test runs only under `-t`,
   so `bin/build -t --seq=tools/sequences/upto-auto` — the routine
   development gate named in `src/auto/CLAUDE.md` — aborts in the
   kernel sequence before reaching this layer.  Note the collateral
   hazard: `bin/build` cleans `sigobj` per entry, so an early abort
   leaves the tree unbuildable from `src/marker` onward until a full
   rebuild.

---

## 11. Verification

Per milestone: `Holmake` plus `./selftest.exe` in each changed
directory while editing.  Note that in `classical/`, `blast/`,
`clasimp/` and `aesop/` plain `Holmake` compiles nothing and exits 0
even on type errors, and that after a full `bin/build` the
`classical/selftest.exe` wrapper fails under `--holstate=hol.state0`;
`Holmake <dir>-selftest.log` is the reliable path there.

Per phase boundary: `bin/build -F -t`.  The `upto-auto` gate is
unavailable under `-t` until §10.4 is resolved; until then use
`bin/build --seq=tools/sequences/upto-auto` (no `-t`) for compilation
coverage plus the per-directory selftests for behaviour.

D73 additionally gates every merge on the strength corpora and their
time budgets (§2).  M2, M4.6 and M6 each land with the regression tests
named in their sections.

---

## 12. Appendix — efficiency findings, deferred

Not architectural, and out of this plan's scope, but recorded here so
they are not rediscovered.  Several share code paths with milestones
above and are cheaper after them.

- `simpLib.sml:1694` — the invocation rewrite net is rebuilt per
  assumption per fixpoint pass in `counted_psr`; the pointer-eq
  `traversal_cache` at `:1789–1804` already exists on the sibling path.
  `gs`/`gvs` and `clasimpLib.asm_full_simp` are both on it, so the cost
  is paid across the whole distribution build.
- `blastSearch.sml:1065` — `projectBranches` runs before `traceState`
  tests the trace level, so every search node deep-projects all open
  branches and discards the result; the `trace` accumulator is read
  only by the selftest yet pins a branch record per node.
- `aesopTree.sml:531` — `refresh` runs a global state fixpoint over all
  goals, rapps and clusters on every mutation, where the state
  equations are local and a parent-ward worklist suffices.
- `clasetUnify.sml:107–108` and `clasetMeta.sml:519,528,531` —
  `clasetMeta.norm` re-run per recursion node, and three times in
  `bind`, each allocating a fresh memo.
- `clasetStep.sml:626` — `clasetGoal.render` recomputed per candidate
  rule and per cascade alternative; the `rendering : term option ref`
  field at `clasetGoal.sml:26,360` already establishes the memo
  pattern.
- `clasetStep.sml:411` — the canonical form of a claset rule is
  re-derived by kernel inference on every application although
  `clasetLib.indexed_brl` computed and discarded it at net-insert time.
  **Cheapest after M1**, which single-sources that derivation.
- `clasetLib.sml:809` — the first `the_claset ()` in a session derives
  rules for every `TypeBase` datatype three times, twice discarded.
- `clasetGoal.sml:95,98` — `make_node` re-normalises the whole goal
  state for a size integer the depth-first drivers never read, and
  re-deduplicates a monotonically growing avoid list.
- `blastSearch.sml:1317–1318,1481,1537–1539` — rule sets acquired and
  deep-copied on paths that discard them.
- `simpLib.sml:770` — the whole split rule database is re-analysed and
  re-indexed on every looper round.  **Cheapest after M6.3**, which
  gives the analysis a home.
