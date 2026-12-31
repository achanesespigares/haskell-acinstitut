---
title: "Deciding: guards and patterns"
subtitle: The coin-sorting machine
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

Banks have machines that sort coins. Inside, they're very simple: the coins roll down a ramp with slots, each one a little wider than the one before. Each coin rolls past the ones that are too narrow for it and drops into **the first one it fits in**.

Nobody tells the machine which coin is coming. It doesn't ask either. The slots, in the right order, decide on their own.

Notice two details. The order matters: if the widest slot came first, all the coins would drop into it. And at the end of the ramp there has to be a bucket, in case a coin comes along that doesn't fit in any of the slots.

## The question

The absolute value of `x` is `x` if it's positive, and `-x` if it's negative: **it depends**. But in Haskell an equation says what something is, and it says it forever. How do you write an “it depends” with an equals sign?

## The idea

With several equations, set up like the slots in the machine. Haskell tries them **from top to bottom** and uses the first one that holds.

There are two kinds of slots:

- **guards**, which ask a question: is it greater than zero?
- **patterns**, which look at the shape: is it exactly a 1?

:::{important} The first one that holds, and only that one
When an equation holds, it's used, and the ones below aren't even looked at.
:::

## Building it

### 1 · Guards: asking questions

In mathematics, the absolute value is written with a brace:

$$
|x| = \begin{cases} x & \text{if } x \ge 0 \\ -x & \text{otherwise} \end{cases}
$$

In Haskell it's written almost the same way. Instead of the brace, there's a vertical bar, `|`, on each line, and you read it as “if”. First comes the question, and then the value:

:::{tip} Predict
How many questions will be asked to calculate `absoluteValue (-5)`? What about `absoluteValue 3`?
:::

```haskell
absoluteValue :: Int -> Int
absoluteValue x
  | x >= 0    = x
  | otherwise = -x

main :: IO ()
main = do
  print (absoluteValue (-5))
  print (absoluteValue 3)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-1.json","evaluador":{"decide":true},"config":{"etiqueta":"guards","idea":"The “Questions” panel is the ramp with the slots. Watch which one each number drops into.","titulo":"The absolute value"}}
```

The −5 rolls past the first one and drops into the second. The 3 drops into the first one, and the second isn't even looked at.

`otherwise` is the bucket at the end: it always holds, and that's why it goes last.

There's the answer to the question. Each line **is still an equality**, but with a condition: `absoluteValue x` is equal to `x` when `x >= 0`, and it's equal to `-x` when it isn't. An “it depends” is several equalities, and each one says when it's true.

### 2 · The order matters

:::{tip} Predict
Which grade will this program print for a 9.5? (Grades in Spain go from 0 to 10, and you pass with a 5.)
:::

```haskell
grade :: Double -> String
grade n
  | n >= 5    = "pass"
  | n >= 9    = "excellent"
  | otherwise = "fail"

main :: IO ()
main = putStrLn (grade 9.5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-2.json","evaluador":{"decide":true},"config":{"etiqueta":"the order","idea":"The widest slot comes first.","titulo":"Pass or excellent?"}}
```

A 9.5 is also greater than 5, so it drops into the first slot. The one for `n >= 9` is useless: nobody will ever get to it. You fix it by putting the narrowest one first:

```text
grade n
  | n >= 9    = "excellent"
  | n >= 5    = "pass"
  | otherwise = "fail"
```

Now the second line is only seen by the grades that didn't drop into the first one. That's why it's enough to write `n >= 5`, and there's no need to add “and less than 9”.

:::{note} Didn't you say that the order doesn't matter?
In chapter 1 we saw that definitions can be written in any order. And that's still the case: `grade` can go before or after `main`. The options that do have an order are the ones **inside** a single function, because each of them carries a hidden “if none of the previous ones holds”.
:::

### 3 · If there's no bucket at the end

What if a coin doesn't drop into any slot? (The degrees in this program are Celsius: 10 is chilly, and 25 is warm.)

