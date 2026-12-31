---
title: GHC and GHCi
subtitle: A program made of equalities
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You open a spreadsheet to find out how much something you're buying is going to cost. In one cell you write the price. In another, the number of units. And at the very top, because it's the one you care about, you put the total: `= price * units`.

Notice what you **haven't** done. You haven't said “first read the price, then read the units, then multiply them”. You've only said **what** the total **is**. You haven't worried about the order either: the total is written before the price, and the spreadsheet works it out.

## The question

Can you write a whole program that way, saying what each thing is instead of what has to be done?

## The idea

Yes, and that's Haskell's plan. A program is a list of **equations**:

```text
double x = x + x
```

This isn't an order. It's an equality, like the ones in mathematics: the double of *x*, whatever *x* may be, is *x* + *x*. And if two things are equal, where there's one you can put the other.

That's all Haskell does to calculate: **replace one thing with another that is equal**, again and again, until there's nothing left to replace. It's what you do on the blackboard:

$$
\text{double}\;5 \;=\; 5 + 5 \;=\; 10
$$

There are two tools for using Haskell, and they come together:

- **GHCi**, for **asking**. You type an expression and it answers with its value.
- **GHC**, for **compiling**. It translates your whole program and creates another one that runs by itself.

:::{important} Haskell's = is the one you know from mathematics
In most languages, `x = 5` is an order: store a 5 in `x`. In Haskell it's a statement: `x` **is** 5. It looks like a fine point, but it's the difference that everything else comes from.
:::

## Building it

### 1 · Asking

If you've installed Haskell with [GHCup](https://www.haskell.org/ghcup/), open a terminal and type `ghci`. The prompt `ghci>` appears, which means “ask”. To leave, type `:quit`.

```text
$ ghci
GHCi, version 9.14.2: https://www.haskell.org/ghc/  :? for help
ghci> 2 + 3 * 4
14
ghci> 7 / 2
3.5
ghci> div 7 2
3
ghci> sqrt 16
4.0
ghci> max 3 7
7
```

You do the math just as you would on a calculator. `div` is integer division, the one that answers “how many times does it fit?”. `sqrt` is the square root. `max` is the larger of two numbers.

Look at how they're used: `max 3 7`, **with no parentheses and no commas**. In mathematics you'd write $\max(3, 7)$. In Haskell you write the name of the function, a space, and what you give it.

Parentheses are for grouping, as usual. You need them when what you give the function is a calculation:

:::{tip} Predict
What is the value of `max (2 + 3) 4`? And what would have to be calculated first?
:::

```haskell
main :: IO ()
main = print (max (2 + 3) 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-1.json","config":{"etiqueta":"asking","idea":"A program that asks a single question. The part in front, main = print, is explained in section 4.","titulo":"The larger of two numbers"}}
```

Each line on the board is equal to the one before. At the end there's a 5, which can't be replaced by anything simpler: that's the answer.

### 2 · Defining

Now, a function of your own. Write these two lines in a file called `double.hs`:

```text
double :: Int -> Int
double x = x + x
```

The second line is the equation. The first one is its **signature**, and it says what the function is about: `::` is read “is of type”, `Int` is the integers, and the arrow goes from what it receives to what it returns. In mathematics it's written almost the same way:

$$
\text{double} : \mathbb{Z} \to \mathbb{Z} \qquad\qquad \text{double}(x) = x + x
$$

Open GHCi with that file, and the function is already there:

```text
$ ghci double.hs
ghci> double 21
42
ghci> double (3 + 4)
14
```

If you change the file, `:reload` reads it again.

:::{tip} Predict
In `double (double 3)` there are two doubles. Which one is calculated first, the inner one or the outer one?
:::

```haskell
double :: Int -> Int
double x = x + x

main :: IO ()
main = print (double (double 3))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-2.json","config":{"etiqueta":"equation","idea":"The equation holds for any x. Even for an x that hasn't been calculated yet.","titulo":"The double of the double"}}
```

**The outer one.** Maybe you expected the opposite. The equation says that `double x` is `x + x`, and it doesn't need to know the value of `x` to use it: it writes `double 3 + double 3`, just like that. Only afterward, to be able to add, does `double 3` have to be calculated.

Isn't that doing the work twice? No. The two `double 3`s have a dotted underline because they're one and the same: Haskell knows that both of them are the same `x`, so it calculates it **only once**, and the result appears in both places.

