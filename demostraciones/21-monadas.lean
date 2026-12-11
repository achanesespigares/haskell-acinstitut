-- Generado por herramientas/demostrar.py a partir de 21-monadas.json. No editar a mano.
-- El >>= y el return de Maybe, escritos en Lean con las mismas ecuaciones que en Haskell.
-- enlazaM es >>= para Option (el Maybe de Lean) y devuelveM es return.
def enlazaM : Option α → (α → Option β) → Option β
  | none, _ => none
  | some x, f => f x
def devuelveM (x : α) : Option α := some x

theorem demo1 (m : Option α) : enlazaM m devuelveM = m := by
  cases m with
  | none => calc
      enlazaM none devuelveM = none := by rfl
  | some x => calc
      enlazaM (some x) devuelveM = devuelveM x := by rfl
      _ = some x := by rfl

theorem demo2 (m : Option α) (f : α → Option β) (g : β → Option γ) : enlazaM (enlazaM m f) g = enlazaM m (fun x => enlazaM (f x) g) := by
  cases m with
  | none => calc
      enlazaM (enlazaM none f) g = enlazaM none g := by rfl
      _ = none := by rfl
      _ = enlazaM none (fun x => enlazaM (f x) g) := by rfl
  | some x => calc
      enlazaM (enlazaM (some x) f) g = enlazaM (f x) g := by rfl
      _ = (fun y => enlazaM (f y) g) x := by rfl
      _ = enlazaM (some x) (fun y => enlazaM (f y) g) := by rfl