```haskell
weather :: Int -> String
weather degrees
  | degrees < 10 = "cold"
  | degrees > 25 = "hot"

main :: IO ()
main = do
  putStrLn (weather 30)
  putStrLn (weather 18)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-3.json","evaluador":{"decide":true},"config":{"etiqueta":"a case is missing","idea":"Two slots and no bucket. With 30 degrees nothing goes wrong.","titulo":"Neither cold nor hot"}}
```

The program compiles, works with 30 and stops with 18. It's a dangerous bug, because it can take months to show up: everything works until the first 18-degree day comes along.

GHC knows, but if you don't ask, it keeps quiet. To make it tell you, compile with `-Wall`, which asks for all the warnings:

```text
$ ghc -Wall program.hs
program.hs:2:1: warning: [GHC-62161] [-Wincomplete-patterns]
    Pattern match(es) are non-exhaustive
    In an equation for ‘weather’: Patterns of type ‘Int’ not matched: _
```

*Non-exhaustive* means that not all the cases are covered. Get used to always using `-Wall`: it's a Haskell programmer's best friend.

### 4 · Patterns: recognizing the shape

Sometimes there's nothing to ask. First place gets the gold, second place gets the silver, third place gets the bronze, and everybody else gets nothing. In that case you write one equation for each:

:::{tip} Predict
How many equations will be tried for `medal 2`? What about `medal 7`?
:::

```haskell
medal :: Int -> String
medal 1 = "gold"
medal 2 = "silver"
medal 3 = "bronze"
medal _ = "nothing"

main :: IO ()
main = do
  putStrLn (medal 2)
  putStrLn (medal 7)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-4.json","evaluador":{"decide":true},"config":{"etiqueta":"patterns","idea":"Four equations for the same function. The first one that fits is used.","titulo":"The podium"}}
```

What goes to the left of the equals sign is a **pattern**, a mold. `medal 1` fits only the 1. The underscore, `_`, fits **anything**: it means “whatever, I don't care”. It's the bucket at the end of the patterns.

Deep down, a name is a pattern too. In `double x = x + x`, the `x` fits anything, like the underscore, but it also gives it a name so that you can use it on the right.

If you make a mistake and put the bucket first, GHC warns you, this time without being asked: *Pattern match is redundant*, that is, this equation isn't needed.

### 5 · Looking at two things at once

Patterns shine when you have to look at several things together. Rock, paper, scissors: who wins?

```haskell
wins :: String -> String -> Bool
wins "rock" "scissors"  = True
wins "scissors" "paper" = True
wins "paper"    "rock"  = True
wins _          _       = False

main :: IO ()
main = do
  print (wins "scissors" "paper")
  print (wins "paper" "paper")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-5.json","evaluador":{"decide":true},"config":{"etiqueta":"two patterns","idea":"For an equation to hold, both of them have to fit.","titulo":"Rock, paper, scissors"}}
```

It looks like the rules of the game, because it **is** the rules of the game. There are the three ways of winning, and in any other case you don't win.

A pattern can also open packages. Two pieces of data that go together, such as the coordinates of a vector, are stored in a **tuple**, in parentheses and separated by a comma. And the pattern takes them out:

```text
add :: (Int, Int) -> (Int, Int) -> (Int, Int)
add (a, b) (c, d) = (a + c, b + d)
```

So `add (1, 2) (3, 4)` is `(4, 6)`. It's the rule in the physics book, copied word for word.

### 6 · `if`, for the simple cases

There's also `if`, as in other languages:

```text
larger :: Int -> Int -> Int
larger a b = if a > b then a else b
```

You read it as “if `a > b`, then `a`; if not, `b`”. But there's an important difference: the `else` is **mandatory**. And it makes sense. In Haskell you don't give orders: everything is a value. An `if` without an `else` would be like saying “the larger one is `a`, if `a > b`”, and then falling silent. What if it isn't? It has to be something.

Which of the three should you use?

| If… | use |
|---|---|
| you have to ask: greater, less, even… | guards |
| there are specific cases: a 1, a `"red"`… | patterns |
| it's a yes or no, in the middle of a calculation | `if` |

