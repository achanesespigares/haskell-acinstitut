---
title: "Folding: foldr and foldl"
subtitle: Closing out the register
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

At the end of the day, a shop has to close out the register: add up all the receipts. You can do it in two ways.

The first way is with a calculator in your hand. You start at 0 and key in each receipt as you pick it up: 12, and you have 12; 7, and you have 19; 30, and you have 49. At every moment you know how much you have so far.

The second way is in writing. You put all the receipts in a row, with a `+` sign between each one and the next, and at the end you do the calculation.

Both give the same result, because in a sum it makes no difference where you start. But that isn't true of every calculation. And one of the two ways can take up a lot more paper than the other.

## The question

At the end of the previous chapter there were three functions that didn't produce a list, but **a single value**: `total`, `len` and `allTrue`. And once again they were the same one, with two different things: the value for the empty list, and the way of joining a car with what the rest gives.

Can you pass those two things as data, just as with `map` and `filter`?

## The idea

Yes, and the function is called `foldr`, “fold right”. `foldr f z` **replaces each hook `:` with `f`, and the `[]` at the end with `z`**. Then the calculation is done.

`foldl` folds from the left: it's the calculator, which starts at `z` and joins each car with what it has so far.

:::{important} Two ways of folding
`foldr (+) 0 [12, 7, 30, 5]` is `12 + (7 + (30 + (5 + 0)))`. `foldl (+) 0 [12, 7, 30, 5]` is `(((0 + 12) + 7) + 30) + 5`. With addition they give the same result; with other calculations, they may not.
:::

## Building it

### 1 · The two things that change

This is `total`, from chapter 6:

```text
total []       = 0
total (x : xs) = x + total xs
```

What changes from one function to another is the `0` and the `+`. You take them out, as in the previous chapter: the value for the empty list will be called `z`, and the way of joining will be called `f`.

:::{tip} Predict
Before adding anything, what will the board look like? Does it remind you of the list?
:::

```haskell
combine :: (Int -> Int -> Int) -> Int -> [Int] -> Int
combine _ z []       = z
combine f z (x : xs) = f x (combine f z xs)

main :: IO ()
main = print (combine (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-1.json","config":{"etiqueta":"combine","idea":"Look at step 6: it's the list, but with a + where there was a hook and a 0 where the end was.","titulo":"Combining the receipts","entera":true}}
```

It's the mountain from chapter 5. Look at step 6, just before the adding starts: `12 + (7 + (30 + (5 + 0)))`. Put it under the list written with its hooks:

```text
12 : (7 : (30 : (5 : [])))
12 + (7 + (30 + (5 + 0 )))
```

It's the same shape. `combine (+) 0` has replaced each `:` with a `+`, and the `[]` with a `0`. Nothing else.

### 2 · It already exists: `foldr`

`combine` already comes with Haskell, and it's called `foldr`. With it, the three functions we were left with fit in one line each:

| Function | With `foldr` | Replaces `:` with | Replaces `[]` with |
|---|---|---|---|
| `total` | `foldr (+) 0` | `+` | `0` |
| `allTrue` | `foldr (&&) True` | `&&` | `True` |
| `len` | `foldr (\_ n -> 1 + n) 0` | “one more” | `0` |

Look at how the types fit together in the one for `allTrue`:

```haskell
allTrue :: [Bool] -> Bool
allTrue bs = foldr (&&) True bs

main :: IO ()
main = print (allTrue [True, False, True])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-2.json","evaluador":{"tipos":"allTrue"},"config":{"etiqueta":"types","idea":"The joining function receives two things: a car and what the rest gives.","titulo":"The types in allTrue"}}
```

The first piece is the type of `foldr` when everything is a `Bool`. In general:

```text
foldr :: (a -> b -> b) -> b -> [a] -> b
```

The joining function, `(a -> b -> b)`, receives a car, of type `a`, and **what the rest gives**, of type `b`. And it returns something else of type `b`. The `b` in the middle is the value for the empty list.

