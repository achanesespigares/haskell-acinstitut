---
title: "Laziness"
subtitle: The moving boxes
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You arrive at your new home with forty closed boxes. Each one has its label: “kitchen”, “books”, “winter clothes”.

On the first night you don't open them all. You open the kitchen one when you need a frying pan. The one with the winter clothes waits until November, and one or two stay closed for years, until the next move.

A box that's open stays open: the second time you look for the frying pan, there's nothing left to open. And sometimes, when you open a big box, there are smaller ones inside, closed too. To find out what's in the big one, you just have to open it; the ones inside can wait.

## The question

The previous chapter ended with a list of places where Haskell waited. A `1 + 1` that stayed inside a map without being added up. A `broken` that didn't stop anything as long as nobody used it. A `foldl` that filled hundreds of megabytes with calculations written down but not done.

Who decides when something is calculated? And what do you gain, and what do you lose, by waiting?

## The idea

:::{important} Closed boxes
An expression that hasn't been calculated yet is a **closed box**: inside is the calculation that would have to be done. Its technical name is *thunk*. Haskell opens a box **when somebody needs it** to go on, opens it **just enough**, and opens it **once**: after that, what was inside stays in plain view.
:::

That's **laziness**. It isn't a trick you switch on: it's the normal way of calculating in Haskell. Everything you've seen in this book was calculated like this.

In the viewer's memory, a closed box is one that's **pending**, with the calculation written inside. When it's opened, it gets a value.

## Building it

### 1 · What nobody asks for

:::{tip} Predict
`broken` is the division by zero from chapter 1. Now it goes inside a pair. Will the program stop?
:::

```haskell
main :: IO ()
main = print (fst (3, broken))

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-1.json","config":{"etiqueta":"nobody asks","idea":"fst keeps the first item of the pair. Look at broken's box in memory.","titulo":"A box nobody opens"}}
```

It prints `3` and finishes. `fst` only looks at the first half of the pair, and `broken`'s box is never opened.

In chapter 1, `broken` was defined and nobody used it. Here it's **inside** the calculation, in the middle of a pair that does get used, and it isn't opened either. Being in the program isn't enough: somebody has to **need** it.

### 2 · From the outside

:::{tip} Predict
A list with two cars: the first one is `broken`. Can `length` count them?
:::

```haskell
main :: IO ()
main = print (length [broken, 2])

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-2.json","config":{"etiqueta":"from the outside","idea":"length looks at how many cars there are. Does it ever look at what each one carries?","titulo":"Counting without opening"}}
```

`2`. To count cars you don't need to know what they carry. The equation `length (_:xs) = 1 + length xs` says so with its underscore: the car is counted, but nobody looks inside.

Knowing **what shape a piece of data has from the outside**, without knowing what's inside, is opening only the big box: seeing whether a list is `[]` or `x : xs`, whether a `Maybe` is `Just` or `Nothing`. It's the minimum you need to choose an equation. It has a long technical name, which appears in every Haskell book: **weak head normal form**. Here we'll say something shorter: **from the outside**.

GHCi lets you look at the boxes without opening them. The command `:sprint` shows a name just as it is in memory, and prints `_` where there's a closed box:

```text
ghci> let xs = map (* 2) [1 .. 5] :: [Int]
ghci> :sprint xs
xs = _
ghci> length xs
5
ghci> :sprint xs
xs = [_,_,_,_,_]
ghci> sum xs
30
ghci> :sprint xs
xs = [2,4,6,8,10]
```

Before you use it, `xs` is a single box. `length` opens it from the outside: now there are five cars, and each one is still closed. Only `sum`, which has to add up the numbers, opens all five.

### 3 · Who opens the boxes?

:::{tip} Predict
`map double` has three numbers to double, and `first` keeps one. How many times is `double` calculated?
:::

```haskell
double :: Int -> Int
double x = 2 * x

first :: [Int] -> Int
first (x : _) = x

main :: IO ()
main = print (first (map double [1, 2, 3]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-3.json","config":{"etiqueta":"the chain","idea":"first needs to know whether the list has a first car. What does map have to do to answer?","titulo":"The chain of questions"}}
```

Just once. `double 2` and `double 3` don't even get written: `map double [2, 3]` disappears without being opened.

Look at the chain, from the outside in:

1. To print, `print` needs the number.
2. To give the number, `first` has to choose an equation: it needs to know whether its list is `x : _`.
3. To answer, `map` has to check whether `[1, 2, 3]` is empty. It isn't: it gives `double 1 : map double [2, 3]`, and stops there.
4. `first` can choose now, and keeps `double 1`.
5. `print` still needs a number: now `double 1` is opened.

In chapter 4 you saw half of the secret: **patterns force things to be calculated**. This is the other half: it takes somebody outside to get the patterns started. At the beginning of the chain there's always `main`. Printing something forces it to be calculated, and that question goes down from function to function until it gets to the box that's needed. What isn't in the chain isn't opened.

Here's what opens boxes:

- a **pattern** that has to choose an equation, and `case`, which is the same thing written another way;
- a **calculation with numbers**: `+` needs both numbers to add them;
- **printing** the result, with `print`;
- and `seq`, which is used for exactly that (section 5).