::::{div}
:class: afondo
### 7 · How “and” is made

To say “and” you write `&&`: `3 > 2 && 2 > 5` is false, because the second part isn't true. In many languages, `&&` is a special piece. In Haskell it's an ordinary function, made with patterns. We can make our own:

:::{tip} Predict
``1 `div` 0`` stops a program. Will this one stop?
:::

```haskell
myAnd :: Bool -> Bool -> Bool
myAnd False _ = False
myAnd True  b = b

main :: IO ()
main = do
  print (myAnd (3 > 2) (2 > 5))
  print (myAnd False (1 `div` 0 == 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-deciding-6.json","evaluador":{"decide":true},"config":{"etiqueta":"in depth","idea":"To choose an equation you have to know whether the first one is False or True. Do you have to know anything about the second?","titulo":"A homemade “and”"}}
```

It doesn't stop. The first pattern says: if the first value is false, the result is false, **whatever the second one may be**. The underscore doesn't look at it, and what nobody looks at isn't calculated.

Notice something else: patterns are what **force things to be calculated**. In `myAnd (3 > 2) (2 > 5)` you can't choose an equation without knowing whether `3 > 2` is true, so it's calculated. `2 > 5`, on the other hand, waits until the end. This is half of the secret of laziness, and the other half comes in chapter 16.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Asking questions | Guards: `\| x >= 0 = …` | `if`, `elif`, `else` | `if … then … else` |
| Recognizing shapes | One equation per case | `match` and `case` | `match`, or one line per case |
| Are they tried in order? | Yes, and the first one wins | Yes, and the first one wins | Yes, and the first one wins |
| Can you leave out the `else`? | No: it doesn't compile | Yes | No: it doesn't compile |
| What if a case is missing? | It compiles, and it stops if that case comes up. With `-Wall`, it warns you | The function returns `None`, without warning | **It doesn't compile**: *Missing cases* |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. Lean lets nothing slide, and it has a good reason: there, a function with cases is a proof by cases, and a proof that's missing one doesn't prove anything.
:::

## Connections

