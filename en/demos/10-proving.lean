-- Generado por herramientas/demostrar.py a partir de 10-proving.json. No editar a mano.
-- The functions of the chapter, written in Lean with the same equations as in Haskell.
-- glue is ++, len is length, apply is map and compose is the dot.
def glue : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: glue xs ys
def len : List α → Nat
  | [] => 0
  | _ :: xs => 1 + len xs
def apply (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: apply f xs
def compose (f : β → γ) (g : α → β) : α → γ := fun x => f (g x)
def double (x : Int) : Int := 2 * x

theorem demo1 (x : Int) : compose double (fun y => y + 1) x = 2 * x + 2 := calc
  compose double (fun y => y + 1) x = double ((fun y => y + 1) x) := by rfl
  _ = double (x + 1) := by rfl
  _ = 2 * (x + 1) := by rfl
  _ = 2 * x + 2 := by omega

theorem demo2 (xs ys : List α) : len (glue xs ys) = len xs + len ys := by
  induction xs with
  | nil => calc
      len (glue [] ys) = len ys := by rfl
      _ = 0 + len ys := by omega
      _ = len ([] : List α) + len ys := by rfl
  | cons x xs ih => calc
      len (glue (x :: xs) ys) = len (x :: glue xs ys) := by rfl
      _ = 1 + len (glue xs ys) := by rfl
      _ = 1 + (len xs + len ys) := by rw [ih]
      _ = (1 + len xs) + len ys := by omega
      _ = len (x :: xs) + len ys := by rfl

theorem demo3 (f : β → γ) (g : α → β) (xs : List α) : apply f (apply g xs) = apply (compose f g) xs := by
  induction xs with
  | nil => calc
      apply f (apply g []) = apply f [] := by rfl
      _ = [] := by rfl
      _ = apply (compose f g) [] := by rfl
  | cons x xs ih => calc
      apply f (apply g (x :: xs)) = apply f (g x :: apply g xs) := by rfl
      _ = f (g x) :: apply f (apply g xs) := by rfl
      _ = f (g x) :: apply (compose f g) xs := by rw [ih]
      _ = compose f g x :: apply (compose f g) xs := by rfl
      _ = apply (compose f g) (x :: xs) := by rfl
