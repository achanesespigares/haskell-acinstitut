-- Generado por herramientas/demostrar.py a partir de 10-demostrar.json. No editar a mano.
-- Las funciones del capítulo, escritas en Lean con las mismas ecuaciones que en Haskell.
-- une es ++, longitud es length, aplica es map y compone es el punto.
def une : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: une xs ys
def longitud : List α → Nat
  | [] => 0
  | _ :: xs => 1 + longitud xs
def aplica (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: aplica f xs
def compone (f : β → γ) (g : α → β) : α → γ := fun x => f (g x)
def doble (x : Int) : Int := 2 * x

theorem demo1 (x : Int) : compone doble (fun y => y + 1) x = 2 * x + 2 := calc
  compone doble (fun y => y + 1) x = doble ((fun y => y + 1) x) := by rfl
  _ = doble (x + 1) := by rfl
  _ = 2 * (x + 1) := by rfl
  _ = 2 * x + 2 := by omega

theorem demo2 (xs ys : List α) : longitud (une xs ys) = longitud xs + longitud ys := by
  induction xs with
  | nil => calc
      longitud (une [] ys) = longitud ys := by rfl
      _ = 0 + longitud ys := by omega
      _ = longitud ([] : List α) + longitud ys := by rfl
  | cons x xs ih => calc
      longitud (une (x :: xs) ys) = longitud (x :: une xs ys) := by rfl
      _ = 1 + longitud (une xs ys) := by rfl
      _ = 1 + (longitud xs + longitud ys) := by rw [ih]
      _ = (1 + longitud xs) + longitud ys := by omega
      _ = longitud (x :: xs) + longitud ys := by rfl

theorem demo3 (f : β → γ) (g : α → β) (xs : List α) : aplica f (aplica g xs) = aplica (compone f g) xs := by
  induction xs with
  | nil => calc
      aplica f (aplica g []) = aplica f [] := by rfl
      _ = [] := by rfl
      _ = aplica (compone f g) [] := by rfl
  | cons x xs ih => calc
      aplica f (aplica g (x :: xs)) = aplica f (g x :: aplica g xs) := by rfl
      _ = f (g x) :: aplica f (aplica g xs) := by rfl
      _ = f (g x) :: aplica (compone f g) xs := by rw [ih]
      _ = compone f g x :: aplica (compone f g) xs := by rfl
      _ = aplica (compone f g) (x :: xs) := by rfl