### 3 · The order doesn't matter

Back to the spreadsheet. Here is the purchase from the beginning, with the total at the very top.

:::{tip} Predict
`total` uses `price` and `units`, which are written further down. Will it work?
:::

```haskell
main :: IO ()
main = print total

total :: Int
total = price * units

price :: Int
price = 5

units :: Int
units = 3
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-3.json","config":{"etiqueta":"order","idea":"Each name has a box in memory. Watch when the one for total gets filled in.","titulo":"The spreadsheet"}}
```

It works. A list of equalities isn't read from top to bottom: it's true as a whole. When Haskell needs the price, it looks for what the price is, wherever that may be.

Look at the memory too. `price` and `units` are already numbers: there's nothing to calculate there. `total`, on the other hand, starts out **pending**. Haskell knows how to calculate it, but it waits for somebody to ask.

### 4 · A program that runs by itself

If you want somebody else to use your program, you're not going to ask them to open GHCi. You have to **compile it**.

Every program needs an equation with a special name, `main`. That's where the program starts.

```haskell
main :: IO ()
main = putStrLn "Hello, world"
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-4.json","config":{"etiqueta":"main","idea":"There's no calculation to do. Just something to print.","titulo":"Hello, world"}}
```

There are two commands in the terminal. `ghc program.hs` compiles: it reads the program, checks it and, if it's fine, creates another file, `program`. `./program` runs it.

`putStrLn` prints some text and moves to the next line. `print`, which you've already seen, prints the value of something. Both of them **do** something, and that's what sets them apart from `double` or `max`, which only **have a value**. Haskell writes that difference down in the signature:

- `double :: Int -> Int` goes from an integer to an integer. That's all. You can be sure that it doesn't print in the terminal, doesn't open files and doesn't look at the clock.
- `main :: IO ()` is an **action**: something that, when it runs, talks to the world. `IO` stands for *input/output*. The empty parentheses, `()`, say that it doesn't return anything of interest.

For now, that's enough. `IO` has a chapter of its own, chapter 19.

### 5 · When it doesn't compile

What if a function says it goes from an integer to an integer, but tries to print in the terminal?

```haskell
double :: Int -> Int
double x = putStrLn "Hello"

main :: IO ()
main = print (double 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-5.json","config":{"etiqueta":"doesn't compile","idea":"The signature promises an integer, and the equation does something else.","titulo":"A broken promise"}}
```

GHC doesn't let it through. The signature promises an `Int`, and `putStrLn "Hello"` isn't an `Int`: it's an action, an `IO ()`. This is how you read the message:

- `program.hs:2:12: error:` is the place: the file, line 2, column 12.
- `[GHC-83865]` is the number of the error. At [errors.haskell.org](https://errors.haskell.org/messages/GHC-83865/) there's a page for each one, with examples.
- `expected type ‘Int’` is what GHC expected; `actual type ‘IO ()’` is what it found.

This is, by far, the error you'll see most often: **the types don't match**. Here's another one just like it.

:::{tip} Predict
`double` asks for an integer. What will GHC say if you give it some text instead?
:::

```haskell
double :: Int -> Int
double x = x + x

main :: IO ()
main = print (double "three")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-6.json","config":{"etiqueta":"doesn't compile","idea":"The double of a piece of text makes no sense. GHC notices without running anything.","titulo":"The double of “three”"}}
```

`String` is the type for text. GHC expected an `Int` (`Expected`) and found a `String` (`Actual`).

In this book you'll see the messages exactly as GHC writes them, just like on your computer. They're intimidating at first. Always look for those two words, *expected* and *actual*: almost everything else is detail.

### 6 · What nobody asks for

Dividing by zero is impossible. Here are two equations, and one of them does it.

:::{tip} Predict
What will happen when it runs? Will the program stop?
:::

```haskell
main :: IO ()
main = print good

good :: Int
good = 7 `div` 2

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-7.json","config":{"etiqueta":"pending","idea":"The equation for broken can't be calculated. Look at its box in memory.","titulo":"An impossible division"}}
```

Nothing happens. The program prints a 3 and finishes without a care. `broken` is defined, but nobody has asked for its value, so Haskell hasn't even tried. Its box stays pending forever.

(The slanted quotes in `` 7 `div` 2 ``, called *backquotes*, let you put the function in the middle, like a plus sign. It's the same as `div 7 2`.)

If somebody does ask, that's different:

```haskell
main :: IO ()
main = print broken

broken :: Int
broken = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-8.json","config":{"etiqueta":"it stops","idea":"The same impossible calculation. Now, somebody needs it.","titulo":"Now somebody asks"}}
```

The program compiles: GHC checks that the types match, and they do. The failure only shows up when you run it. The terminal says `divide by zero`, and the program ends with exit code 1, which means that something went wrong.

Calculating only what's needed is Haskell's **laziness**. It's what most sets Haskell apart from other languages, and it's the star of Part IV.

::::{div}
:class: afondo
### 7 · GHC shares too

You've seen that `double 3` appears twice and is calculated once. Is that just the board showing off, or does GHC really do it? You can look.

Before creating the program, GHC translates your code into a much smaller intermediate language, called **Core**. This command shows it to you:

```text
ghc -ddump-simpl -dsuppress-all -dsuppress-uniques program.hs
```

For the program with `double (double 3)`, the part that matters is this:

```text
main
  = print
      $fShowInt
      (let { x = let { x1 = I# 3# } in + $fNumInt x1 x1 } in
       + $fNumInt x x)
```

You have to read it slowly. `let { x = … } in` gives a name: from there on, `x` is that. GHC has already used the equation of `double` twice, and it has given the inner `double 3` the name `x`. Then it adds `x x`: it uses `x` twice, but it has defined it only **once**. There's your dotted underline. (What starts with `$f` says how integers are added and how they're printed; that belongs to chapter 14.)

And with the `-O` option, which asks for optimization, you see something even better:

```text
main2 = $fShowCallStack_itos' 12# []
```

The doubles have disappeared. Only a 12 is left. Since everything is an equality, GHC was able to do the calculation itself **while it was compiling**: the program doesn't calculate anything anymore; it just prints the result.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Asking | `ghci` | `python3` | `#eval` |
| Defining the double | `double x = x + x` | `def double(x): return x + x` | `def double (x : Nat) : Nat := x + x` |
| Using it | `double 21` | `double(21)` | `double 21` |
| Using a name before the line that defines it | It works | `NameError` | It doesn't compile |
| `7 / 2` | 3.5 | 3.5 | 3 |
| Defining `broken`, a division by 0 that nobody uses | Nothing happens | The program stops | Nothing happens: there, 7 / 0 is 0 |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Lean, `7 / 2` is 3 because Lean takes the 7 and the 2 to be natural numbers. And 7 / 0 being 0 is a convention: that way, every division gives something.
:::

## Connections

- **Mathematics.** Replacing things with others that are equal is what you do when you simplify an expression or solve an equation. In Haskell, what you know about equalities can be used with programs, and in chapter 10 you'll use them to prove that a program is correct.
- **Spreadsheets.** The resemblance at the beginning is no coincidence. Simon Peyton Jones, one of the authors of GHC, later worked on [bringing user-defined functions to Excel](https://www.microsoft.com/en-us/research/podcast/advancing-excel-as-a-programming-language-with-andy-gordon-and-simon-peyton-jones/). `LAMBDA`, which lets you define your own functions in a cell, came out of that.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/compilar","texto":"Another compiler that doesn't let anything slide. It watches the same thing as GHC, the types, and also who owns each piece of memory."},
{"libro":"python","ruta":"/chapters/how-python-works","texto":"The other way of understanding a program: a list of orders carried out from top to bottom."},
{"libro":"lean","ruta":"/capitulos/calculadora","texto":"It also starts by asking, and functions are used the same way, without parentheses. There, equalities are proved."},
{"libro":"c","ruta":"/chapters/compiling","texto":"The same path, from the text to the program. There you have to spell out each step, and in which order."},
{"libro":"cpp","ruta":"/chapters/compiling","texto":"The rehearsal and the performance: there too you compile before you act, and a -Wall warning is almost always an error."}
]}
```

## What is still missing

Haskell's = is the one you know from mathematics. In almost every language, this is one of the most ordinary lines there is, and it means “add 1 to `x`”:

```text
x = x + 1
```

In mathematics, no number is equal to itself plus one. What will Haskell do with that equation? And if a name can never change, how do you program something that does change: a scoreboard, a clock, a bank account?

## Exercises

1. **The parentheses.** With the function `double` from section 2, predict the value of each expression and check it in GHCi: (a) `double 3 + 1`; (b) `double (3 + 1)`; (c) `max 9 5 + 10`; (d) `max 9 (5 + 10)`. Which comes first, calling the function or adding?

2. **The triple.** Write `triple :: Int -> Int`. Then calculate `triple (triple 2)` by hand, one line for each replacement, as on the board.

3. **The average.** Write a function `average` that receives two grades and gives their average. Its signature is `average :: Double -> Double -> Double`: it receives two `Double`s, which are numbers with decimals, and returns another one. What is the value of `average 7 8`? Why isn't `average 7 (average 8 9)` the average of the three grades?

4. **With a discount.** Add a discount of 2 euros to the spreadsheet program, and a cell `toPay` with what has to be paid. Put the equation for `toPay` first and make the program print it.

5. **When does it fail?** Say whether each program fails at compile time, fails when it runs or doesn't fail. All of them also include the definition of `double`.

   ```text
   (a)  main = print (double True)
   (b)  main = print (7 `div` 0)
   (c)  main = print (double 4 5)
   (d)  main = print (7 / 0)
   ```

6. **The capital letter.** This program doesn't compile. What do you think is bothering GHC? Fix it.

   ```text
   Triple x = 3 * x

   main = print (Triple 5)
   ```

::::{div}
:class: afondo
7. **An awkward guest.** With `first a b = a + a`, what is the value of ``first (1 + 2) (7 `div` 0)``? Write the lines of the board. What would happen in a language that calculates what you give a function before calling it?

8. **Without a signature.** Remove the first line of `double.hs`, the signature, and ask `:type double` in GHCi. What does it answer? Why can `double 2.5` be calculated now, when it couldn't before?
::::

## Answers

1. (a) 7, (b) 8, (c) 19 and (d) 15. Calling the function comes first: `double 3 + 1` is `(double 3) + 1`. If what you give it is a calculation, you need parentheses.

2. The function is:

   ```text
   triple :: Int -> Int
   triple x = 3 * x
   ```

   And the board:

   ```text
     triple (triple 2)
   = 3 * triple 2
   = 3 * (3 * 2)
   = 3 * 6
   = 18
   ```

3. The function is:

   ```text
   average :: Double -> Double -> Double
   average a b = (a + b) / 2
   ```

   `average 7 8` is 7.5. `average 7 (average 8 9)` is 7.75, and the average of the three grades is 8. When you average in two rounds, the 7 counts for half, and the 8 and the 9 for a quarter each.

4. The equations can go in any order:

   ```text
   main :: IO ()
   main = print toPay

   toPay :: Int
   toPay = total - discount

   total :: Int
   total = price * units

   discount :: Int
   discount = 2

   price :: Int
   price = 5

   units :: Int
   units = 3
   ```

   It prints 13.

5. (a) It fails at compile time: `double` asks for an `Int`, and `True` is a `Bool`, a yes or no. (b) It compiles, and it fails when it runs: `divide by zero`. (c) It fails at compile time: `double` receives one number, and you give it two. (d) It doesn't fail: it prints `Infinity`. `/` is division with decimals, and there, dividing by zero gives infinity.

6. It's bothered by the capital T. The error says ``Not in scope: data constructor ‘Triple’``: in Haskell, the names of functions start with a lowercase letter, and the ones that start with a capital are something else, which you'll see in chapter 11. All you have to do is write `triple` in both places.

::::{div}
:class: afondo
7. It's 6. The equation doesn't use `b`, so nobody asks for it:

   ```text
     first (1 + 2) (7 `div` 0)
   = (1 + 2) + (1 + 2)
   = 3 + 3
   = 6
   ```

   The two `1 + 2`s are the same calculation, and that's why they change at the same time. In a language that first calculates what you give a function, such as Python, or C compiled without optimizing, the program would stop at the division without ever calling the function.

8. It answers `double :: Num a => a -> a`. Without a signature, GHC infers the most general one: from a type `a` to the same type `a`, as long as `a` is a type of numbers (`Num`). It works with decimals too, and `double 2.5` gives 5.0. By writing `Int -> Int`, you were promising only integers. You'll see what `Num` is in chapter 14.
::::
