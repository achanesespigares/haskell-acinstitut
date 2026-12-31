---
title: "Project: a differentiation machine"
subtitle: The table of derivatives
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

When you start differentiating, you have a table of derivatives. It has a row for each form: a number, `x`, a sum, a product, a power, sine, cosine. And a footnote, the chain rule: if there's something more than `x` inside, you multiply by its derivative.

To differentiate `x² · sin x` you don't need to be clever. You look at the outer form, a product, and apply its row. Each piece that's left has a row of its own, and so on until you get to the plain `x`s. You get `2 · x¹ · 1 · sin x + x² · cos x · 1`: correct, but not tidied up.

Tidying up is another job: crossing out the 1s you multiply by, the 0s you add, and the exponents that are 1. And then looking again, because when you cross something out, something else to cross out may appear.

## The question

In chapter 26 the program counted: the text went in as data and came out as numbers. The math on the board is something else: an expression that's transformed into another expression.

Can a program do what we do on the board: apply the table to `x² · sin x`, tidy up, and write the derivative? And how will we know that it differentiates correctly?

## The idea

:::{important} An expression is a tree, and differentiating is one equation for each row of the table
The expression is a `data` like the ones in chapter 11, and a tree like the ones in chapter 13: each node is a form from the table. `diff` has one equation per row, and the pattern matching from chapter 4 does what the eye does: it recognizes the form.

Tidying up is another function, which is repeated until a pass no longer changes anything. And to trust it, QuickCheck (chapter 23) compares the derivative with the slope of the curve.
:::

## Building it

### 1 · The expression, a tree

The `Expr` in exercise 8 of chapter 11 had numbers, sums, and products. To differentiate you need more forms:

```text
data Expr
  = Num Int
  | X
  | Add Expr Expr
  | Mul Expr Expr
  | Pow Expr Int
  | Sin Expr
  | Cos Expr
  deriving (Show, Eq)
```

`x² · sin x` is `Mul (Pow X 2) (Sin X)`. Drawn, it's a tree with the product at the top:

```text
        Mul
       /   \
    Pow     Sin
   /   \      \
  X     2      X
```

You don't need parentheses or rules of precedence: the shape of the tree already says what goes inside what. To find out its value at a point, `value` goes through the tree, like the one in chapter 11:

```text
value :: Double -> Expr -> Double
value _ (Num n)   = fromIntegral n
value x X         = x
value x (Add a b) = value x a + value x b
value x (Mul a b) = value x a * value x b
value x (Pow a n) = value x a ^^ n
value x (Sin a)   = sin (value x a)
value x (Cos a)   = cos (value x a)
```

`fromIntegral` turns the `Int` into a `Double` (chapter 3). `^^` raises to an integer exponent, which can be negative, and gives a `Double`. `value 1 (Mul (Pow X 2) (Sin X))` gives `0.8414709848078965`, which is sin 1.

### 2 · The table of derivatives

One equation for each row of the table:

```haskell
data Expr
  = Num Int
  | X
  | Add Expr Expr
  | Mul Expr Expr
  | Pow Expr Int
  | Sin Expr
  | Cos Expr
  deriving (Show, Eq)

diff :: Expr -> Expr
diff (Num _)   = Num 0
diff X         = Num 1
diff (Add f g) = Add (diff f) (diff g)
diff (Mul f g) = Add (Mul (diff f) g) (Mul f (diff g))
diff (Pow f n) = Mul (Mul (Num n) (Pow f (n - 1))) (diff f)
diff (Sin f)   = Mul (Cos f) (diff f)
diff (Cos f)   = Mul (Mul (Num (-1)) (Sin f)) (diff f)

main :: IO ()
main = print (diff (Mul X X))
```

The chain rule is in the last three rows: the `diff f` at the end multiplies by the derivative of what's inside. And the recursion from chapter 5 does the rest: each row calls `diff` with the smaller pieces, until it gets to the leaves, `Num` and `X`.

