---
title: Types and numbers
subtitle: Like units in physics
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

A train travels 150 kilometers in 2 hours. How fast is it going?

Somebody answers: “150 + 2 = 152”. The addition is correct. And yet you know it's wrong **without looking at the number**: you can't add kilometers and hours.

Somebody else answers: “150 divided by 2 is 75 kilometers per hour”. You don't need to go over the division to see that this one is on the right track: dividing kilometers by hours gives kilometers per hour, which is just what was asked for.

Units warn you about mistakes before you do the calculation.

## The question

Can a program notice that a calculation is wrong without actually doing it?

## The idea

In Haskell, **everything has a type**. A type is to a value what a unit is to a quantity: it says what kind of thing it is. `"hello"` is a `String`, a piece of text. `True` is a `Bool`. `2.5` is a `Double`, a number with decimals.

And functions say in their signature which type they ask for and which type they give:

```text
length :: String -> Int
```

You read it like this: “`length` receives a string and returns an integer”. That's enough to know how the pieces can be put together, just as you know that kilometers divided by hours gives kilometers per hour.

:::{important} GHC checks the types before calculating anything
Before creating the program, GHC works out the type of each piece and checks whether they all fit. If one of them doesn't, there's no program. Type errors don't show up once the program is already running: they show up before that.
:::

## Building it

### 1 · Asking for the type

In GHCi, the command `:type` (or `:t`, for short) says what type an expression has. It doesn't calculate it: it only says what kind of thing you'd get.

```text
ghci> :type "hello"
"hello" :: String
ghci> :type length "hello"
length "hello" :: Int
ghci> :type 7 > 3
7 > 3 :: Bool
ghci> :type not
not :: Bool -> Bool
```

The types you'll use most:

| Type | What it is | Examples |
|---|---|---|
| `Int` | an integer | `7`, `-3` |
| `Integer` | an integer, as big as it needs to be | `7`, `1267650600228229401496703205376` |
| `Double` | a number with decimals | `2.5`, `7.0` |
| `Bool` | true or false | `True`, `False` |
| `Char` | a character (a letter, a symbol…), in single quotes | `'a'`, `'?'` |
| `String` | a piece of text, in double quotes | `"hello"`, `""` |

The double colon, `::`, is read “is of type”.

### 2 · How types fit together

Let's look inside GHC, at the moment when it checks a program. Nothing has been calculated here yet.

:::{tip} Predict
`length` asks for a `String` and gives an `Int`. What type will `length "sun" < 5` have?
:::

```haskell
short :: Bool
short = length "sun" < 5

main :: IO ()
main = print short
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-1.json","evaluador":{"tipos":"short"},"config":{"etiqueta":"types","idea":"What type each piece has, and how they join. Each color is a type.","titulo":"Is it a short string?"}}
```

It's a `Bool`. The parts of a program fit together like the pieces of a jigsaw puzzle: what comes out of one has to be what the next one asks for.

