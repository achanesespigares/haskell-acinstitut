---
title: "Functions that receive functions: map and filter"
subtitle: The belt and the tool
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In a factory, bottles go by on a conveyor belt, one after another. Above the belt there's a mechanical arm. The arm knows nothing about bottles: it does whatever **the tool attached to it** does. Today you give it one that seals caps, and it seals the cap of each bottle. Tomorrow you give it another one that sticks on labels, and it labels each of them.

The belt and the arm are always the same. The only thing that changes is the tool, and it's changed in a moment.

Further along there's a gate that pushes aside the bottles that weren't filled properly. It's the same thing: the gate doesn't change, but the rule for pushing them aside does.

## The question

At the end of the previous chapter there were three functions that were **the same one**, letter for letter: `doubleAll`, `withVat` and `shout`. They went through the list in the same way, and the only thing that changed was what was done to each car.

Can you write the trip through the list **just once**, and pass in what has to be done to each car, as one more piece of data?

## The idea

Yes. In Haskell, a function is a piece of data like any other: you can give it to another function.

`map` is the belt with the arm: it goes through the list and applies the tool to each car. `filter` is the belt with the gate: it goes through the list and keeps the cars that satisfy the rule.

:::{important} Two functions that do almost everything
`map f xs` applies `f` to each item of `xs`. `filter p xs` keeps the items of `xs` that satisfy `p`. In both of them, the first thing you give is **a function**.
:::

## Building it

### 1 · What changes, as a piece of data

This is `doubleAll`, from the previous chapter:

```text
doubleAll []       = []
doubleAll (x : xs) = 2 * x : doubleAll xs
```

What changes from one function to another is `2 * x`. So you take it out: the function receives one more piece of data, `f`, which says what to do with each car. And where it said `2 * x`, it now says `f x`.

:::{tip} Predict
`apply double [12, 7, 30, 5]`. How many times will `double` be used? When, at the beginning or little by little?
:::

```haskell
double :: Int -> Int
double x = 2 * x

apply :: (Int -> Int) -> [Int] -> [Int]
apply _ []       = []
apply f (x : xs) = f x : apply f xs

main :: IO ()
main = print (apply double [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-1.json","config":{"etiqueta":"apply","idea":"At each step, f is double. And double is used car by car, when its turn comes.","titulo":"The arm with the double tool","entera":true}}
```

In the first equation, `f` isn't needed: there's nothing to do to an empty list. That's why it says `_`.

Notice something that **doesn't** happen. `apply` receives the list `[12, 7, 30, 5]` and doesn't change it: it makes another one. In Rust, giving a list to a function forces you to decide whether you **lend** it or **hand it over**. Here there's no need, because nobody can change the list they receive.

### 2 · It already exists, and it's called `map`

`apply` is so useful that it comes with Haskell, and it's called `map`. Ask GHCi for its type:

```text
ghci> :type map
map :: (a -> b) -> [a] -> [b]
```

Read it part by part:

- `(a -> b)` is **the tool**: a function that turns things of type `a` into things of type `b`.
- `[a]` is the list that goes in.
- `[b]` is the list that comes out.