:::{tip} Predict
What will `print (diff (Mul X X))` print? The derivative of x · x is 2x, but the machine doesn't know that it's 2x: it only knows the table.
:::

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/27-differentiating-1.json","config":{"etiqueta":"the product row","idea":"diff recognizes Mul and applies its row. Notice that diff X is calculated twice: once on each side of the sum.","titulo":"diff (Mul X X)"}}
```

`Add (Mul (Num 1) X) (Mul X (Num 1))`, that is, 1 · x + x · 1. Correct, and not tidied up.

With the table written like this, GHC makes sure that no row is missing. If you add a new form, for example `Exp Expr` for eˣ, and compile with `ghc -W` (for *warnings*), GHC tells you which functions are now missing an equation:

```text
withexp.hs:22:1: warning: [GHC-62161] [-Wincomplete-patterns]
    In an equation for ‘diff’:
        Patterns of type ‘Expr’ not matched: Exp _
```

It also warns you in `value` and in `pretty`'s `m`, which you'll see in the next section. Without `-W`, it compiles without saying anything, and the program stops when it gets to an `Exp`: *Non-exhaustive patterns in function diff*.

### 3 · Writing it as on the board

`deriving Show` prints the tree just as it is. To read derivatives you need to write them as on the board, with just the parentheses that are needed:

```text
pretty :: Expr -> String
pretty = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Add a b) = parens (p > 0) (m 0 a ++ " + " ++ m 0 b)
    m p (Mul a b) = parens (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pow a n) = parens (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sin a)   = parens (p > 2) ("sin " ++ m 3 a)
    m p (Cos a)   = parens (p > 2) ("cos " ++ m 3 a)

parens :: Bool -> String -> String
parens True s  = "(" ++ s ++ ")"
parens False s = s
```

The number `p` says how tightly what's around it holds: 0, nothing or a sum; 1, a product; 3, a power or a sine. Whatever holds less tightly than its surroundings goes in parentheses: a sum inside a product needs them, and a product inside a sum doesn't. The right side of a product receives a 2, so that `x · (x · x)` keeps its parentheses. For example, `Pow (Add X (Num 1)) 2` is written `(x + 1)^2`, and `Sin (Pow X 2)` is written `sin (x^2)`.

The derivative of `x² · sin x`, with the table and without tidying up:

```text
2 · x^1 · 1 · sin x + x^2 · (cos x · 1)
```

The parentheses in `(cos x · 1)` are needed: in the tree, `cos x · 1` is a node, the second factor of `x^2 · …`.

### 4 · Tidying up

`step` makes one pass over the tree. The first equations are the rules for crossing out; the ones after them go down to the pieces:

```text
step :: Expr -> Expr
step (Add (Num 0) b)       = b
step (Add a (Num 0))       = a
step (Add (Num m) (Num n)) = Num (m + n)
step (Mul (Num 0) _)       = Num 0
step (Mul _ (Num 0))       = Num 0
step (Mul (Num 1) b)       = b
step (Mul a (Num 1))       = a
step (Mul (Num m) (Num n)) = Num (m * n)
step (Pow _ 0)             = Num 1
step (Pow a 1)             = a
step (Add a b)             = Add (step a) (step b)
step (Mul a b)             = Mul (step a) (step b)
step (Pow a n)             = Pow (step a) n
step (Sin a)               = Sin (step a)
step (Cos a)               = Cos (step a)
step e                     = e
```

Haskell tries the equations in order (chapter 4). If a node matches a crossing-out rule, the rule is applied and nothing below that node is touched in that pass. That's why one pass isn't enough. With the derivative of `x² · sin x`, pass by pass:

```text
2 · x^1 · 1 · sin x + x^2 · (cos x · 1)
2 · x^1 · sin x + x^2 · cos x
2 · x · sin x + x^2 · cos x
2 · x · sin x + x^2 · cos x
```

When the `· 1` is crossed out, the `x^1` is left in view, and you need another pass. The third one no longer changes anything. That's what tidying up is: repeating `step` until a pass leaves the tree the same. To compare two trees, the `Eq` from `deriving` will do:

```haskell
data Expr
  = Num Int
  | X
  | Add Expr Expr
  | Mul Expr Expr
  | Pow Expr Int
  | Sin Expr
  | Cos Expr
  deriving (Show, Eq)

