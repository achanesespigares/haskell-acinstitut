---
title: "When laziness is expensive"
subtitle: The dishes in the sink
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

After lunch there are three plates left. “I'll wash them later.” No harm done: they fit in the sink, and washing them later takes as much work as washing them now.

On Sunday twelve people are coming to lunch. After the appetizers, the main course, dessert, and coffee, the sink is full, so is the counter, and there's no room left to prepare anything. Doing the dishes at the end takes as much work as doing them as you go, but until then you can't use the kitchen.

And there's a second way of filling up the kitchen: leaving the big pot on the counter, even though it's already clean, “in case we need it again”.

## The question

The previous chapter ended with `fibs` and `primes`, which keep in memory everything somebody has asked for. And chapter 16 left a whole column of “what you lose” with laziness up in the air.

When is it expensive? How do you find out where the memory is being used? And how do you fix it?

## The idea

:::{important} A space leak
A program has a **space leak** when it takes up much more memory than it needs to. The memory isn't lost: the program releases it at the end. But until then, nobody else can use it. With laziness, this happens for two reasons:

- **unwashed dishes**: calculations written down that nobody opens in time, longer and longer;
- **the pot on the counter**: data that has already been used, but that somebody is still holding on to because they're going to need it later.
:::

Both are measured in the same way. All the numbers in this chapter come from compiling with `-rtsopts` and running with `+RTS -s`, the same way as the ones in chapter 8: when it finishes, the program tells you the largest amount of memory it ever had in use (`maximum residency`).

## Building it

### 1 · Unwashed dishes

In chapter 5, the accumulator was the way to leave no work pending for the way back. And there was a warning there: in Haskell, laziness spoils it.

:::{tip} Predict
`acc` carries the sum. What number does it carry after two passes?
:::

```haskell
addUp :: Int -> [Int] -> Int
addUp acc []       = acc
addUp acc (x : xs) = addUp (acc + x) xs

main :: IO ()
main = print (addUp 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-space-leaks-1.json","config":{"etiqueta":"unwashed","idea":"Nobody looks at acc until the end, so the addition isn't done: it's written down.","titulo":"The accumulator that doesn't accumulate"}}
```

No number at all. `acc` is `0 + 12`, then `0 + 12 + 7`… To choose an equation you have to look at the list, but **nobody looks at `acc`**, so its box is never opened. It's the `foldl` from chapter 8, written by hand.

With ten million numbers, this program ended up using **604 MB** and took 2.1 seconds.

### 2 · A `!`

All you have to do is say that `acc` must be opened each time. A `!` in front of a name, in a pattern, means: **before choosing this equation, calculate this from the outside**.

:::{tip} Predict
Only two characters change. What does `acc` carry now on each pass?
:::

```haskell
addUp :: Int -> [Int] -> Int
addUp !acc []       = acc
addUp !acc (x : xs) = addUp (acc + x) xs

main :: IO ()
main = print (addUp 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-space-leaks-2.json","config":{"etiqueta":"with !","idea":"Before choosing an equation, the ! forces the addition waiting in acc to be done.","titulo":"Doing the dishes as you go","notas":{"3":"This is the <code>!</code> on <code>acc</code>: to choose an equation, first the addition waiting in it has to be done."}}}
```

Now `acc` is always a number: 12, 19, 49, 54. With ten million, **44 KB** and 0.13 seconds: fourteen thousand times less memory and sixteen times faster.

The `!` is a shorter way of writing a `seq`. This version does the same thing:

```text
addUp acc (x : xs) = let acc' = acc + x in seq acc' (addUp acc' xs)
```

Patterns with `!` are called **bang patterns**. In GHC 9.14 they just work, because they come with **GHC2021**, the set of extensions GHC uses by default; in older versions you had to ask for them with `{-# LANGUAGE BangPatterns #-}` on the first line.

### 3 · The pair, again

Exercise 7 in chapter 16 left us an average with `foldl'` that went up to 840 MB. `foldl'` opens what the calculator carries, but only **from the outside**: it sees a pair and stops.

:::{tip} Predict
`foldl'` does a `seq` on each pass. Do the numbers inside the pair get added up?
:::

```haskell
import Data.List (foldl')

step :: (Double, Double) -> Double -> (Double, Double)
step (s, n) x = (s + x, n + 1)

divide :: (Double, Double) -> Double
divide (s, n) = s / n

average :: [Double] -> Double
average xs = divide (foldl' step (0, 0) xs)

main :: IO ()
main = print (average [4, 6, 8])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-space-leaks-3.json","config":{"etiqueta":"pair","idea":"seq opens the pair, and inside it the calculations keep growing.","titulo":"A pair of unwashed dishes"}}
```

No. `seq` sees `(0 + 4, 0 + 1)`, which from the outside is already a pair, and it's happy with that. Inside, `0 + 4 + 6 + 8` and `0 + 1 + 1 + 1` grow as before.

With a `!` on each half of the pattern, `step` opens what it's given before adding anything:

