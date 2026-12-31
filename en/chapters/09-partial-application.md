---
title: Partial application and composition
subtitle: The form with blanks
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In a high school office there's a stack of enrollment forms. Each one has two blanks: the student's name and the grade.

At the beginning of September, the secretary takes a pile of forms and fills in the same grade on all of them: “11th grade”. They're not the forms from before anymore. They're **other forms**, shorter ones, waiting for just one piece of data: the name. The secretary gives them to the homeroom teacher of the 11th graders, who writes a name on each of them.

Leaving a form half filled in isn't a mistake. It's a way of getting the work ready for somebody else.

## The question

At the end of the previous chapter we were left with two odd things. In `allTrue bs = foldr (&&) True bs`, the `bs` appears on both sides of the `=` without doing anything; and `foldr (&&) True`, without the list, already had a type. And in `map (\x -> double (x + 1)) receipt`, the lambda only says “first add one, then double”.

Can you give a function **only some** of its arguments? And can you hook two functions together, one after the other?

## The idea

In Haskell, **every function receives just one argument**. A function “of two arguments” is, in fact, a function that receives the first one and returns **another function**, which waits for the second. It's the form with blanks: each argument you give it fills in a blank, and what's left is another form.

And two functions are hooked together with a dot: `double . (+ 1)` is “first `(+ 1)`, then `double`”.

:::{important} Two ideas for the whole chapter
`add :: Int -> Int -> Int` is read `Int -> (Int -> Int)`: it receives an `Int` and returns a function from `Int` to `Int`. That's why `add 10` is a function. And `(f . g) x` is `f (g x)`.
:::

## Building it

### 1 · One arrow for each argument

Chapter 3 left a question open: why does the type of a function of two arguments have **two arrows**, `Int -> Int -> Int`, and not something like `(Int, Int) -> Int`? Now it has an answer.

Arrows group to the right. `Int -> Int -> Int` means `Int -> (Int -> Int)`. The first arrow says: “give me an `Int` and I'll return a function”. And that function is the one that asks for the second `Int`.

:::{tip} Predict
`plusTen = add 10`. What type is `plusTen`? What is it missing?
:::

```haskell
add :: Int -> Int -> Int
add x y = x + y

plusTen :: Int -> Int
plusTen = add 10

main :: IO ()
main = print (plusTen 5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-1.json","evaluador":{"tipos":"plusTen"},"config":{"etiqueta":"types","idea":"Watch how the first arrow disappears when add receives the 10.","titulo":"The form with one blank filled in"}}
```

`add` is of type `Int -> Int -> Int`. You give it an `Int`, the 10, and that uses up the first arrow: what's left is `Int -> Int`. That's `plusTen`: a function waiting for **one** number. The program prints 15.

This is called **partial application**. You don't have to write anything special: if you give a function fewer arguments than it asks for, what it returns is a function waiting for the rest.

:::{note} A function can't be printed
`print (add 10)` doesn't compile: GHC says *No instance for ‘Show (Int -> Int)’* (GHC-39999). `print` knows how to print numbers and strings, but not functions. What you can do with `add 10` is give it to somebody who's waiting for a function.
:::

### 2 · Partial application, inside a `map`

Who's waiting for a function? `map`, for example. This is how you add 10 to each car, without a lambda:

```haskell
add :: Int -> Int -> Int
add x y = x + y

main :: IO ()
main = print (map (add 10) [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-2.json","config":{"etiqueta":"in a map","idea":"add 10 travels whole to each car. There it receives the argument it was missing.","titulo":"Adding 10 to each one","entera":true}}
```

`map` gives `add 10` one car at a time. When `add 10` receives the 1, it has both of its arguments, and the equation is used: `10 + 1`.

That's exactly what the sections in chapter 7 were. An operator is a function of two arguments, and `(* 2)` is the operator `*` with one blank filled in. If you write the operator in parentheses, `(*)`, you use it like any other function: `(*) 3 4` is 12, and `(*) 3` is the function that multiplies by 3.

