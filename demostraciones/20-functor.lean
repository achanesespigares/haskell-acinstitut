-- Generado por herramientas/demostrar.py a partir de 20-functor.json. No editar a mano.
-- El fmap de Maybe, escrito en Lean con las mismas ecuaciones que en Haskell.
-- fmapM es fmap para Option (el Maybe de Lean), ident es id y compone es el punto.
def fmapM (f : α → β) : Option α → Option β
  | none => none
  | some x => some (f x)
def ident (x : α) : α := x
def compone (f : β → γ) (g : α → β) : α → γ := fun x => f (g x)

theorem demo1 (m : Option α) : fmapM ident m = m := by
  cases m with
  | none => calc
      fmapM ident none = none := by rfl
  | some x => calc
      fmapM ident (some x) = some (ident x) := by rfl
      _ = some x := by rfl

theorem demo2 (f : β → γ) (g : α → β) (m : Option α) : fmapM (compone f g) m = compone (fmapM f) (fmapM g) m := by
  cases m with
  | none => calc
      fmapM (compone f g) none = none := by rfl
      _ = fmapM f none := by rfl
      _ = fmapM f (fmapM g none) := by rfl
      _ = compone (fmapM f) (fmapM g) none := by rfl
  | some x => calc
      fmapM (compone f g) (some x) = some (compone f g x) := by rfl
      _ = some (f (g x)) := by rfl
      _ = fmapM f (some (g x)) := by rfl
      _ = fmapM f (fmapM g (some x)) := by rfl
      _ = compone (fmapM f) (fmapM g) (some x) := by rfl