(The types come from GHC. The order, from the small pieces to the big ones, is ours, so that it's easy to see.)

When a function receives several things, its signature has several arrows. The last type is always the result, and the others are what it asks for:

| Signature | How you read it |
|---|---|
| `double :: Int -> Int` | receives an integer and returns an integer |
| `hypotenuse :: Double -> Double -> Double` | receives two numbers with decimals and returns another one |
| `copies :: Int -> String -> String` | receives an integer and a string, and returns a string |

Why is there an arrow between one thing it asks for and the next, instead of a comma? There's an explanation, and it's a beautiful one. It comes in chapter 9.

### 3 · When they don't fit

We want half the letters in a word:

:::{tip} Predict
“sun” has 3 letters, so half of that is 1.5. Will it print `1.5`?
:::

```haskell
half :: Double
half = length "sun" / 2

main :: IO ()
main = print half
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-2.json","evaluador":{"tipos":"half"},"config":{"etiqueta":"doesn't fit","idea":"The calculation looks innocent. Follow the types until two colors don't match.","notas":{"4":"Division, <code>/</code>, works on numbers with decimals."},"titulo":"Half the letters"}}
```

It doesn't compile. Division, `/`, works on numbers with decimals, and `length` gives an integer. It's like adding kilometers and meters: both are distances, but you can't just mix them.

This is how you read the message: *expected type* is the type that was needed, and *actual type* is the one that's there. With those two phrases you can understand most type errors.

:::{note} Another message for the same error
If you hadn't written the signature `half :: Double`, GHC would say ``No instance for ‘Fractional Int’ arising from a use of ‘/’``. It means: “you've used `/`, and `Int`s don't know how to divide with decimals”. It's scarier and it explains less. That's why it's a good idea to write signatures: GHC can infer them by itself, but with them it knows what you were trying to do, and its messages improve.
:::

### 4 · Changing units

To add kilometers and meters, you first turn the kilometers into meters. It's the same here: you turn the integer into a number with decimals. The function is called `fromIntegral`: “from an integer”.

```haskell
half :: Double
half = fromIntegral (length "sun") / 2

main :: IO ()
main = print half
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-3.json","evaluador":{"deUnaVez":true},"config":{"etiqueta":"fromIntegral","idea":"Now it does compile. Watch the step where the 3 turns into 3.0.","titulo":"Half the letters, with a conversion"}}
```

In the `fromIntegral` step, the 3 becomes 3.0. Its value is the same, but now it has another type, and it can be divided.

To go back, from decimals to an integer, you have to decide what to do with what's left over. That's why there are several functions:

| Function | What it does | With `2.7` | With `-2.7` |
|---|---|---|---|
| `round` | rounds to the nearest integer | `3` | `-3` |
| `floor` | goes down to the integer below | `2` | `-3` |
| `ceiling` | goes up to the integer above | `3` | `-2` |
| `truncate` | cuts off the decimals | `2` | `-2` |

Haskell **never** changes a type unless you ask it to. It's more tedious to write, but you'll never wonder where a decimal came from or where one got lost.

### 5 · The clock and the roll of paper

The previous chapter ended with a mystery: `2 ^ 100` gives a number with 31 digits, and `2 ^ 100 :: Int` gives 0.

It's 10 in the morning. What time will it be in 5 hours? 3 o'clock. Nobody complains that 10 + 5 is 3: on a clock, after 12 you start again. And if you're counting apples instead of hours, 10 + 5 is 15. It's the same addition, but **they aren't the same kind of numbers**.

Haskell has both kinds of integers:

- **`Int` is a clock.** A huge clock: on a computer today it has 2⁶⁴ hours, more than 18 quintillion. When it gets to the end, it wraps around.
- **`Integer` is a roll of paper.** If the number doesn't fit, you unroll a bit more. It never runs out.

How far does the clock go? You can ask it: `maxBound` is the largest `Int` there is.

:::{tip} Predict
What will the second line print, when it adds 1 to the largest one of all?
:::

```haskell
limit :: Int
limit = maxBound

main :: IO ()
main = do
  print limit
  print (limit + 1)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-4.json","config":{"etiqueta":"Int","idea":"The largest Int there is, and one more hour.","titulo":"The clock wraps around"}}
```

A negative number. The `Int` clock doesn't start at 0: half of its hours are negative. After the last one, 9,223,372,036,854,775,807, comes the first one: −9,223,372,036,854,775,808.

Mystery solved! Taking 2¹⁰⁰ steps on a clock with 2⁶⁴ hours means going around an **exact** number of times, because 2¹⁰⁰ is 2⁶⁴ multiplied by 2³⁶. After going around 2³⁶ times, the hand is where it started: at 0.

So does one calculation have two results? No. They are **two different calculations**: one on the clock and the other on the roll. The type is part of the question.

Which one should you use? To count everyday things, use `Int`, which is faster. It's the one `length` returns. If the numbers can get huge, use `Integer`. And be careful: when the clock wraps around, Haskell **doesn't warn you**.

### 6 · Three ways of dividing

A movie is 200 minutes long. How many hours is that? There are two sensible answers: 3 hours and 20 minutes, or 3.33 hours. For the first one you need to divide the way you did in elementary school, with a quotient and a remainder.

```haskell
hours :: Int -> Int
hours minutes = minutes `div` 60

remainder :: Int -> Int
remainder minutes = minutes `mod` 60

main :: IO ()
main = do
  print (hours 200)
  print (remainder 200)
  print (200 / 60)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-5.json","config":{"etiqueta":"div and mod","idea":"The quotient, the remainder and division with decimals.","titulo":"Two hundred minutes"}}
```

- `div` is the **quotient**: how many times it fits.
- `mod` is the **remainder**: what's left over. It's also the clock from before: ``15 `mod` 12`` is 3, three in the afternoon.
- `/` is division **with decimals**, and that's why it asks for two `Double`s.

One last thing about `Double`s. The computer stores a fixed number of digits, so they're almost exact, but only almost:

```text
ghci> 0.1 + 0.2
0.30000000000000004
```

The same thing happens in Python, in Rust and in almost every language, because they use the same system to store decimals. The practical consequence: don't ask whether two `Double`s are equal with `==`.

::::{div}
:class: afondo
### 7 · A number that hasn't chosen yet

What type is 2? Ask GHCi:

```text
ghci> :type 2
2 :: Num a => a
```

The letter `a`, in lowercase, is a type that is **undecided**. And what comes before the double arrow, `=>`, is a condition. You read it like this: “2 is of type `a`, whatever `a` may be, as long as it's a type of numbers”. The 2 hasn't chosen yet, and it will choose depending on where you put it.

The same thing happens with a function. This one works for all numbers:

```haskell
double :: Num a => a -> a
double x = x + x

main :: IO ()
main = do
  print (double 3)
  print (double 1.5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-types-6.json","config":{"etiqueta":"in depth","idea":"The same equation, with an integer and with a number with decimals.","titulo":"One double for all"}}
```

What if nobody decides? In `print (2 ^ 100)` there's nothing to say whether the 2 is an `Int` or an `Integer`. Haskell has a rule for that: if it can be an `Integer`, it's an `Integer`, and if not, it's a `Double`. That's why, at the end of the previous chapter, the calculation without a type came out right. It had chosen the roll of paper.

For the same reason, if you ask GHCi for `:type length`, you'll see something longer than `String -> Int`: `length` works on more things than strings. In chapter 14 you'll learn to read those signatures and to write your own.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| When are types checked? | Before creating the program | When each line runs | Before running anything |
| `"hello" + 1` | It doesn't compile | `TypeError`, when it gets to that line | It doesn't compile |
| 2¹⁰⁰ with integers | `Integer`, exact; `Int`, 0 | Always exact | `Nat` and `Int`, exact; `Int64`, 0 |
| Seven divided by two | ``7 `div` 2`` is 3; `7 / 2` is 3.5 | `7 // 2` is 3; `7 / 2` is 3.5 | `7 / 2` is 3 |
| Half the letters in a word | You have to convert with `fromIntegral` | `len(p) / 2` converts automatically | You have to convert with `.toFloat` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. Look at Lean's `Int`: it has the same name as Haskell's, but it's a roll of paper.
:::

## Connections

- **Physics.** When you're unsure about a formula, you look at its units. Is the period of a pendulum $2\pi\sqrt{l/g}$ or $2\pi\sqrt{g/l}$? Meters divided by meters per second squared are seconds squared; the square root is seconds. It's the first one. You haven't calculated anything, and you already know that the other one is wrong. That's exactly what GHC does.
- **Engineering.** In 1999, NASA lost the Mars Climate Orbiter probe as it was arriving at Mars. A program on the ground gave the engine data in English units, and whoever received them expected them in metric units. [That was the cause](https://llis.nasa.gov/llis_lib/pdf/1009464main1_0641-mr.pdf), according to the board that investigated the accident. To the computer, both of them were numbers.
- **Mathematics.** When you write $f:\mathbb{R}\to\mathbb{R}$ you're writing a signature: `f :: Double -> Double`. And the numbers on the clock have a name: they're **congruences**, or modular arithmetic.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/expresiones","texto":"It has its clock too, an odometer, but there it warns you before it wraps around."},
{"libro":"python","ruta":"/chapters/data-types","texto":"The same types, checked at another time: when the program is already running."},
{"libro":"lean","ruta":"/capitulos/calculadora","texto":"Each expression has its type, and the type decides the calculation. What's more, theorems are types there too."}
]}
```

## What is still missing

The absolute value of a number is the number itself, but without its sign: for 5 it's 5, and for −5 it's 5 too. Try to write the function with what you know:

```text
absoluteValue :: Int -> Int
absoluteValue x = ???
```

An equation says what something is, and it says it forever. But here the answer is **“it depends”**: if `x` is positive, it's `x`; if it's negative, it's `-x`. How do you write an “it depends” with an equals sign?

## Exercises

1. **What type is it?** Say the type of each expression, without using GHCi.

   ```text
   (a)  "7"
   (b)  '7'
   (c)  length "seven"
   (d)  length "seven" == 7
   (e)  fromIntegral (length "seven") / 2.0
   ```

2. **Reading signatures.** For each function, write an example of how you'd use it and say what type the result has. (`withVat` adds the VAT, a sales tax, to a price.)

   ```text
   withVat     :: Double -> Double
   isAdult     :: Int -> Bool
   ticket      :: String -> Int -> String
   ```

3. **Does it compile?** Say which of these lines don't compile and why.

   ```text
   (a)  main = print ("2" + 2)
   (b)  main = print (length "sun" + 2)
   (c)  main = print (length "sun" / 3)
   (d)  main = print (length "sun" `div` 3)
   (e)  main = print (True + 1)
   ```

4. **The average grade.** Write `average :: Int -> Int -> Double`, which receives two whole-number grades and returns their average with decimals. With 7 and 8 it has to give 7.5.

5. **Eggs.** Eggs are sold by the dozen. Write two functions, `dozens` and `loose`, that say how many full dozens you can make with a given number of eggs, and how many eggs are left over. With 100 eggs, what do you get?

6. **The grains of wheat.** Legend has it that the inventor of chess asked for one grain of wheat for the first square, two for the second, four for the third, and so on, doubling, up to the 64th. That's 2⁶⁴ − 1 grains in total. What does this program print? What would you change?

   ```text
   grains :: Int
   grains = 2 ^ 64 - 1

   main :: IO ()
   main = print grains
   ```

::::{div}
:class: afondo
7. **A negative absolute value.** The function `abs` removes the sign: `abs (-3)` is 3. But `abs minBound :: Int`, the absolute value of the smallest `Int` there is, gives a negative number. Why? A hint: go back to section 5 and see which ones are the largest and the smallest.

8. **What day was it?** Number the days of the week from Monday, which is 0, to Sunday, which is 6. Today is Wednesday, which is 2. What day was it ten days ago? Calculate ``(2 - 10) `mod` 7`` by hand, and then try it in GHCi with `mod` and with `rem`, which is another way of giving the remainder. Which of the two works here?
::::

## Answers

1. (a) `String`, because of the double quotes. (b) `Char`, because of the single ones. (c) `Int`. (d) `Bool`: it's a comparison, even if it's false. (e) `Double`. (If you ask GHCi, it will say `Fractional a => a`, “any type of numbers with decimals”. Section 7 tells you about it.)

2. For example:

   ```text
   withVat 10.0             gives a Double
   isAdult 17               gives a Bool
   ticket "Orchestra" 12    gives a String
   ```

   In the last one, the string goes first and then the number, in the same order as in the signature.

3. The ones that don't compile are (a), (c) and (e). In (a), `"2"` is a string, even if it looks like a number, and it can't be added. In (c), `length` gives an integer, and `/` asks for numbers with decimals. In (e), `True` isn't a number. (b) prints 5, and (d) prints 1.

4. You add the integers, convert the sum and divide:

   ```text
   average :: Int -> Int -> Double
   average a b = fromIntegral (a + b) / 2
   ```

5. With 100 eggs, 8 dozen and 4 loose ones:

   ```text
   dozens :: Int -> Int
   dozens eggs = eggs `div` 12

   loose :: Int -> Int
   loose eggs = eggs `mod` 12
   ```

6. It prints **-1**. The `Int` clock has exactly 2⁶⁴ hours, so `2 ^ 64` goes all the way around once and is 0; when you subtract 1, you get −1. The king owes the inventor −1 grains! You fix it by changing `Int` to `Integer`, and then it prints 18446744073709551615.

::::{div}
:class: afondo
7. The smallest `Int` is −9,223,372,036,854,775,808. Without its sign it would be 9,223,372,036,854,775,808, but that number doesn't exist on the clock: the largest one ends in 807. It's one more hour, and the clock has wrapped around. So the result is, once again, the smallest one of all.

8. Ten days ago it was **Sunday**. The subtraction gives −8, and it has to be turned into a number from 0 to 6. With `mod` you get 6, Sunday. With `rem` you get −1, which isn't any day. `mod` is the clock's remainder: if you divide by 7, it always gives a number from 0 to 6, even if you start from a negative one.
::::