### 3 · Without repeating the last argument

If `foldr (&&) True` is already a function from `[Bool]` to `Bool`, why write the list on both sides?

```haskell
allTrue :: [Bool] -> Bool
allTrue = foldr (&&) True

main :: IO ()
main = print (allTrue [True, False])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-3.json","config":{"etiqueta":"without the argument","idea":"allTrue is a name for foldr (&&) True. The name is replaced by what it is, and the list comes afterward.","titulo":"allTrue, without bs"}}
```

`allTrue` is no longer an equation with an argument. It's a name, like `price = 5` in chapter 2, and what it names is a function. It's the same in mathematics: you can write f(x) = sin(x), or say that f = sin, without mentioning any x.

This style of writing is called **point-free**. The “points” are the arguments, like the points on a graph, not the `.` you'll see in a moment. With a short function it looks very clean. With a long one, it can be hard to tell what the function receives: use this style in moderation.

### 4 · The parentheses in the type of `map`

Chapter 7 left another question open: what would the type of `map` say without its parentheses?

```text
map :: (a -> b) -> [a] -> [b]     -- with parentheses
       a -> b -> [a] -> [b]       -- without them
```

Without parentheses there would be **three** arguments: something of type `a`, something else of type `b` and a list. With them there are two: **a function** and a list. The parentheses group the first two pieces into a single one: the tool.

And since arrows group to the right, the type of `map` can also be read like this:

```text
map :: (a -> b) -> ([a] -> [b])
```

`map` receives a function on cars and returns **a function on trains**. That's why `map toUpper` already had a type in chapter 7: it's the function `String -> String` that turns a whole string into uppercase.

### 5 · Hooking functions together: the dot

For “first add one, then double”, you needed a lambda: `\x -> double (x + 1)`. Haskell has a function for hooking two functions together, and it's written with a dot:

```text
(f . g) x = f (g x)
```

You read it “`f` after `g`”. It's the composition from mathematics, f ∘ g, with the same trap: **the one on the right is applied first**.

:::{tip} Predict
`(double . (+ 1)) 5`. Does it give 12 or 11?
:::

```haskell
double :: Int -> Int
double x = 2 * x

main :: IO ()
main = print ((double . (+ 1)) 5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-4.json","config":{"etiqueta":"composing","idea":"The dot disappears in one step: what's left is double ((+ 1) 5). The addition is done before the multiplication.","titulo":"First add, then double","entera":true}}
```

It gives 12: first `5 + 1`, which is 6, and then the double. The type of the dot says exactly when two functions can be hooked together:

```text
(.) :: (b -> c) -> (a -> b) -> a -> c
```

`g` goes from `a` to `b`, and `f` goes from `b` to `c`. What comes out of `g` has to be what goes into `f`, the same `b`. Like two hoses: they only connect if the ends fit.

### 6 · Composing inside a `map`

The composed function is a function like any other. You can give it to `map`:

```haskell
double :: Int -> Int
double x = 2 * x

main :: IO ()
main = print (map (double . (+ 1)) [12, 7])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-5.json","config":{"etiqueta":"in a map","idea":"A single train: each car goes through both functions before the next one is looked at.","titulo":"Adding and doubling, in one pass","entera":true}}
```

It's exercise 7 in chapter 7. `map double (map (+ 1) receipt)` made two trains; `map (double . (+ 1)) receipt` makes one. You can **prove** that the two always give the same result, and you'll do it in the next chapter.

### 7 · Two more tools: `$` and `flip`

**`$`** does nothing: `f $ x` is `f x`. But it has the lowest precedence of all, and you can use it to get rid of parentheses. Everything on its right is grouped first:

```text
print (map (double . (+ 1)) [12, 7])
print $ map (double . (+ 1)) [12, 7]
```

The two lines are the same. You read the `$` as “of everything that follows”.