### 4 · A homemade `if`

In almost every language, `if` can't be a function like any other. A function calculates all its arguments before it starts, so an `if` made as a function would calculate both branches, including the one that isn't needed.

In Haskell, it can be:

:::{tip} Predict
`myIf` is a normal function, with two equations. One of its branches is `broken`. Will it stop?
:::

```haskell
myIf :: Bool -> a -> a -> a
myIf True  a _ = a
myIf False _ b = b

main :: IO ()
main = print (myIf (3 > 2) 10 broken)

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-4.json","config":{"etiqueta":"myIf","idea":"To choose an equation, myIf needs its first argument. Does it ever need the third one?","titulo":"An if that's a function"}}
```

`10`. To choose an equation it needs to know whether `3 > 2` is true, and that's calculated. The branches are passed in closed, and only the chosen one is opened.

`&&` and `||` are written like that in the library, as normal functions: `False && _ = False`. That's why they don't look at the second part when the first one already decides. In Python, `and`, `or`, and `if` are **special words** of the language, precisely so that they can do that; a Python function of your own couldn't.

### 5 · Opening by hand: `seq`

In chapter 8, `seq a b` forced `a` to be calculated before giving `b`. But how much of `a` does it calculate?

:::{tip} Predict
`box` is a `Just` with `broken` inside. Will `seq box 5` stop?
:::

```haskell
box :: Maybe Int
box = if 3 > 2 then Just broken else Nothing

main :: IO ()
main = print (seq box 5)

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-5.json","config":{"etiqueta":"seq","idea":"seq opens the closed box named box. Look in memory at what's still closed inside it.","titulo":"Opening only from the outside","notas":{"5":"Calculated from the outside: it's a <code>Just</code>. What's inside, <code>broken</code>, is still closed."}}}
```

`5`. `seq` opened `box`: it did the `if` and saw that it's a `Just`. And it stopped there. `broken`, inside the `Just`, is still closed.

`seq` calculates **from the outside**, like `length`. With `seq broken 5`, on the other hand, the program stops with `divide by zero`: what `broken` is from the outside is the division itself.

That's why `foldl'` fixed the calculator in chapter 8, which carried a number, but doesn't fix one that carries a pair: it opens the pair and leaves the calculations inside closed. You'll see it in exercise 7.

### 6 · What you gain and what you lose

| You gain | You lose |
|---|---|
| No work is done that nobody uses (sections 1 and 3). | Each closed box takes up memory while it waits: the 600 MB of `foldl` in chapter 8. |
| `myIf`, `&&`, and `\|\|` are normal functions, which anybody can write. | It's harder to know **when** each thing happens: the order of the calculations isn't the order of the text. |
| You can separate whoever **produces** the data from whoever **decides how much** of it to use. | An error shows up where the box is opened, not where the calculation was written. |

The first column is taken to its extreme in chapter 17, with lists that never end. The second has a chapter of its own: chapter 18.

::::{div}
:class: afondo
### 7 · A box is opened once

The third rule in the idea says that a box is opened **once**. You can see it with a name that's used twice:

```haskell
double :: Int -> Int
double x = 2 * x

xs :: [Int]
xs = map double [1, 2, 3]