:::{note} If you ask GHCi
`:type foldr` answers `Foldable t => (a -> b -> b) -> b -> t a -> b`. The `t a` means that `foldr` works for more things than lists. For now, read it as `[a]`. In chapter 14 you'll see what `Foldable` is.
:::

Even `map` and `filter` are folds. `map f` replaces each hook with “apply `f` to the car and hook it on”, and leaves the `[]` as it was:

```text
map f xs = foldr (\x r -> f x : r) [] xs
```

You'll do `filter` yourself in exercise 5.

### 3 · From the left: the calculator

`foldl` does what the calculator does: it starts at `z` and joins each car with what it has so far, from left to right.

```text
foldl f z []       = z
foldl f z (x : xs) = foldl f (f z x) xs
```

It's the accumulator from chapter 5: `f z x` is what you have so far, and it's passed on to the next step.

:::{tip} Predict
Remember `sumWith`, from chapter 5. Will the calculator be adding at each step?
:::

```haskell
main :: IO ()
main = print (foldl (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-3.json","config":{"etiqueta":"foldl","idea":"What the calculator has so far isn't added up: it's written down, longer and longer.","titulo":"The calculator that doesn't calculate","entera":true}}
```

That's laziness again. Nobody asks for the value of what you have so far until the end, so it isn't added up: it's **written down**. `0 + 12`, then `0 + 12 + 7`… When it gets to the empty list, there's a calculation as long as the whole list, and only then is it done.

It's like a cashier who, instead of keying into the calculator, keeps writing the receipts down on a piece of paper. With four receipts that's fine. With ten million, the paper is enormous.

### 4 · When the order matters

With addition, `foldr` and `foldl` give the same result: it makes no difference whether you group `12 + (7 + 30)` or `(12 + 7) + 30`. With subtraction it does.

:::{tip} Predict
What does each one give? Write the calculations with parentheses before you look.
:::

```haskell
main :: IO ()
main = print (foldr (-) 0 [1, 2, 3], foldl (-) 0 [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-4.json","config":{"etiqueta":"the order","idea":"Watch where the parentheses end up in each one.","titulo":"Subtracting from the right and from the left","entera":true}}
```

`foldr` does `1 - (2 - (3 - 0))`, which is 2. `foldl` does `((0 - 1) - 2) - 3`, which is −6. Subtraction isn't **associative**: where the parentheses go changes the result. And it also matters whether the 0 goes at the right end or at the left end.

### 5 · The calculator that does calculate: `foldl'`

For the calculator to add at each step, you have to force it. That's what `seq` does: `seq a b` has the same value as `b`, but before going on it **forces `a` to be calculated**.

`foldl'` (with an apostrophe, which is read “foldl prime”) is `foldl` with a `seq`. It's in the module `Data.List`:

```text
foldl' f z []       = z
foldl' f z (x : xs) = let z' = f z x in seq z' (foldl' f z' xs)
```

:::{tip} Predict
What will happen now to the number the calculator is keeping?
:::

```haskell
import Data.List (foldl')

main :: IO ()
main = print (foldl' (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-5.json","config":{"etiqueta":"foldl'","idea":"Now what you have so far is always a number: 12, 19, 49, 54.","titulo":"The calculator that really adds","entera":true}}
```

Now, at each step, what you have so far is a number, and not a pending calculation.

Does it make a difference? With ten million numbers, compiled without optimizing, like all the programs in this book, `foldl (+) 0` ended up taking about 600 MB of memory. `foldl' (+) 0` never went over 44 KB: more than ten thousand times less. With `ghc -O`, GHC notices and fixes `foldl` by itself. But it's better not to depend on that: `foldl'` puts what you want in writing.

### 6 · Which one should I use?

- **`foldr`**, when the result is a list, or when the joining function can **stop early**, like `&&` (you'll see it in section 7).
- **`foldl'`**, to accumulate a number or a small value: the calculator.
- **`foldl`**, almost never: it does the same as `foldl'`, but with the enormous piece of paper.