**`flip`** swaps the two arguments of a function: `flip f x y = f y x`. With it, `flip (-) 1` is “subtract 1”, the fix in exercise 5 of chapter 7. And `flip (:)` hooks a car onto the front, like `(:)`, but it receives the train first and then the car, which is just what `foldl` needs. You'll see it in section 8.

::::{div}
:class: afondo
### 8 · Reversing a list without writing any argument

In exercise 6 of chapter 8 you reversed a list with `foldl` and a lambda, `\done x -> x : done`. That lambda is `(:)` with its arguments swapped. That is, `flip (:)`:

```haskell
rev :: [Int] -> [Int]
rev = foldl (flip (:)) []

main :: IO ()
main = print (rev [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-partial-application-6.json","config":{"etiqueta":"in depth","idea":"Once again, the calculator from chapter 8 writes things down without doing them: the calls to flip (:) keep nesting, and only at the end are the cars hooked on.","titulo":"rev, without arguments","entera":true}}
```

`rev` doesn't mention any argument. And yet it does the same as the version with the lambda, with the same laziness as `foldl`: it keeps writing down `flip (:)` inside `flip (:)`, and only when it gets to the end of the list does it hook on the 3, the 2 and the 1.

Lambdas don't receive two arguments either. `\x y -> x + y` is a short way of writing `\x -> \y -> x + y`: a lambda that returns another lambda.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Partial application | `add 10` | `partial(add, 10)` | `add 10` |
| If arguments are missing | It's a function | `add(10)` gives an error | It's a function |
| The type of `add 10` | `Int -> Int` | It isn't stated | `Nat → Nat` |
| Composing | `double . (+ 1)` | Not built in | `double ∘ (· + 1)` |
| `(double . (+ 1)) 5` | 12 | `double(5 + 1)` gives 12 | 12 |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `partial` is in the module `functools`, and `add(10)` gives *TypeError: add() missing 1 required positional argument: 'y'*. Lean does the same as Haskell: every function receives one argument at a time.
:::

## Connections

