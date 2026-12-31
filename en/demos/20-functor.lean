-- Made by herramientas/demostrar.py from 20-functor.json. Don't edit it by hand.
-- The fmap of Maybe, written in Lean with the same equations as in Haskell.
-- fmapM is fmap for Option (Lean's Maybe), ident is id and compose is the dot.
def fmapM (f : α → β) : Option α → Option β
  | none => none
  | some x => some (f x)
def ident (x : α) : α := x
def compose (f : β → γ) (g : α → β) : α → γ := fun x => f (g x)

theorem demo1 (m : Option α) : fmapM ident m = m := by
  cases m with
  | none => calc
      fmapM ident none = none := by rfl
  | some x => calc
      fmapM ident (some x) = some (ident x) := by rfl
      _ = some x := by rfl

theorem demo2 (f : β → γ) (g : α → β) (m : Option α) : fmapM (compose f g) m = compose (fmapM f) (fmapM g) m := by
  cases m with
  | none => calc
      fmapM (compose f g) none = none := by rfl
      _ = fmapM f none := by rfl
      _ = fmapM f (fmapM g none) := by rfl
      _ = compose (fmapM f) (fmapM g) none := by rfl
  | some x => calc
      fmapM (compose f g) (some x) = some (compose f g x) := by rfl
      _ = some (f (g x)) := by rfl
      _ = fmapM f (some (g x)) := by rfl
      _ = fmapM f (fmapM g (some x)) := by rfl
      _ = compose (fmapM f) (fmapM g) (some x) := by rfl