```haskell
import Data.List (foldl')

step :: (Double, Double) -> Double -> (Double, Double)
step (!s, !n) x = (s + x, n + 1)

divide :: (Double, Double) -> Double
divide (s, n) = s / n

average :: [Double] -> Double
average xs = divide (foldl' step (0, 0) xs)

main :: IO ()
main = print (average [4, 6, 8])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-space-leaks-4.json","config":{"etiqueta":"pair with !","idea":"Each time it goes into step, the pair gets washed: there's never more than one calculation pending.","titulo":"The pair, washed","notas":{"7":"These are the <code>!</code>s in <code>step</code>: before adding the 6, the addition the pair was carrying is done."}}}
```

There's never more than one calculation pending in each half. With ten million numbers, **44 KB**.

### 4 · The pot on the counter

This average looks like the most natural one:

```text
average :: [Double] -> Double
average xs = sum xs / fromIntegral (length xs)
```

It has no accumulators or pairs, and even so, with `[1 .. 1e7]`, it ends up using **257 MB**. Where does all that memory go?

`sum` goes through the list and makes it as it goes, car by car. Normally, each car that has already been added up could be thrown away: nobody else needs it. But here somebody does: `length` is going to go through **the same list** later. So the entire list, ten million cars, stays in memory until `length` goes through it. It's the clean pot on the counter, just in case.

The viewer can't show this: it always keeps everything that's calculated, because it's there for you to look at. The measurement does show it. And the fix is to go through the list **once**, with the washed pair from section 3: **44 KB**.

### 5 · Counting with `Data.Map.Strict`

In chapter 15, when counting words, the map stored `("the", 1 + 1)` without adding it up. With four words, that's nothing. With a million words, of ten different kinds, each key ends up storing a sum of a hundred thousand ones, all written down: **44 MB**.

`Data.Map.Strict` has the same functions, but it calculates each value (from the outside) before storing it. Only the `import` changes:

```text
import qualified Data.Map.Strict as Map
```

With the same million words, **44 KB**. For counting, it's always the right one.

### 6 · What about `-O`?

All the programs in the book are compiled without optimizing. With `ghc -O`, GHC does a **strictness analysis**: it looks for the calculations that are sure to be opened and does them on the spot, without writing them down. Measured, with ten million numbers or a million words:

| Program | Without `-O` | With `-O` |
|---|---|---|
| `addUp` without `!` (section 1) | 604 MB | 44 KB |
| `addUp` with `!` (section 2) | 44 KB | 44 KB |
| `sum xs / length xs` (section 4) | 257 MB | 235 MB |
| One pass with `!` | 44 KB | 44 KB |
| Counting with `Data.Map` | 44 MB | 25 MB |
| Counting with `Data.Map.Strict` | 44 KB | 44 KB |

`-O` fixes the first one: it sees that the sum is going to be needed at the end and does it on each pass. It doesn't fix the other two. The list in section 4 **is needed** twice, and no analysis can change that. And a lazy map can store calculations that perhaps nobody will open: GHC can't know that you are going to print them.

That's why it's better to put it in writing: a `!`, one pass, `Data.Map.Strict`. That way you don't depend on the compiler guessing it.

### 7 · Opening all the way: `deepseq`

`seq` and `!` open from the outside. Sometimes you need to open **everything**: all the cars in a list and everything each one carries. For that there's the module `Control.DeepSeq`, which comes with GHC:

| | It opens | `[broken]` |
|---|---|---|
| `seq x y` | `x` from the outside | `seq [broken] 5` gives `5` |
| `force x` | all of `x` | ``force [broken] `seq` 5`` stops |
| `f $!! x` | all of `x`, before passing it to `f` | |

It's used rarely, and with care: opening a list of ten million all the way means having all of it in memory. It's useful, above all, when you have to be sure that something is calculated **now**, and not whenever somebody happens to look at it: before measuring how long it takes, or before closing a file you've read from (chapter 19).

::::{div}
:class: afondo
### 8 · Seeing where the memory goes

`+RTS -s` tells you **how much** memory is used. To find out **what it's used for**, you can ask for a profile: `+RTS -hT` writes down, every so often, how much memory each kind of thing takes up, in a file called `program.hp`. You don't have to compile in any special way, only with `-rtsopts`:

```text
ghc -rtsopts program.hs
./program +RTS -hT -i0.02
```

When memory use was at its highest, this is what was in memory:

| Program | What takes up the most |
|---|---|
| `sum xs / length xs` | `:` (60%) and `D#` (40%) |
| Counting with `Data.Map` | `THUNK` (more than 90%) |

In the first one, the memory is **cars** (`:`) and **numbers with decimals** (`D#`): the entire list, the pot. In the second, it's **closed boxes** (`THUNK`, the technical name from chapter 16): the unwashed dishes. Each leak leaves its mark, and the profile shows it. `hp2ps`, which comes with GHC, turns the file into a chart.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| An accumulator that writes down the addition | It happens, if nobody opens it | It doesn't happen: each addition is done right away | It doesn't happen: each addition is done right away |
| The average with the entire list | 257 MB | 329 MB with a list of ten million | |
| The average in one pass | 44 KB with `!` | Almost nothing, with a loop | |
| Going through it twice | The list stays in memory | A generator gets used up: `len(list(g))` after `sum(g)` gives 0 | |