- **History.** The language is named after Haskell Curry, an American logician, and the idea in this chapter also bears his name: *currying*. But he wasn't the first. Moses Schönfinkel published the idea in 1924, and Curry came across his work in 1927, according to [this biography from the University of St Andrews](https://mathshistory.st-andrews.ac.uk/SH/curry_sh.pdf). Some people say, half jokingly, that it should be called *schönfinkeling*.
- **Mathematics.** A function of two variables, from A × B to C, is the same thing as a function from A to “the functions from B to C”. If you count how many there are of each kind with finite sets, you get the law of exponents: C^(A·B) = (C^B)^A. And the composition g ∘ f demands the same as the type of `.`: the image of f has to fit in the domain of g.
- **Unix.** In the terminal, `ls | sort | head` hooks three programs together: what one prints is what the next one reads. These are pipes, which Doug McIlroy proposed at Bell Labs and which [appeared in the Unix manual in 1973](https://dspinellis.github.io/oral-history-of-unix/frs122/unixhist/tools.htm). It's Haskell's dot, but read from left to right.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/funciones","texto":"add3 1 is a function waiting for the other two numbers: the same partial application, in a language where you also prove things."},
{"libro":"python","ruta":"/chapters/functions-as-values","texto":"“Functions that make functions”: there multiplier(2) returns a function that doubles, but you write the closure by hand. Here add 10 does it by itself."},
{"libro":"rust","ruta":"/capitulos/closures","texto":"There compose(f, g) is written with a closure, and it's checked that composing isn't commutative. Here it's built in: the dot."}
]}
```

## What is still missing

You now have many ways of writing the same thing:

```text
map double (map (+ 1) receipt)
map (\x -> double (x + 1)) receipt
map (double . (+ 1)) receipt
```

All three give `[26,16,62,12]` with the receipt. But that's with **one** receipt. Will they give the same with every possible list, and with every function? Trying examples isn't enough: there could always be one that fails. Can you be **sure**, the way you're sure that (a + b)² = a² + 2ab + b²?

## Exercises

1. **Predict.** What type is each expression? `add 3`, `map (add 3)`, `(+) 1`, `filter even`, `double . double`. Check it with `:type` in GHCi.

2. **Point-free.** Rewrite these three without their last argument: `shout text = map toUpper text`, `total xs = foldr (+) 0 xs` and `noZeros xs = filter (/= 0) xs`.

3. **Four times.** Write `quadruple` with `.` and `double`, without writing any argument. What does it give with 5?

4. **The order matters.** What does `(double . (+ 1)) 5` give? What about `((+ 1) . double) 5`? Is composition commutative?

5. **Without parentheses.** Rewrite `print (length (filter even [1 .. 10]))` with `$`, without any parentheses.

6. **The pair.** Write `firstAndSecond :: Int -> Int -> (Int, Int)`, which puts its two arguments in a pair. What does `map (firstAndSecond 0) [1, 2]` give? What about `map (flip firstAndSecond 0) [1, 2]`?

::::{div}
:class: afondo
7. **Tuples or arrows.** Haskell comes with two functions for going from one style to the other: `curry` and `uncurry`. Ask GHCi for their types. What does `uncurry (+) (3, 4)` give? What about `curry fst 1 2`?

8. **The type of the dot.** Without GHCi, what type is `length . filter even`? What about `show . length`? Can you write `length . show`? What about `toUpper . length`? Check your answers with GHCi.
::::

## Answers

1. `add 3 :: Int -> Int`. `map (add 3) :: [Int] -> [Int]`. `(+) 1` is “add one”; GHCi says `Num a => a -> a`. `filter even` goes from one list of integers to another; GHCi says `Integral a => [a] -> [a]`. `double . double :: Int -> Int`. In chapter 14 you'll see what `Num a =>` and `Integral a =>` mean.

2. You remove the argument from both sides:

   ```text
   shout = map toUpper
   total = foldr (+) 0
   noZeros = filter (/= 0)
   ```

   The signatures don't change: `shout` is still `String -> String`.

3. The double, twice:

   ```text
   quadruple :: Int -> Int
   quadruple = double . double
   ```

   With 5 it gives 20.

4. `(double . (+ 1)) 5` is `double 6`, 12. `((+ 1) . double) 5` is `10 + 1`, 11. It isn't commutative: the order in which you hook the functions together changes the result.

5. Each `$` replaces a pair of parentheses that closed at the very end:

   ```text
   print $ length $ filter even [1 .. 10]
   ```

   It prints 5.

6. The function puts its arguments in a pair:

   ```text
   firstAndSecond :: Int -> Int -> (Int, Int)
   firstAndSecond x y = (x, y)
   ```

   `map (firstAndSecond 0) [1, 2]` gives `[(0,1),(0,2)]`: the 0 fills in the first blank. `map (flip firstAndSecond 0) [1, 2]` gives `[(1,0),(2,0)]`: with `flip`, the 0 fills in the second.

::::{div}
:class: afondo
7. GHCi says `curry :: ((a, b) -> c) -> a -> b -> c` and `uncurry :: (a -> b -> c) -> (a, b) -> c`. `uncurry (+) (3, 4)` is 7: `uncurry` turns a function of two arguments into one that receives a pair. `curry fst 1 2` is 1: `fst` receives a pair, and `curry` turns it into a function of two arguments.

8. `length . filter even` goes from a list of integers to an `Int`: first it filters and then it counts. `show . length` goes from a list to a `String`. `length . show` works too: it counts the digits of a number, and with 2026 it gives 4. `toUpper . length` doesn't compile: `length` gives an `Int`, and `toUpper` expects a `Char`. The hoses don't fit, and GHC says so: *Couldn't match type ‘Int’ with ‘Char’*.
::::