step :: Expr -> Expr
step (Add (Num 0) b)       = b
step (Add a (Num 0))       = a
step (Add (Num m) (Num n)) = Num (m + n)
step (Mul (Num 0) _)       = Num 0
step (Mul _ (Num 0))       = Num 0
step (Mul (Num 1) b)       = b
step (Mul a (Num 1))       = a
step (Mul (Num m) (Num n)) = Num (m * n)
step (Pow _ 0)             = Num 1
step (Pow a 1)             = a
step (Add a b)             = Add (step a) (step b)
step (Mul a b)             = Mul (step a) (step b)
step (Pow a n)             = Pow (step a) n
step (Sin a)               = Sin (step a)
step (Cos a)               = Cos (step a)
step e                     = e

simplify :: Expr -> Expr
simplify e
  | e' == e   = e
  | otherwise = simplify e'
  where
    e' = step e

main :: IO ()
main = print (simplify (Mul (Num 1) (Pow X 1)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/27-differentiating-2.json","config":{"etiqueta":"until nothing changes","idea":"Each call makes one pass and compares the result with what there was before. 1 · x^1 needs two passes, and the third one checks that nothing changes anymore.","titulo":"simplify (1 · x^1)"}}
```

`X`. Can we be sure that `simplify` finishes? Each crossing-out rule leaves the tree smaller, and a tree can't keep getting smaller forever. At some point, a pass changes nothing.

The entire machine, `pretty (simplify (diff e))`, with the expression from the beginning and three others:

| `e` | the derivative, tidied up |
|---|---|
| `x^2 · sin x` | `2 · x · sin x + x^2 · cos x` |
| `cos x` | `(-1) · sin x` |
| `sin (x^2)` | `cos (x^2) · (2 · x)` |
| `x · x` | `x + x` |

In `sin (x^2)` you can see the chain rule: the `(2 · x)` is the derivative of what's inside. And `x + x` shows the limit of `step`: it only crosses out what's obvious. It doesn't know that `x + x` is `2 · x` or that `x · x` is `x^2`. Simplifying completely is a hard problem; here we only tidy up.

### 5 · Does it differentiate correctly?

The table is copied from the board, but is it copied correctly? The quick check for a derivative is the slope: with a small `h`, `(f(x + h) − f(x − h)) / 2h` is very close to `f'(x)`.

```text
slope :: Expr -> Double -> Double
slope e x = (value (x + h) e - value (x - h) e) / (2 * h)
  where
    h = 1e-6

close :: Double -> Double -> Bool
close a b = abs (a - b) <= 1e-4 * (1 + abs a + abs b)
```

`close` allows a difference of one ten-thousandth, in proportion to the size of the numbers: with large numbers, the decimals aren't exact (chapter 3).

For QuickCheck to make random expressions, `Expr` needs an instance of `Arbitrary` (chapter 23):

```text
instance Arbitrary Expr where
  arbitrary = sized (\n -> expr (min n 10))
  shrink    = children

expr :: Int -> Gen Expr
expr 0 = oneof [Num <$> choose (0, 3), pure X]
expr n = oneof
  [ Num <$> choose (0, 3)
  , pure X
  , Add <$> sub <*> sub
  , Mul <$> sub <*> sub
  , Pow <$> sub <*> choose (1, 3)
  , Sin <$> sub
  , Cos <$> sub
  ]
  where
    sub = expr (n `div` 2)
```

- `choose (0, 3)` picks a number between 0 and 3, and `oneof` chooses one of the forms in the list.
- `sized` passes `expr` the size QuickCheck is testing with, which keeps growing. Each level of the tree receives half, and with the limit of 10 the trees never have more than five levels, counting the leaves.
- `children` gives the pieces of an expression: to shrink a counterexample, QuickCheck tries them.

Two properties: the derivative is close to the slope, and tidying up doesn't change the value.

```text
prop_diff :: Expr -> Property
prop_diff e = forAll (choose (-1, 1)) (\x -> close (value x (diff e)) (slope e x))

prop_simplify :: Expr -> Property
prop_simplify e = forAll (choose (-1, 1)) (\x -> close (value x (simplify e)) (value x e))
```

```text
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
```

And the same with 50 seeds. To see that the check catches errors, we give it a table with the classic beginner's mistake, (f · g)' = f' · g':

```text
badDiff :: Expr -> Expr
badDiff (Mul f g) = Mul (badDiff f) (badDiff g)
badDiff (Add f g) = Add (badDiff f) (badDiff g)
badDiff e         = diff e
```

```text
*** Failed! Falsified (after 5 tests and 1 shrink):
Mul (Pow X 1) (Pow (Num 3) 2)
0.6998110605998294
```

`x^1 · 3^2`: that's 9x, and its derivative is 9. With the product wrong, you get 1 · 0 = 0. It fails with all 50 seeds.

The slope has its limits too. With 10,000 tests per seed instead of 100, `prop_diff` fails with 17 seeds out of 50. It isn't `diff` that fails, it's the slope. One of those cases is `sin (x^2 · (3^3)^3)`, which oscillates so fast that the slope moves away from the derivative. At x = 0.9, the derivative gives −33,248.28 and the slope gives −33,241.33. Exercise 8 checks it in another way, without approximating.

::::{div}
:class: afondo
### 6 · Reading the expression

What's left is for the machine to read `x^2 * sin x` typed by hand. The module `Text.ParserCombinators.ReadP`, which comes with GHC, lets you write a **parser**: a function that turns text into a piece of data. `ReadP` is a monad (chapter 21): you chain its parsers with `do`, and each step eats a piece of the text.

The grammar is the one on the board, from what holds least tightly to what holds most tightly: a sum is a list of products separated by `+`; a product is a list of powers separated by `*`; a power is an atom with or without a `^` and a number after it; and an atom is a number, `x`, a sine, a cosine, or a sum in parentheses.

```text
sumExpr, productExpr, powerExpr, atom :: ReadP Expr
sumExpr     = chainl1 productExpr (Add <$ symbol "+")
productExpr = chainl1 powerExpr (Mul <$ (symbol "*" +++ symbol "·"))
powerExpr   = do
  a <- atom
  option a (Pow a <$> (symbol "^" *> number))
atom = choice
  [ Num <$> number
  , X <$ symbol "x"
  , Sin <$> (symbol "sin" *> atom)
  , Cos <$> (symbol "cos" *> atom)
  , between (symbol "(") (symbol ")") sumExpr
  ]

symbol :: String -> ReadP String
symbol s = skipSpaces *> string s

number :: ReadP Int
number = skipSpaces *> (read <$> munch1 isDigit)

parseExpr :: String -> Maybe Expr
parseExpr s = case [ e | (e, "") <- readP_to_S (sumExpr <* skipSpaces <* eof) s ] of
  [e] -> Just e
  _   -> Nothing
```

- `chainl1 p op` reads `p op p op p…` and groups the results from the left: `x + x + x` is `Add (Add X X) X`.
- `Add <$ symbol "+"` reads a `+` and gives `Add`. `a *> b` reads `a`, then `b`, and keeps what `b` gives; `a <* b` keeps what `a` gives.
- `option a p` tries `p`, and if it can't, gives `a`. `choice` tries the forms in the list, and `+++` accepts both ways of writing the product.
- `readP_to_S` gives all the ways of reading the text. `parseExpr` keeps the one that eats the entire text, if there's just one.

`parseExpr "x^2 * sin x"` gives `Just (Mul (Pow X 2) (Sin X))`, and `parseExpr "x^2 *"` gives `Nothing`.

Does `parseExpr` read what `pretty` writes? QuickCheck tests it with `parseExpr (pretty e) == Just e`, and the property fails:

```text
*** Failed! Falsified (after 18 tests):
Add (Sin (Mul X (Sin (Num 2)))) (Add (Cos (Sin X)) (Pow (Pow X 3) 2))
```

What fails is the sum on the right. `Add X (Add X X)` is written `x + x + x`, which `parseExpr` groups from the left: `Add (Add X X) X`. It has the same value, but it's another tree. `pretty` was losing the shape of the tree, and QuickCheck caught it. The fix is to treat the sum on the right as if it were inside a product, with `m 1 b` instead of `m 0 b`: then it writes `x + (x + x)`. With that change, the property passes with all 50 seeds.

The entire machine, which reads a line and writes its derivative:

```text
main :: IO ()
main = do
  line <- getLine
  case parseExpr line of
    Nothing -> putStrLn "I don't understand the expression"
    Just e  -> putStrLn (pretty (simplify (diff e)))
```

```text
$ echo "x^2 * sin x" | ./diff
2 · x · sin x + x^2 · cos x
$ echo "sin (x^2) + cos x" | ./diff
cos (x^2) · (2 · x) + (-1) · sin x
$ echo "x^2 *" | ./diff
I don't understand the expression
```
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The expression | `data Expr` | one class per form (`@dataclass`) | `inductive Expr` |
| One rule per form | equations with patterns | `match`, with `case Mul(f, g):` | `match`, with `\| .mul f g =>` |
| If a form is missing | it warns with `ghc -W` | nothing: the function returns `None` | it doesn't compile: *Missing cases* |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `diff` without the row for `Exp` gives `None` with `Exp(X())`, without any error. In Lean, the definition isn't accepted until it has all the rows: *Missing cases: (Expr.exp _)*.
:::

## Connections

- **McCarthy, 1960.** The paper in which John McCarthy presented LISP, *Recursive Functions of Symbolic Expressions and Their Computation by Machine* (April 1960), uses as an example the derivatives of expressions made of sums and products. Among the uses planned for the language was writing programs for differentiation and integration.
- **SICP.** *Structure and Interpretation of Computer Programs*, by Abelson and Sussman, has a section, 2.3.2, with a differentiation machine that doesn't tidy up either. There the solution is for the constructors of sums and products to cross out the zeros and ones when they build, instead of making passes afterward.
- **Macsyma.** One of the first general-purpose computer algebra systems was started at MIT in 1968. Its 1982 version is still alive today, with a free license, as Maxima.
- **Automatic differentiation.** The dual numbers in exercise 8 calculate the value and the derivative at the same time, without building any expression. It's the simplest form of automatic differentiation; another form of the same idea is the one used today by the libraries that train neural networks.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"julia","ruta":"/chapters/derivative-project","texto":"The same project in Julia: Julia's expressions are already trees, and differentiating has one method for each type of piece. There the machine grades a student's derivative by evaluating it at points."},
{"libro":"sage","ruta":"/chapters/derivatives","texto":"SageMath already knows how to differentiate: diff applies the rules on the board to the expression, like this machine, and doesn't approximate with numbers."}
]}
```

## And now

This is the end of the book. You started with `2 + 3 * 4` in GHCi and you've finished with a machine that reads, differentiates, and tidies up, and that QuickCheck keeps an eye on. Along the way, one idea has run through the entire book: a program is equations, and you can follow what it calculates, step by step, on the board.

A lot is left out. Records (`data Point = Point { x :: Double, … }`), classes with more than one type, the libraries that generalize monads, threads with `async`, proving things about infinite lists. With what you know, you can read about all of it. And when you don't understand something, do what you've always done: write it small, run it, and look at what it does step by step.

## Exercises

1. **Predict.** What does `diff (Add X (Num 7))` give without tidying up? What about after tidying up?

2. **The chain.** In the derivative of `sin (x^2)`, which piece of `cos (x^2) · (2 · x)` comes from the chain rule? Which equation of `diff` puts it there?

3. **One more rule.** Add an equation to `step` so that `a + a` turns into `2 · a`. Where does it have to go? What does the derivative of `x · x` give then?

4. **A new row.** Add the form `Exp Expr`, for eˣ. Which equations do you have to add? `ghc -W` warns you in `value`, `diff`, and `pretty`, but not in `step`: why? What's `step` missing with `Exp`?

5. **Powers.** What does `pretty (simplify (diff (Pow X 3)))` give?

6. **A quick calculation.** What's the value of the derivative of `x² · sin x` at x = 1? Calculate it with `value` and with a calculator.

::::{div}
:class: afondo
7. **`sin x^2`.** What tree does `parseExpr "sin x^2"` give? Is it the same as `sin (x^2)`?

8. **Dual numbers.** Write `dual :: Double -> Expr -> (Double, Double)`, which gives the value and the derivative at a point at the same time, applying the table to the numbers instead of to the expression: for example, the product of `(u, u')` and `(v, v')` is `(u * v, u' * v + u * v')`. Compare `value x (diff e)` with `snd (dual x e)` using QuickCheck. Which error in `diff` could this check not find?
::::

## Answers

1. Without tidying up, `Add (Num 1) (Num 0)`: 1 + 0. Tidied up, `Num 1`.

2. The `(2 · x)` at the end, the derivative of what's inside. It comes from the `diff f` in the equation `diff (Sin f) = Mul (Cos f) (diff f)`, with `f = Pow X 2`.

3. Before `step (Add a b) = Add (step a) (step b)`, because Haskell tries the equations in order, and that one matches every sum:

   ```text
   step (Add a b) | a == b = Mul (Num 2) a
   ```

   With it, you get `2 · x` for the derivative of `x · x`.

4. One equation in `value` (`exp (value x a)`), one in `diff` (`diff (Exp f) = Mul (Exp f) (diff f)`), and one in `pretty`. `step` ends with `step e = e`, which matches everything, `Exp` too, and GHC has nothing to warn you about. But `step` doesn't go down inside an `Exp`: `Exp (Mul (Num 1) X)` stays like that. You need `step (Exp a) = Exp (step a)`. An equation that matches everything takes away GHC's chance to warn you.

5. `3 · x^2`.

6. 2 · sin 1 + cos 1 = 2.2232442754839328. `value 1` gives the same, with the derivative before tidying up and after.

::::{div}
:class: afondo
7. `Pow (Sin X) 2`, that is, `(sin x)^2`: in the grammar, the `^` is applied to the atom before it, and `sin x` is an atom. For the sine of x², you have to write `sin (x^2)`.

8. For example:

   ```text
   dual :: Double -> Expr -> (Double, Double)
   dual _ (Num n)   = (fromIntegral n, 0)
   dual x X         = (x, 1)
   dual x (Add a b) = (u + v, u' + v')
     where (u, u') = dual x a
           (v, v') = dual x b
   dual x (Mul a b) = (u * v, u' * v + u * v')
     where (u, u') = dual x a
           (v, v') = dual x b
   dual x (Pow a n) = (u ^^ n, fromIntegral n * u ^^ (n - 1) * u')
     where (u, u') = dual x a
   dual x (Sin a)   = (sin u, cos u * u')
     where (u, u') = dual x a
   dual x (Cos a)   = (cos u, negate (sin u) * u')
     where (u, u') = dual x a
   ```

   The property passes with all 50 seeds, and also with 10,000 tests per seed, where the slope failed in 17. In `sin (x^2 · (3^3)^3)`, at x = 0.9, both give −33,248.28. But `dual` applies the same table: if a row were wrong in both functions, for example the product, both would make the same mistake and the property would pass. The slope knows nothing about the table, and that's why it catches those errors.
::::
