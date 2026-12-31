-- The answers to the exercises in chapter 10, checked by Lean (herramientas/demostrar.py).
-- glue is ++, len is length, apply is map, sum is sum.
def glue : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: glue xs ys
def len : List α → Nat
  | [] => 0
  | _ :: xs => 1 + len xs
def apply (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: apply f xs
def double (x : Int) : Int := 2 * x
def sum : List Int → Int
  | [] => 0
  | x :: xs => x + sum xs
def rev : List α → List α
  | [] => []
  | x :: xs => glue (rev xs) [x]

-- 1
theorem e1 (x : Int) : double (double x) = 4 * x := calc
  double (double x) = 2 * double x := by rfl
  _ = 2 * (2 * x) := by rfl
  _ = 4 * x := by omega
-- 2
theorem e2 (xs : List α) : apply id xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      apply id (x :: xs) = id x :: apply id xs := by rfl
      _ = x :: apply id xs := by rfl
      _ = x :: xs := by rw [ih]
-- 3
theorem e3 (f : α → β) (xs : List α) : len (apply f xs) = len xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      len (apply f (x :: xs)) = len (f x :: apply f xs) := by rfl
      _ = 1 + len (apply f xs) := by rfl
      _ = 1 + len xs := by rw [ih]
      _ = len (x :: xs) := by rfl
-- 4
theorem e4 (xs : List Int) : sum (apply double xs) = double (sum xs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      sum (apply double (x :: xs)) = sum (double x :: apply double xs) := by rfl
      _ = double x + sum (apply double xs) := by rfl
      _ = double x + double (sum xs) := by rw [ih]
      _ = 2 * x + 2 * sum xs := by rfl
      _ = 2 * (x + sum xs) := by omega
      _ = double (sum (x :: xs)) := by rfl
-- 5
theorem e5 (xs : List α) : glue xs [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      glue (x :: xs) [] = x :: glue xs [] := by rfl
      _ = x :: xs := by rw [ih]
-- 6
theorem e6 (xs ys zs : List α) : glue (glue xs ys) zs = glue xs (glue ys zs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      glue (glue (x :: xs) ys) zs = glue (x :: glue xs ys) zs := by rfl
      _ = x :: glue (glue xs ys) zs := by rfl
      _ = x :: glue xs (glue ys zs) := by rw [ih]
      _ = glue (x :: xs) (glue ys zs) := by rfl
-- 7 (it uses the theorem from section 4: the len of glue)
theorem t2 (xs ys : List α) : len (glue xs ys) = len xs + len ys := by
  induction xs with
  | nil => show len ys = 0 + len ys; omega
  | cons x xs ih => show 1 + len (glue xs ys) = (1 + len xs) + len ys; rw [ih]; omega
theorem e7 (xs : List α) : len (rev xs) = len xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => calc
      len (rev (x :: xs)) = len (glue (rev xs) [x]) := by rfl
      _ = len (rev xs) + len [x] := by rw [t2]
      _ = len xs + 1 := by rw [ih]; rfl
      _ = 1 + len xs := by omega
      _ = len (x :: xs) := by rfl
-- 8
theorem e8 (xs ys : List α) : rev (glue xs ys) = glue (rev ys) (rev xs) := by
  induction xs with
  | nil => calc
      rev (glue [] ys) = rev ys := by rfl
      _ = glue (rev ys) [] := by rw [e5]
      _ = glue (rev ys) (rev []) := by rfl
  | cons x xs ih => calc
      rev (glue (x :: xs) ys) = rev (x :: glue xs ys) := by rfl
      _ = glue (rev (glue xs ys)) [x] := by rfl
      _ = glue (glue (rev ys) (rev xs)) [x] := by rw [ih]
      _ = glue (rev ys) (glue (rev xs) [x]) := by rw [e6]
      _ = glue (rev ys) (rev (x :: xs)) := by rfl
