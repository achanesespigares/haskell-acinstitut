-- Made by herramientas/demostrar.py from 21-monads.json. Don't edit it by hand.
-- The >>= and the return of Maybe, written in Lean with the same equations as in Haskell.
-- bindM is >>= for Option (Lean's Maybe) and returnM is return.
def bindM : Option α → (α → Option β) → Option β
  | none, _ => none
  | some x, f => f x
def returnM (x : α) : Option α := some x

theorem demo1 (m : Option α) : bindM m returnM = m := by
  cases m with
  | none => calc
      bindM none returnM = none := by rfl
  | some x => calc
      bindM (some x) returnM = returnM x := by rfl
      _ = some x := by rfl

theorem demo2 (m : Option α) (f : α → Option β) (g : β → Option γ) : bindM (bindM m f) g = bindM m (fun x => bindM (f x) g) := by
  cases m with
  | none => calc
      bindM (bindM none f) g = bindM none g := by rfl
      _ = none := by rfl
      _ = bindM none (fun x => bindM (f x) g) := by rfl
  | some x => calc
      bindM (bindM (some x) f) g = bindM (f x) g := by rfl
      _ = (fun y => bindM (f y) g) x := by rfl
      _ = bindM (some x) (fun y => bindM (f y) g) := by rfl
