-- Las soluciones de los ejercicios del capítulo 10, comprobadas por Lean (herramientas/demostrar.py).
-- une es ++, longitud es length, aplica es map, suma es sum.
def une : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: une xs ys
def longitud : List α → Nat
  | [] => 0
  | _ :: xs => 1 + longitud xs
def aplica (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: aplica f xs
def doble (x : Int) : Int := 2 * x
def suma : List Int → Int
  | [] => 0
  | x :: xs => x + suma xs
def alReves : List α → List α
  | [] => []
  | x :: xs => une (alReves xs) [x]

-- 1
theorem e1 (x : Int) : doble (doble x) = 4 * x := calc
  doble (doble x) = 2 * doble x := by rfl
  _ = 2 * (2 * x) := by rfl
  _ = 4 * x := by omega
-- 2
theorem e2 (xs : List α) : aplica id xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      aplica id (x :: xs) = id x :: aplica id xs := by rfl
      _ = x :: aplica id xs := by rfl
      _ = x :: xs := by rw [ih]
-- 3
theorem e3 (f : α → β) (xs : List α) : longitud (aplica f xs) = longitud xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      longitud (aplica f (x :: xs)) = longitud (f x :: aplica f xs) := by rfl
      _ = 1 + longitud (aplica f xs) := by rfl
      _ = 1 + longitud xs := by rw [ih]
      _ = longitud (x :: xs) := by rfl
-- 4
theorem e4 (xs : List Int) : suma (aplica doble xs) = doble (suma xs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      suma (aplica doble (x :: xs)) = suma (doble x :: aplica doble xs) := by rfl
      _ = doble x + suma (aplica doble xs) := by rfl
      _ = doble x + doble (suma xs) := by rw [ih]
      _ = 2 * x + 2 * suma xs := by rfl
      _ = 2 * (x + suma xs) := by omega
      _ = doble (suma (x :: xs)) := by rfl
-- 5
theorem e5 (xs : List α) : une xs [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      une (x :: xs) [] = x :: une xs [] := by rfl
      _ = x :: xs := by rw [ih]
-- 6
theorem e6 (xs ys zs : List α) : une (une xs ys) zs = une xs (une ys zs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      une (une (x :: xs) ys) zs = une (x :: une xs ys) zs := by rfl
      _ = x :: une (une xs ys) zs := by rfl
      _ = x :: une xs (une ys zs) := by rw [ih]
      _ = une (x :: xs) (une ys zs) := by rfl
-- 7 (usa la del apartado: longitud de une)
theorem t2 (xs ys : List α) : longitud (une xs ys) = longitud xs + longitud ys := by
  induction xs with
  | nil => show longitud ys = 0 + longitud ys; omega
  | cons x xs ih => show 1 + longitud (une xs ys) = (1 + longitud xs) + longitud ys; rw [ih]; omega
theorem e7 (xs : List α) : longitud (alReves xs) = longitud xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      longitud (alReves (x :: xs)) = longitud (une (alReves xs) [x]) := by rfl
      _ = longitud (alReves xs) + longitud [x] := by rw [t2]
      _ = longitud xs + 1 := by rw [ih]; rfl
      _ = 1 + longitud xs := by omega
      _ = longitud (x :: xs) := by rfl
-- 8
theorem e8 (xs ys : List α) : alReves (une xs ys) = une (alReves ys) (alReves xs) := by
  induction xs with
  | nil => calc
      alReves (une [] ys) = alReves ys := by rfl
      _ = une (alReves ys) [] := by rw [e5]
      _ = une (alReves ys) (alReves []) := by rfl
  | cons x xs ih => calc
      alReves (une (x :: xs) ys) = alReves (x :: une xs ys) := by rfl
      _ = une (alReves (une xs ys)) [x] := by rfl
      _ = une (une (alReves ys) (alReves xs)) [x] := by rw [ih]
      _ = une (alReves ys) (une (alReves xs) [x]) := by rw [e6]
      _ = une (alReves ys) (alReves (x :: xs)) := by rfl