And many functions in the library are already folds: `sum`, `product`, `and`, `or`, `length`, `maximum`. When you write a recursion with one case for `[]` and another for `x : xs`, ask yourself whether it might be a fold.

::::{div}
:class: afondo
### 7 · Folding a train that never ends

`foldr` starts from the right… and an infinite list has no right end. Can it be folded?

```haskell
allTrue :: [Bool] -> Bool
allTrue bs = foldr (&&) True bs

main :: IO ()
main = print (allTrue (map (< 3) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-folding-6.json","config":{"etiqueta":"in depth","idea":"Notice the step where False && appears: the rest of the train isn't looked at anymore.","titulo":"All less than 3"}}
```

It prints `False` and finishes. “Starting from the right” only describes how the parentheses end up. In fact, `foldr` starts from **the left**: `1 < 3 && (what the rest gives)`. And `&&` looks first at what's on its left. If it's `True`, it needs the rest; if it's `False`, it already knows the answer and the rest is never calculated. It's the pattern `False && _ = False` from chapter 4.

With `foldl` this wouldn't work: it has to get to the end of the list to return anything, and this list has no end.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| From the right | `foldr (+) 0 receipt` | Not built in | `receipt.foldr (· + ·) 0` |
| From the left | `foldl' (+) 0 receipt` | `reduce(lambda acc, x: acc + x, receipt, 0)` | `receipt.foldl (· + ·) 0` |
| The sum | `sum receipt` | `sum(receipt)` | `receipt.sum` |
| Subtracting: `[1, 2, 3]` from 0 | 2 from the right, −6 from the left | −6 | 2 and −6, with `Int` |
| What you have so far | It's written down, except with `foldl'` | It's calculated at each step | It's calculated at each step |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `reduce` is in the module `functools`, and it folds from the left. A `for` loop with `total = total + x` is the same thing written by hand.
:::

## Connections

- **History.** In 1962, Kenneth Iverson published *A Programming Language*, the book the language APL came from. **Reduction** already appeared there: `+/x` is the sum of the items of `x`, `×/x` is their product. He tells the story himself [in this essay](https://www.jsoftware.com/papers/APLPersonalView1.htm). It's the *reduce* in MapReduce, from the previous chapter.
- **Mathematics.** Σ sums and Π products are folds, with 0 and 1 as their initial values. When the operation is associative and the initial value is neutral, as in addition with 0, `foldr` and `foldl` give the same result. And Horner's method, for going from digits to a number, is a `foldl'`: you'll do it in exercise 8.
- **A bank account.** The balance is a fold from the left over the transactions, starting with the initial balance. Each transaction is combined with what was there before. The bank, of course, uses the calculator that does calculate.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/closures","texto":"“The mother of them all”: there sum, count, max, any and all are cases of fold, which folds from the left and calculates at each step."},
{"libro":"python","ruta":"/chapters/going-through-lists","texto":"The accumulator total = total + grade in a for loop is a foldl written by hand, with the trace table in plain sight."},
{"libro":"lean","ruta":"/capitulos/induccion","texto":"A proof by induction has a base case and a step, like foldr: a value for [] and a way of joining."}
]}
```

## What is still missing

In this chapter and the previous one you've written things like these:

```text
allTrue bs = foldr (&&) True bs
shout text = map toUpper text
map (\x -> double (x + 1)) receipt
```

In the first two, the last argument appears on both sides of the `=`, doing nothing. And in the types viewer, `foldr (&&) True` already had a type, `[Bool] -> Bool`, before receiving the list. Do you need to write `bs`? Can you give a function **only some** of its arguments?

And the lambda on the third line only says “first add one, then double”. Can you hook two functions together, one after the other, the way you hook cars together?

## Exercises

1. **Predict.** What do `foldr (+) 0 [1, 2, 3]`, `foldr (*) 1 [1 .. 5]`, `foldr (:) [] "hello"` and `foldr max 0 [3, 9, 2]` give? First write the calculation with its parentheses.

2. **The length.** Write `len :: [a] -> Int` with `foldr` and a lambda. The lambda receives a car and what the rest gives. What does it do with the car?

3. **Any of them.** Write `anyTrue :: [Bool] -> Bool`, which says whether there's at least one `True`, with `foldr`. What does it have to give with the empty list?

4. **`map` by hand.** Write your own `apply :: (a -> b) -> [a] -> [b]` with `foldr`, without looking at section 2.

5. **`filter` by hand.** Write `keep :: (a -> Bool) -> [a] -> [a]` with `foldr`. The lambda decides whether to hook the car on or not. `if … then … else` may come in handy.

6. **In reverse.** Write `rev :: [a] -> [a]` with `foldl`. It's the accumulator from exercise 7 in chapter 6: each car is hooked **onto the front** of what you have so far.

::::{div}
:class: afondo
7. **The first one.** What does `foldr (\x _ -> x) 0 [1 ..]` give? What about `foldl (\_ x -> x) 0 [1 ..]`? Explain why one finishes and the other doesn't.

8. **From digits to a number.** Write `number :: [Int] -> Int`, which turns `[2, 0, 2, 6]` into `2026`, with `foldl'`. What you have so far is multiplied by 10 and the new digit is added to it. Why does it have to be from the left?
::::