- **Mathematics.** Guards are a **piecewise function**. The next time you see a brace with several lines, read it as a ramp with slots.
- **Biology.** To find out which plant you have in front of you, people use **dichotomous keys**: are its leaves shaped like needles? If not, is the edge smooth? Each answer leads to the next question, until only one species is left.
- **Taxes.** Income tax has **brackets**: up to a certain amount you pay one percentage, and from there on, another. It's a function with guards.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/decidir","texto":"There `if` has a value too, and `match` won't let you forget any case: if one is missing, it doesn't compile."},
{"libro":"python","ruta":"/chapters/conditionals","texto":"`if`, `elif` and `else`: the same slots, but they hold orders, not values."},
{"libro":"lean","ruta":"/capitulos/disyuncion","texto":"Proving by cases. If you cover them all, it's proved; if one is missing, it isn't."}
]}
```

## What is still missing

You know how to decide now. What's missing is the other thing every program does: **repeating**. To add the numbers from 1 to 100, other languages use a loop: a variable that starts at 0 and keeps changing, a hundred times. But in Haskell nothing changes. And there are no loops.

There's only one way out, and it's a bit strange: a function that **uses itself**. The sum up to 100 is 100 plus the sum up to 99.

But in chapter 2 we saw what happens when something is defined with its own name. `x = x + 1` chased its own tail. Why should this be any different?

## Exercises

1. **Which slot?** What does this program print? Say, for each number, how many questions are asked.

   ```text
   size :: Int -> String
   size cm
     | cm < 160  = "S"
     | cm < 175  = "M"
     | cm < 190  = "L"
     | otherwise = "XL"

   main :: IO ()
   main = do
     putStrLn (size 150)
     putStrLn (size 180)
     putStrLn (size 200)
   ```

2. **The movie ticket.** Write `ticket :: Int -> Int`, which receives an age and returns the price: children under 4 don't pay; those under 14 pay 5 euros; people 65 and over pay 6 euros; and everybody else pays 9 euros.

3. **The traffic light.** Use patterns to write `trafficLight :: String -> String`: with `"red"` it returns `"stop"`; with `"yellow"`, `"slow down"`; with `"green"`, `"go"`; and with anything else, `"call a technician"`.

4. **Find the mistake.** This program should print `Saturday`, but it prints `weekday`. Why? How do you fix it?

   ```text
   day :: Int -> String
   day _ = "weekday"
   day 6 = "Saturday"
   day 7 = "Sunday"

   main :: IO ()
   main = putStrLn (day 6)
   ```

5. **The sign.** Write `sign :: Int -> Int`, which gives 1 if the number is positive, −1 if it's negative and 0 if it's zero. You can mix: a pattern for the 0 and guards for the others.

6. **The distance.** A point in the plane is a tuple of two `Double`s. Write `distance`, which receives two points and returns the distance between them. The square root is `sqrt`. With `(1, 2)` and `(4, 6)` it has to give 5.

::::{div}
:class: afondo
7. **The “or”.** Use patterns to write `myOr :: Bool -> Bool -> Bool`, which is true if either of the two is. Do it so that ``myOr True (1 `div` 0 == 1)`` gives `True` without the program stopping. What will happen with ``myOr (1 `div` 0 == 1) True``?

8. **Leap years.** A year is a leap year if it's divisible by 4; but the ones divisible by 100 aren't, unless they're also divisible by 400. Write it with guards. Then try to write it with a single equation, without guards, using `&&` and `||`.
::::

## Answers

1. It prints `S`, `L` and `XL`. For 150 one question is asked; for 180, three; and for 200, three as well, all of them false, so it ends up in `otherwise`.

2. The order of the first two matters: a 3-year-old child is also under 14.

   ```text
   ticket :: Int -> Int
   ticket age
     | age < 4   = 0
     | age < 14  = 5
     | age >= 65 = 6
     | otherwise = 9
   ```

3. One equation for each color, and the underscore at the end:

   ```text
   trafficLight :: String -> String
   trafficLight "red"    = "stop"
   trafficLight "yellow" = "slow down"
   trafficLight "green"  = "go"
   trafficLight _        = "call a technician"
   ```

4. The underscore fits everything and it comes first, so every day drops in there. It's the wide slot at the start of the ramp. You fix it by moving that equation to the end. GHC was already warning you: *Pattern match is redundant*, on the other two.

5. First the pattern and then the guards:

   ```text
   sign :: Int -> Int
   sign 0 = 0
   sign n
     | n > 0     = 1
     | otherwise = -1
   ```

6. The pattern opens the two tuples, and the Pythagorean theorem goes on the right:

   ```text
   distance :: (Double, Double) -> (Double, Double) -> Double
   distance (a, b) (c, d) = sqrt ((c - a) ^ 2 + (d - b) ^ 2)
   ```

   It prints `5.0`.

::::{div}
:class: afondo
7. If the first one is true, that's it, and the second isn't even looked at:

   ```text
   myOr :: Bool -> Bool -> Bool
   myOr True  _ = True
   myOr False b = b
   ```

   ``myOr (1 `div` 0 == 1) True`` **stops**: to choose an equation you have to know whether the first one is `True` or `False`, and calculating it means dividing by zero. It makes no difference that the second one is true. The same “or”, with its arguments swapped, isn't as cautious.

8. With guards, from the narrowest slot to the widest:

   ```text
   isLeap :: Int -> Bool
   isLeap a
     | a `mod` 400 == 0 = True
     | a `mod` 100 == 0 = False
     | a `mod` 4   == 0 = True
     | otherwise        = False
   ```

   With a single equation:

   ```text
   isLeap a = a `mod` 4 == 0 && (a `mod` 100 /= 0 || a `mod` 400 == 0)
   ```

   When guards only return `True` or `False`, they're almost always unnecessary: the question itself is already the answer.
::::
