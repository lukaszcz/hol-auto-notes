open HolKernel testutils
fun check (name, predicate) =
  (tprint name; if predicate () then OK () else die "failed")
val reverse_goal = ``!xs : 'a list. LENGTH (REVERSE xs) = LENGTH xs``
val guarded =
  Drule.GEN_ALL
    (Thm.DISCH boolSyntax.T (Drule.SPEC_ALL listTheory.LENGTH_REVERSE))
val _ = check
  ("semantic recognition is still permitted by the measurement filter",
   fn () =>
     Option.isSome (benchGuards.recognition_route reverse_goal guarded)
     andalso benchLib.permitted_for reverse_goal
       (benchLib.FactAdd {name = "review$guarded", theorem = guarded}))
val _ = check
  ("syntactic A1 incorrectly identifies a false implication as a theorem",
   fn () => benchLib.theorem_is_goal
     ``!x y : num. y < x ==> x <= y``
     arithmeticTheory.LESS_IMP_LESS_OR_EQ)
val _ = check
  ("the required semicolon composition is rejected",
   fn () =>
     ((ignore (benchRecipe.parse "by (simp; blast)"); false)
      handle benchRecipe.Unparseable _ => true))
val _ = check
  ("image witness instantiation resolves to the unchanged theorem",
   fn () =>
     case (benchNames.theorems "image_eqI",
           benchNames.theorems
             "image_eqI[where ?x = \"u - {a}\" for u]") of
       ([{theorem = a, ...}], [{theorem = b, ...}]) =>
         aconv (concl a) (concl b)
     | _ => false)
val _ = check
  ("a new symmetric attribute on a known lemma is unresolved",
   fn () => Option.isSome (benchNames.lookup "image_image") andalso
     not (Option.isSome (benchNames.lookup "image_image[symmetric]")))
val _ = check
  ("bottom-up traversal is selected by the exact citation name",
   fn () => benchNames.normalised_subject "set_zip" andalso
     not (benchNames.normalised_subject "review_set_zip"))
val _ = check
  ("a successful METIS proof reports no search work",
   fn () =>
     let
       val (closed, work) = searchWork.measure
         (fn () =>
           case Tactical.VALID (clasimpLib.AMBIENT_METIS_TAC [])
             ([], ``(!x:'a. P x ==> Q x) /\ P a ==> Q a``)
             (Context.snapshot ()) of
               ([], validation) => (ignore (validation []); true)
             | _ => false)
     in closed andalso searchWork.total work = 0 end)
val guarded_recipe = benchLib.Invoke
  (benchLib.Auto,
   [benchLib.RewriteAdd {name = "review$guarded", theorem = guarded}])
val guarded_entry = benchLib.prepare_goal guarded_recipe
  {id = "review-guarded", goal = reverse_goal,
   source_method = "by (auto simp: guarded)",
   provenance = {file = "review", line = 1, commit = "review"},
   representative = true}
val _ = check
  ("the ordinary measurement accepts and solves the recognized recipe",
   fn () => benchLib.outcome_solved
     (benchLib.run_goal (Time.fromSeconds 5) guarded_recipe guarded_entry))