## Answers

1. `1 + (2 + (3 + 0))` is 6. `1 * (2 * (3 * (4 * (5 * 1))))` is 120. `'h' : ('e' : ('l' : ('l' : ('o' : []))))` is `"hello"`: replacing each hook with another hook leaves the list the same. `max 3 (max 9 (max 2 0))` is 9.

2. The car doesn't matter: each one adds one.

   ```text
   len :: [a] -> Int
   len xs = foldr (\_ n -> 1 + n) 0 xs
   ```

3. With the empty list, `False`: there isn't any `True`.

   ```text
   anyTrue :: [Bool] -> Bool
   anyTrue bs = foldr (||) False bs
   ```

4. Each hook is replaced with “apply `f` and hook it on”:

   ```text
   apply :: (a -> b) -> [a] -> [b]
   apply f xs = foldr (\x r -> f x : r) [] xs
   ```

5. If the car satisfies the rule, it's hooked on. If not, you leave just what the rest gives:

   ```text
   keep :: (a -> Bool) -> [a] -> [a]
   keep p xs = foldr (\x r -> if p x then x : r else r) [] xs
   ```

6. What you have so far is the list, already turned around:

   ```text
   rev :: [a] -> [a]
   rev xs = foldl (\done x -> x : done) [] xs
   ```

   With `[1, 2, 3]` it gives `[3,2,1]`. Look at the order in the lambda: in `foldl`, what you have so far goes first and then the car. In `foldr`, it's the other way around.

::::{div}
:class: afondo
7. `foldr (\x _ -> x) 0 [1 ..]` gives 1: the lambda doesn't use what the rest gives, so the rest is never calculated. `foldl (\_ x -> x) 0 [1 ..]` doesn't finish: `foldl` only returns something when it gets to the end of the list, and this one has no end. Meanwhile, it keeps writing down what it has so far: with a limit of 500 MB, it ran out of memory in less than five seconds.

8. It's Horner's method:

   ```text
   number :: [Int] -> Int
   number cs = foldl' (\n c -> 10 * n + c) 0 cs
   ```

   `((((0 * 10 + 2) * 10 + 0) * 10 + 2) * 10 + 6)` is 2026. It has to be from the left because the first digit is the one that's multiplied by 10 the most times. From the right, the digit multiplied the most times would be the last one.
::::