main :: IO ()
main = do
  print (length xs)
  print (sum xs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-laziness-6.json","config":{"etiqueta":"in depth","idea":"Look at xs in memory after length, and again after sum. It's the same thing :sprint showed.","titulo":"Open once, open forever","notas":{"14":"In memory, xs already has its three cars, and all three are still closed.","16":"map doesn't work again: the list was already made."}}}
```

`3` and `12`. After `length`, `xs` has three closed cars in memory. `sum` doesn't do the `map` again: the cars are already there, and it only opens what they carry. At the end, `xs` is `[2,4,6]`, just as with `:sprint`.

This way of calculating, with boxes that are opened once and shared, is called *call-by-need*. Without the third rule it would be *call-by-name*: every time `xs` was used, the `map` would be done again.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| A function's arguments | They go in **without being calculated** | They're calculated **before** the call | They're calculated **before** the call |
| A homemade `myIf`, with a broken branch | `myIf True 10 broken` gives `10` | `myIf(True, 10, 7 // 0)` gives `ZeroDivisionError` | The broken branch is calculated anyway |
| `if`, “and”, “or” | Normal functions | Special words: `if`, `and`, `or` | Special: `if`, `&&`, `\|\|` |
| Waiting on purpose | It's the default | Generators, with `yield` | `Thunk` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Lean, `7 / 0` is `0` and there's no error, so the test was done with a branch that prints a message when it's calculated: with a function of your own, the message appears; with `if`, it doesn't.
:::

## Connections

- **History.** The idea of opening each box once and sharing it comes from Christopher Wadsworth, in his doctoral thesis at Oxford (1971). In 1976, two papers came out almost at the same time: *A lazy evaluator*, by Peter Henderson and James H. Morris, and *CONS should not evaluate its arguments*, by Daniel P. Friedman and David S. Wise. Both proposed that the function that builds lists shouldn't calculate its arguments. The first one sums up laziness in two rules: do a step only when it's needed, and never do the same step twice.
- **Why Haskell is lazy.** At the end of the 1980s there were more than a dozen similar lazy functional languages, and Haskell was created to bring them together into one. The most quoted argument in favor of laziness is John Hughes's, in *Why Functional Programming Matters* (written in 1984, published in 1989): laziness works as **glue**, so that the program that produces the data can be separated from the one that decides how much is needed.
- **Mathematics.** If you write ⊥ (“bottom”) for a calculation that doesn't end well, like `broken`, a function is **strict** when it gives ⊥ if you give it ⊥. `fst` isn't strict in the second half: `fst (3, ⊥) = 3`. `length` isn't strict in the items. `+` with numbers is strict in both of its arguments. That's why `0 * broken` stops in Haskell, although on paper nobody would calculate something that's multiplied by zero.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"python","ruta":"/chapters/functions-as-values","texto":"Generators: when you call them nothing runs, and they hand over the values one at a time, each time you ask for the next one."},
{"libro":"rust","ruta":"/capitulos/closures","texto":"The fairground attendant and the lazy iterators: if only three are needed in the end, no work is done for the rest."},
{"libro":"sql","ruta":"/chapters/views","texto":"A view doesn't store rows, but the query, and runs it every time somebody names it: it waits, as here, but it doesn't keep what it calculated."},
{"libro":"cpp","ruta":"/chapters/algorithms","texto":"The prompter, who whispers the next line only when it's needed: there laziness is something views do, and everything else is calculated on the spot."}
]}
```

## What is still missing

In section 3, `map double` had three numbers and only one was doubled: `first` decided how many were needed. If it's always somebody else who decides, does the list need to **end**?

Can a program store a list that never ends, and use only the piece it needs?

## Exercises

1. **The second one.** What do `snd (broken, 4)` and `length [broken, broken, broken]` give?

2. **Empty?** Does `print (null [broken])` stop the program? What does it print?

3. **One, all.** What do `take 1 (map double [1, 2, broken])`, `length (map double [1, 2, broken])`, and `sum (map double [1, 2, broken])` give?

4. **Something true.** With `anyTrue = foldr (||) False`, what does `anyTrue [3 > 2, broken == 0]` give? What about `anyTrue [broken == 0, 3 > 2]`?

5. **How far `seq` goes.** Which of these stop: `seq (broken, 1) 5`, `seq [broken] 5`, `seq (broken + 1) 5`?

6. **Looking without opening.** In GHCi, after `let xs = map (* 2) [1, 2, 3, 4] :: [Int]` and after `head xs`, what does `:sprint xs` print?

::::{div}
:class: afondo
7. **The lazy pair.** This average uses `foldl'`, but with ten million numbers it ends up using hundreds of megabytes. Why? Fix it.

   ```text
   average :: [Double] -> Double
   average xs = s / n
     where
       (s, n) = foldl' step (0, 0) xs
       step (s, n) x = (s + x, n + 1)
   ```

8. **How many boxes?** `trace`, from the module `Debug.Trace`, prints a message when its box is opened. With `double x = trace "computing" (2 * x)`, how many times does `computing` appear with `print (double 5 + double 5)`? What about with `let y = double 5` and then `print (y + y)`?
::::

## Answers

1. `4` and `3`. `snd` only looks at the second half, and `length` counts cars without opening them.

2. It doesn't stop: it prints `False`. `null` only needs to know whether the list is `[]` or has a first car, and you can see that from the outside.

3. `[2]`, `3`, and the third one stops. `take 1` only asks for the first car; `length` counts them without opening them; `sum` has to add them up, and when it gets to `double broken` it opens `broken`.

4. `True`, and the second one stops. `||` is a normal function, `True || _ = True`: if the first part is already true, it doesn't look at the second. But if the first part is `broken == 0`, it has to open it to know whether it's true.

5. Only `seq (broken + 1) 5`. A pair and a list are already made from the outside, even if they have `broken` inside. `broken + 1`, from the outside, is an addition, and to do it you have to open `broken`.

6. `xs = 2 : _`. `head` opened the box from the outside (a first car and a rest) and opened the first car, because it had to be printed. The rest of the list is still a single closed box.

::::{div}
:class: afondo
7. Each time, `foldl'` opens what the calculator carries, but only **from the outside**: it sees that it's a pair and stops. Inside, `s + x` and `n + 1` keep getting written down, longer and longer, as in the `foldl` of chapter 8. What's inside has to be opened too:

   ```text
   step (s, n) x = let s' = s + x
                       n' = n + 1
                   in seq s' (seq n' (s', n'))
   ```

   Measured with ten million numbers: the first version uses up to about 840 MB; the fixed one uses 44 KB. Chapter 18 shows handier ways of saying the same thing.

8. Twice with `double 5 + double 5`: they're two different boxes, even though they say the same thing. Once with `y + y`: `y` is a single box, which is opened once and used twice. (Compiled like all the programs in the book, without `-O`. With `-O`, GHC may notice that the two calculations are the same and combine them.)
::::