The parentheses are important. They say that the first thing you give is **a whole function**, from `a` to `b`. Without them, the type would say something else (in chapter 9 you'll see exactly what).

And `a` and `b` can be different, or they can be the same. With the tool `toUpper`, which turns a letter into uppercase, letters go in and letters come out. It's in the module `Data.Char`, so you have to ask for it with `import`:

```haskell
import Data.Char (toUpper)

shout :: String -> String
shout text = map toUpper text

main :: IO ()
main = putStrLn (shout "hello")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-2.json","evaluador":{"tipos":"shout"},"config":{"etiqueta":"types","idea":"Follow the type of map: when it receives toUpper, a and b become Char.","titulo":"The types in shout"}}
```

It prints `HELLO`. Look at the third piece: `map toUpper`, still without the list, already has a type, `String -> String`. It's a function waiting for the string. You'll see this in chapter 9 too.

### 3 · Functions without a name

To add VAT to each price, you'd need a function that multiplies by 1.21. You can define it with its own name, like `double`. But if it's only going to be used once, it's handier to write it right there, **without a name**:

```text
\p -> p * 1.21
```

You read it as “each `p` becomes `p * 1.21`”. The backslash `\` looks like the Greek letter lambda, λ, and that's why these functions are called **lambdas**.

:::{tip} Predict
On the board, what happens to the lambda when a price arrives?
:::

```haskell
withVat :: [Double] -> [Double]
withVat prices = map (\p -> p * 1.21) prices

main :: IO ()
main = print (withVat [10, 4])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-3.json","config":{"etiqueta":"lambda","idea":"When the lambda receives a price, the price takes the place of p. It's the same as with double, but without a name.","titulo":"VAT, with a lambda","entera":true}}
```

There's an even shorter form for operators: **sections**. You write the operator with one of its two arguments, in parentheses, and leave a gap for the one that's missing:

| Section | It's the same as | With 20 it gives |
|---|---|---|
| `(* 2)` | `\x -> x * 2` | 40 |
| `(> 10)` | `\x -> x > 10` | `True` |
| `(10 >)` | `\x -> 10 > x` | `False` |
| `(/= 0)` | `\x -> x /= 0` | `True` |

So `withVat` can be written `map (* 1.21) prices`.

### 4 · Which cars stay: `filter`

In chapter 6 there were functions that didn't transform cars, but **chose** them: `noZeros` removed the zeros. You do the same as with `apply`: what changes is the rule, and you take it out. The rule is a function that answers `True` or `False`.

```haskell
keep :: (Int -> Bool) -> [Int] -> [Int]
keep _ [] = []
keep p (x : xs)
  | p x       = x : keep p xs
  | otherwise = keep p xs

main :: IO ()
main = print (keep (/= 0) [3, 0, 5, 0])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-4.json","evaluador":{"decide":true},"config":{"etiqueta":"filter","idea":"Look at the questions panel: each car is asked p x. If the answer is yes, the car is hooked on; if it's no, the car is skipped.","titulo":"The gate: removing the zeros","entera":true}}
```

This one already exists too, and it's called `filter`:

```text
ghci> :type filter
filter :: (a -> Bool) -> [a] -> [a]
```

The rule is `(a -> Bool)`. And the list comes out with the **same type** it went in with: `filter` doesn't change any car, it just lets some through and not others.

### 5 · Chaining, and laziness

The two can be combined. The prices above 10 euros, with VAT added:

:::{tip} Predict
First you have to filter and then multiply. Will the whole list be filtered before the multiplying starts?
:::

```haskell
prices :: [Double]
prices = [12, 7, 30, 5]

expensive :: [Double]
expensive = map (* 1.21) (filter (> 10) prices)

main :: IO ()
main = print expensive
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-5.json","evaluador":{"nombres":true},"config":{"etiqueta":"chaining","idea":"Notice when the 7 is looked at. The first price with VAT has already been calculated.","titulo":"The expensive ones, with VAT","entera":true,"notas":{"9":"The first price with VAT, 14.52, is already done. And nobody had looked at the 7 until now.","10":"<code>7 > 10</code> is false: the 7 doesn't get through the gate, and <code>filter</code> keeps looking in the rest."}}}
```

The list isn't filtered all at once first. `map` asks `filter` for **one** car. `filter` looks for the first one that satisfies the rule, the 12, and hands it over. `map` adds the VAT. And only then is the next one asked for.

It's the belt in the factory: you don't seal all the caps and then stick on all the labels. Each bottle goes through both machines, one after the other.

### 6 · Why it's better

With `map` and `filter`, the program says **what** is done, and not **how** to go through the list:

- `map` promises that **one car comes out for each one** that goes in. None get lost.
- `filter` promises that the cars that come out are **some of the ones that go in**, untouched.

Whoever reads `map` already knows all that without looking inside. And since the trip through the list is written just once, there's no room for a mistake with the empty list.

::::{div}
:class: afondo
### 7 · A train that never ends

What happens if you give `map` a list that never ends, such as `[1 ..]`?

```haskell
main :: IO ()
main = print (take 2 (map (* 10) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-6.json","config":{"etiqueta":"in depth","idea":"map only works when take asks it for a car. After two, it's over.","titulo":"Two cars from an infinite train","entera":true}}
```

It prints `[10,20]` and finishes. `map` doesn't try to go through the whole train: each time `take` asks for a car, `map` makes **one**. When `take` has two, it stops asking, and the rest of the train is never made.

With `filter` you have to be more careful. In GHCi, `filter (< 5) [1 ..]` prints `[1,2,3,4` and stays there forever: it doesn't know that no number less than 5 will come after the 4, and it keeps looking. You'll see it in exercise 8. Lists that never end have a chapter of their own: chapter 17.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Doing something to each one | `map double receipt` | `map(double, receipt)` | `receipt.map double` |
| Keeping some of them | `filter (> 10) receipt` | `filter(lambda x: x > 10, receipt)` | `receipt.filter (· > 10)` |
| Function without a name | `\x -> 2 * x` | `lambda x: 2 * x` | `fun x => 2 * x` |
| Section | `(* 2)` | There isn't one | `(· * 2)` |
| What `map` gives | A list, made as it's asked for | An iterator, used up when you go through it | A list |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `m = map(double, receipt)` isn't a list: `list(m)` gives `[24, 14, 60, 10]` the first time, and `[]` the second. Python can also write it all together, `[2 * x for x in receipt if x > 10]`. And so can Haskell: `[2 * x | x <- receipt, x > 10]`. Both give `[24, 60]`.
:::

## Connections

- **History.** In 2004, two Google engineers, Jeffrey Dean and Sanjay Ghemawat, published [MapReduce](https://research.google/pubs/pub62/), a way of splitting up a huge calculation among thousands of computers. They explained that they'd been inspired by Lisp's `map` and `reduce`. Since each car is transformed without looking at the others, each computer can take care of a piece of the train. `reduce` is the next chapter.
- **Mathematics.** The image of a set, f(A) = { f(x) : x ∈ A }, is a `map`. And a set defined by a property, { x ∈ A : x > 10 }, is a `filter`. The form `[2 * x | x <- receipt, x > 10]` copies that notation almost letter for letter.
- **Spreadsheets.** Writing a formula in a cell and dragging it down is doing a `map`: the same calculation for each row. And the spreadsheet's filter button is a `filter`.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/closures","texto":"The guard at the fair, who is handed the rule. There, you also have to say whether the function borrows what it uses or takes it."},
{"libro":"python","ruta":"/chapters/functions-as-values","texto":"Giving a criterion for sorting some cards: there too, a function travels as one more piece of data."},
{"libro":"lean","ruta":"/capitulos/funciones","texto":"fun n => n * n is a lambda, like ours. There, besides calculating with it, you prove things about it."},
{"libro":"cpp","ruta":"/chapters/lambdas","texto":"The penciled note in the margin of the script: there a lambda has to say what it takes along from outside, a copy or the variable itself."}
]}
```

## What is still missing

`map` and `filter` return lists. But look at these three functions. The first two are from chapter 6:

```text
total []       = 0
total (x : xs) = x + total xs

len []       = 0
len (_ : xs) = 1 + len xs

allTrue []       = True
allTrue (x : xs) = x && allTrue xs
```

They don't produce a list: they join all the cars into **a single value**. They aren't `map` or `filter`. And yet, once again, they're the same function: something for the empty list, and a way of joining a car with what the rest gives. Could those two things be passed as data?

## Exercises

1. **Predict.** What do `map (+ 1) [1, 2, 3]`, `filter even [1 .. 10]`, `map length ["sun", "moon"]` and `filter (/= ' ') "a b c"` give? Check it in GHCi.

2. **With a section.** Write `withVat` with a section, without a lambda.

3. **No zeros, in one line.** Write `noZeros :: [Int] -> [Int]` with `filter`. With `[3, 0, 0, 5, 0]` it has to give `[3, 5]`.

4. **The a's, again.** Write `countA :: String -> Int` with `filter` and `length`. With `"saga"` it has to give 2.

5. **Subtracting one.** `map (- 1) [1, 2, 3]` doesn't compile. What is `(- 1)`? Fix it in two ways: with a lambda, and with the function `subtract`.

6. **The ones that don't.** Write `discard :: (a -> Bool) -> [a] -> [a]`, which keeps exactly the ones that do **not** satisfy the rule. Use `filter`, a lambda and `not`. With `even` and `[1 .. 6]`, `[1, 3, 5]`.

::::{div}
:class: afondo
7. **One pass or two.** Do `map double (map (+ 1) receipt)` and `map (\x -> double (x + 1)) receipt` give the same result? How many cars are made in each case?

8. **Until it doesn't.** Write `keepWhile :: (a -> Bool) -> [a] -> [a]`, which keeps the first items while they satisfy the rule, and stops at the first one that doesn't. Try `keepWhile (< 5) [1 ..]` and `filter (< 5) [1 ..]`. Why does one finish and not the other?
::::

## Answers

1. `[2,3,4]`, `[2,4,6,8,10]`, `[3,4]` and `"abc"`. The third one changes type: strings go in and numbers come out. The fourth one removes the spaces: a string is a list of characters.

2. The section `(* 1.21)` is the lambda `\p -> p * 1.21`:

   ```text
   withVat :: [Double] -> [Double]
   withVat prices = map (* 1.21) prices
   ```

3. The ones that aren't zero stay:

   ```text
   noZeros :: [Int] -> [Int]
   noZeros xs = filter (/= 0) xs
   ```

4. First you set the a's aside, and then you count them:

   ```text
   countA :: String -> Int
   countA text = length (filter (== 'a') text)
   ```

5. `(- 1)` isn't a section: it's the number −1. Haskell can't treat a number as a function, and GHC says so with a long error. The two ways:

   ```text
   map (\x -> x - 1) [1, 2, 3]
   map (subtract 1) [1, 2, 3]
   ```

   Both of them give `[0,1,2]`. It's the only operator with this trap, because `-` is also used to write negative numbers.

6. The lambda turns `p`'s answer around:

   ```text
   discard :: (a -> Bool) -> [a] -> [a]
   discard p xs = filter (\x -> not (p x)) xs
   ```

::::{div}
:class: afondo
7. They give the same: `[26,16,62,12]`. But the first one makes two trains, one with `x + 1` and another with the double: eight cars. The second one does both things to each car and makes only four. You can **prove** that `map f (map g xs)` and `map (\x -> f (g x)) xs` are always equal. You'll do it in chapter 10.

8. Like `keep`, but when a car doesn't satisfy the rule, it's over:

   ```text
   keepWhile :: (a -> Bool) -> [a] -> [a]
   keepWhile _ [] = []
   keepWhile p (x : xs)
     | p x       = x : keepWhile p xs
     | otherwise = []
   ```

   `keepWhile (< 5) [1 ..]` gives `[1,2,3,4]`, because it stops looking when it gets to the 5. `filter (< 5) [1 ..]` prints `[1,2,3,4` and keeps looking forever: it doesn't know that the numbers keep growing. In the library, `keepWhile` is called `takeWhile`.
::::