Checked with GHC 9.14.2 and Python 3.13 (with `tracemalloc`). In Lean and in Python, a function's arguments are calculated before the function is called (chapter 16), so calculations don't get written down; but an entire list takes up what it takes up in any language.
:::

## Connections

- **History.** The name *space leak* is already in the title of a 1987 paper by Philip Wadler, *Fixing some space leaks with a garbage collector* (*Software: Practice and Experience*), which proposed fixing some of them in the garbage collector. Neil Mitchell explains them with examples similar to the ones in this chapter, a sum and an average, in *Leaking Space* (*ACM Queue*, 2013), and he distinguishes them from memory leaks: there the memory is never released; here it's released, but late.
- **Strictness analysis.** What `-O` does in section 6 has a long history in GHC. The paper by Simon Peyton Jones, Peter Sestoft, and John Hughes on GHC's analyzer starts by saying that any decent compiler for a lazy language has to have one.
- **The price of laziness.** In the Connections of chapter 16, laziness was Hughes's glue. This chapter is the bill: the glue is almost always free, and when it isn't, a measurement shows it and one character fixes it.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/medir","texto":"“Usually, about twenty minutes”: measuring many times before having an opinion. And there the compiler skips the work that nobody looks at: laziness nobody asked for."},
{"libro":"julia","ruta":"/chapters/performance","texto":"@time says how long it takes and how much memory it asks for. And memoization stores results so as not to calculate them again, like fibs: in exchange for memory."},
{"libro":"sql","ruta":"/chapters/performance","texto":"With little memory (work_mem), PostgreSQL has to change its plan: in a query, memory counts too."}
]}
```

## What is still missing

So far, everything the book has done has been calculating: giving values, opening boxes when they were needed, and at the end, `print`. But `print` isn't like the other functions. It doesn't give a value: it **does something**. It prints in the terminal. And the order in which you print things matters: it does make a difference which line goes first.

If Haskell opens the boxes whenever it wants, how does it make sure that printing, reading, and saving happen in the right order?

## Exercises

1. **Counting in a hurry.** Write `count :: Int -> [a] -> Int`, the length of a list with an accumulator that doesn't write calculations down. What does `count 0 "word"` give?

2. **Where does the `!` go?** Does putting the `!` on the car, `addUp acc (!x : xs) = addUp (acc + x) xs`, fix the leak in section 1?

3. **Without `!`.** Write the `addUp` from section 2 with `seq` instead of `!`.

4. **One pass.** Write `minMax :: [Int] -> (Int, Int)`, the smallest and the largest of a list that isn't empty, in a single pass and without writing calculations down. What does it give with `[3, 1, 4, 1, 5, 9, 2, 6]`?

5. **Lazy or strict.** What does `Map.size (Map.fromList [("a", broken)])` give with `Data.Map`? What about `Data.Map.Strict`?

6. **How far they open.** Which ones stop: `seq (Just broken) 5`, ``force (Just broken) `seq` 5``, ``force (3, [1, 2]) `seq` 5``?

::::{div}
:class: afondo
7. **The mark it leaves.** If a program's profile is almost all `THUNK`, what kind of leak is it: unwashed dishes or the pot on the counter? What if it's almost all `:`?

8. **What `-O` doesn't fix.** Why does `-O` fix the `addUp` from section 1 and not the average from section 4?
::::

## Answers

1. With a `!` on the accumulator:

   ```text
   count :: Int -> [a] -> Int
   count !n []       = n
   count !n (_ : xs) = count (n + 1) xs
   ```

   `count 0 "word"` gives `4`.

2. No. The cars are already made, and what's being written down is `acc`. Measured with ten million: the same 604 MB. The `!` has to go where the calculation is being written down.

3. With a `let` and a `seq`:

   ```text
   addUp :: Int -> [Int] -> Int
   addUp acc []       = acc
   addUp acc (x : xs) = let acc' = acc + x in seq acc' (addUp acc' xs)
   ```

4. With `foldl'` and a washed pair:

   ```text
   minMax :: [Int] -> (Int, Int)
   minMax (x : xs) = foldl' step (x, x) xs
     where
       step (!a, !b) y = (min a y, max b y)
   ```

   It gives `(1,9)`.

5. With `Data.Map`, `1`: to count the keys you don't need to open the values. With `Data.Map.Strict`, it stops: `fromList` opens each value before storing it, and it opens `broken`.

6. Only the second one. `seq (Just broken) 5` gives `5`, because it only looks at the `Just`. `force (Just broken)` also opens what's inside, and it stops. `force (3, [1, 2])` opens everything, but everything can be calculated: it gives `5`.

::::{div}
:class: afondo
7. `THUNK` means closed boxes: unwashed dishes, calculations written down (like the lazy map). Almost all `:` means cars that somebody is holding on to: the pot on the counter (like the average in two passes).

8. In `addUp`, the result needs `acc` for sure, so doing the addition on each pass gives the same and takes up less: GHC sees it and does it. In the average, the list is needed twice, for `sum` and for `length`. No analysis can throw away what's still going to be used. You have to change the program: one pass.
::::
