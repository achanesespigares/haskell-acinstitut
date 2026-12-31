---
title: "Repeating without loops: recursion"
subtitle: The nesting dolls
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

Somebody gives you a Russian nesting doll, a *matryoshka*. How many dolls are there in total?

You can't tell from the outside. So you open it, and inside there's another, smaller one. Now the question is the same, but **for a smaller doll**: how many are there in this one? When you know, you add 1, the one in your hand, and that's it.

You open it, and inside there's another one. And another. Until you get to a very small, solid one, which doesn't open. For that one there's nothing to ask: there's one.

And then you start closing them, from the inside out, counting: one, two, three, four.

## The question

To add the numbers from 1 to 100 without loops, a function has to use itself. But `x = x + 1` used itself too, and it chased its own tail. Why is this any different?

## The idea

To solve a big problem, you solve **the same problem, but smaller**, and with that you complete the big one. This is called **recursion**.

It always has two parts:

- **The small case**, which is answered without asking anybody. It's the solid doll.
- **The big case**, which uses the answer to a smaller one. It's the doll that opens.

:::{important} Two rules for a recursion to end
1. There is a case that is answered directly.
2. Each step gets closer to it.
:::

## Building it

### 1 · Adding up to four

The sum of the numbers from 1 to 4 is 4 plus the sum of the numbers from 1 to 3. In general, the sum up to `n` is `n` plus the sum up to `n - 1`. What about the sum up to 0? It's zero: there's nothing to add.

In Haskell, that's two equations, with the patterns from the previous chapter:

:::{tip} Predict
When is the first addition done: at the beginning, or after opening all the dolls?
:::

```haskell
sumTo :: Int -> Int
sumTo 0 = 0
sumTo n = n + sumTo (n - 1)

main :: IO ()
main = print (sumTo 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-1.json","evaluador":{"calla":["-"]},"config":{"etiqueta":"recursion","idea":"Watch the shape the board takes: it grows as the dolls open and shrinks back as they close.","titulo":"The sum up to 4","entera":true,"notas":{"2":"The doll for 4 has been opened, and inside is the one for 3.","6":"<b>This is the solid doll</b>: no need to ask anymore. Now they start closing.","10":"All of them closed."}}}
```

The board draws a mountain lying on its side. On the way **up** nothing is added: calculations are just left half done. On the way **down** they get done, starting with the last one.

And now you can see why it doesn't chase its own tail. To know the value of `x` in `x = x + 1`, you have to know the value of… `x`. It's **the same** question, and it never ends. But to know the value of `sumTo 4` you have to know the value of `sumTo 3`. It's **another** question, and an easier one. A doll contains a smaller one; it never contains itself.

With this, the sum up to 100 is already done. There's nothing to change:

```text
ghci> sumTo 100
5050
```

### 2 · When one of the two rules fails

**Without the small case.** If you remove the line `sumTo 0 = 0`, the calculation goes past 0 without noticing, and keeps going: −1, −2, −3… There's no solid doll.

**With the small case in the wrong place.** It's the mistake from the previous chapter: if `sumTo n` goes first, it fits everything, and the 0 never gets to the second line. GHC warns you: *Pattern match is redundant*.

**Without getting closer.** With both lines in their place, what happens with `sumTo (-1)`? It asks for `sumTo (-2)`, which asks for `sumTo (-3)`… The small case exists, but we're going the opposite way.

In all three cases the same thing happens: the program keeps opening dolls until it runs out of memory. If one of yours sits there thinking and doesn't answer, suspect this. (You stop it with `Ctrl` + `C`.)

There's a good fix for the third one: replacing the pattern with a guard, so that the small case isn't just 0.

```text
sumTo n
  | n <= 0    = 0
  | otherwise = n + sumTo (n - 1)
```

### 3 · How to think it through

To write a recursive function, answer three questions. Let's do it with an example: how many digits does a number have?

1. **What's the easiest case?** A number less than 10 has one digit.
2. **How do I make it smaller?** By removing its last digit. That's dividing by 10 without decimals: ``2026 `div` 10`` is 202.
3. **If I already knew the answer for the small one, what would be missing?** If 202 has three digits, 2026 has one more.

The third one is the important one. **Don't try to follow all the dolls in your head.** Trust that the small one is solved correctly, and think only about the last step.

```haskell
digits :: Int -> Int
digits n
  | n < 10    = 1
  | otherwise = 1 + digits (n `div` 10)

main :: IO ()
main = print (digits 2026)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-2.json","evaluador":{"calla":["div"]},"config":{"etiqueta":"three questions","idea":"The same mountain, but the number doesn't go down one by one: it loses a digit at each step.","titulo":"How many digits does 2026 have?","entera":true}}
```

### 4 · A recursion that doesn't grow

Some recursions have no mountain. The most famous one is more than two thousand years old: it's **Euclid's algorithm**, which calculates the greatest common factor of two numbers. You don't have to factor them. It goes like this: the greatest common factor of `a` and `b` is the same as the greatest common factor of `b` and the remainder when you divide `a` by `b`. And when the remainder is 0, you're done.

:::{tip} Predict
How many divisions will it take for 48 and 18?
:::

```haskell
gcf :: Int -> Int -> Int
gcf a 0 = a
gcf a b = gcf b (a `mod` b)

main :: IO ()
main = print (gcf 48 18)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-3.json","config":{"etiqueta":"Euclid","idea":"The numbers get small, but the board doesn't grow.","titulo":"The greatest common factor"}}
```

Three divisions and it's done: 6. Here no calculation is left half done. The answer for the small doll **is already** the answer for the big one, so when you get to the end there's nothing to close.

### 5 · Two dolls inside each one

The **Fibonacci** sequence starts with 0 and 1, and each number is the sum of the two before it: 0, 1, 1, 2, 3, 5, 8, 13… It almost writes itself:

:::{tip} Predict
To calculate `fib 4` you have to calculate `fib 3` and `fib 2`. How many times will `fib 2` be calculated?
:::

```haskell
fib :: Int -> Int
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)

main :: IO ()
main = print (fib 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-4.json","evaluador":{"arbol":"fib","calla":["-"]},"config":{"etiqueta":"two calls","idea":"Each doll has two inside, and you get a tree. Look at the ones with the dark red border.","titulo":"Fibonacci"}}
```

Twice. `fib 1`, three times. The function is correct, but it **repeats work**: each branch starts from scratch, without knowing that the one next to it has already calculated that. And it gets worse very fast:

| You calculate | It is | Calls |
|---|---|---|
| `fib 4` | 3 | 9 |
| `fib 10` | 55 | 177 |
| `fib 20` | 6765 | 21,891 |
| `fib 30` | 832,040 | 2,692,537 |
| `fib 40` | 102,334,155 | 331,160,281 |

Didn't we say that Haskell calculates things only once? It does that with **one and the same name**: if `x` appears twice, it's a single calculation. But here `fib (n - 1)` and `fib (n - 2)` are two different calculations, and Haskell doesn't remember the calls it has already worked out. There's a much better way of writing `fib`, and you'll find it in exercise 7.

::::{div}
:class: afondo
### 6 · Keeping the count in your hand

Can you add without a mountain, as with Euclid? The idea is to keep the total in your hand: instead of leaving half-done additions for the way back, you do them on the way there. You need one more piece of data, the total, which starts at 0. It's called an **accumulator**.

:::{tip} Predict
What will the total be at each step: 4, 7, 9 and 10?
:::

```haskell
sumWith :: Int -> Int -> Int
sumWith total 0 = total
sumWith total n = sumWith (total + n) (n - 1)

main :: IO ()
main = print (sumWith 0 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-5.json","evaluador":{"calla":["-"]},"config":{"etiqueta":"in depth","idea":"Watch what happens to the total at each step. Maybe it isn't what you expected.","titulo":"The sum, with an accumulator","entera":true}}
```

Surprise! The mountain is back. Nobody has asked for the value of the total, and what nobody asks for isn't calculated. So the additions just get written down, one after another: `0 + 4 + 3 + 2 + 1`.

In other languages, an accumulator saves memory. In Haskell, laziness spoils that, unless you tell Haskell to hurry up. How you do that is what chapter 18 is about. (And there's some help: if you compile with `ghc -O`, GHC usually notices by itself.)
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The usual way to repeat | Recursion | A loop: `for` or `while` | Recursion |
| `sumTo` up to 1000, with recursion | 500500 | `RecursionError`: it only lets you open about a thousand dolls | 500500 |
| A recursion that never ends | It compiles, and it runs out of memory | `RecursionError` when it runs | **It doesn't compile** |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. (In Haskell, up to a million works fine too.) In Lean you have to **convince** the compiler that the function ends. If you write our `sumTo` for numbers that can be negative, it rejects it: *fail to show termination*. It has seen the trap in `sumTo (-1)`.
:::

## Connections

- **Mathematics.** Recursion is **induction**, seen from the other side. To prove something by induction, you check it in the smallest case and then prove that, if it holds for $n-1$, it holds for $n$. They're the same two parts. And the same trust: “let's suppose it's already done for the previous one”.
- **Nature.** A tree is a trunk with branches growing out of it, and each branch is… a smaller tree. A romanesco is made of romanescos. Those shapes are called **fractals**.
- **History.** Euclid wrote his algorithm around 300 BC, in Book VII of the *Elements*. It's one of the oldest ones known, and it's still in use: RSA encryption, for example, depends on it.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/induccion","texto":"Induction: the same two parts, but instead of calculating a number, you prove a theorem."},
{"libro":"python","ruta":"/chapters/loops","texto":"There, you repeat things with a variable that keeps changing. It's the scoreboard, instead of the score sheet."},
{"libro":"c","ruta":"/chapters/stack-and-heap","texto":"Where the half-done calculations are stored while the dolls are being opened: the stack, seen in memory."}
]}
```

## What is still missing

So far, the dolls have been numbers: the 4 has the 3 inside, and the 3 has the 2 inside. That's good for adding 1 + 2 + 3 + 4.

But you have a shopping receipt: 12, 7, 30 and 5 euros. Those numbers don't follow any order. From the 30 you can't guess the 5. You have to **store them** somewhere.

A list is what you need. And now, the question: how do you open a list, as if it were a nesting doll?

## Exercises

1. **On the board.** Write with pencil and paper all the steps of `mystery 4`. What does this function calculate?

   ```text
   mystery :: Int -> Int
   mystery 0 = 1
   mystery n = 2 * mystery (n - 1)
   ```

2. **The factorial.** The factorial of 5 is 5 · 4 · 3 · 2 · 1 = 120. Write `factorial :: Integer -> Integer`. The factorial of 0 is 1.

3. **The power.** Write `power :: Integer -> Integer -> Integer` without using `^`. With 2 and 10 it has to give 1024. First answer the three questions in section 3.

4. **Find the mistake.** These two functions never end. Say which of the rules fails in each one, and fix them.

   ```text
   countdown :: Int -> String
   countdown n = countdown (n - 1)
   countdown 0 = "Liftoff!"

   evens :: Int -> Int
   evens 0 = 0
   evens n = n + evens (n - 2)

   main :: IO ()
   main = do
     putStrLn (countdown 10)
     print (evens 7)
   ```

5. **Adding the digits.** Write `sumDigits :: Int -> Int`. With 2026 it has to give 10. The function `digits` will help you, and remember that ``2026 `mod` 10`` is the last digit.

6. **Repeating a string.** Write `copies :: Int -> String -> String`, so that `copies 3 "ha"` gives `"hahaha"`. To join two strings you use `++`.

::::{div}
:class: afondo
7. **Fibonacci, fast.** Instead of going backward, you can go forward with the last two numbers in your hand: from 0 and 1 you move on to 1 and 1, then to 1 and 2, to 2 and 3… Complete this function. How many calls does it make for `fib 90`?

   ```text
   fib :: Int -> Int
   fib n = advance 0 1 n

   advance :: Int -> Int -> Int -> Int
   advance a b 0 = a
   advance a b n = ???
   ```

8. **The Towers of Hanoi.** You have to move a tower of disks from one peg to another, one at a time and without ever putting a disk on top of a smaller one, with the help of a third peg. To move `n` disks: you move the top `n - 1` to the free peg, you move the big one, and you move the `n - 1` on top of it again. Write `hanoi :: Integer -> Integer`, which says **how many moves** it takes. The legend speaks of a tower of 64 disks. Does the result ring a bell?
::::

## Answers

1. It opens down to 0, and then it multiplies as it closes:

   ```text
     mystery 4
   = 2 * mystery 3
   = 2 * (2 * mystery 2)
   = 2 * (2 * (2 * mystery 1))
   = 2 * (2 * (2 * (2 * mystery 0)))
   = 2 * (2 * (2 * (2 * 1)))
   = 2 * (2 * (2 * 2))
   = 2 * (2 * 4)
   = 2 * 8
   = 16
   ```

   It calculates the powers of 2: `mystery n` is 2ⁿ.

2. Almost the same as the sum, but multiplying. The small case has to give 1; if it gave 0, everything would be 0.

   ```text
   factorial :: Integer -> Integer
   factorial 0 = 1
   factorial n = n * factorial (n - 1)
   ```

3. The easiest case is raising to the power of 0, which gives 1. It gets smaller by lowering the exponent. And if you already knew 2⁹, you'd still have to multiply by 2 once more.

   ```text
   power :: Integer -> Integer -> Integer
   power _ 0 = 1
   power x n = x * power x (n - 1)
   ```

4. In `countdown`, the small case comes second, and `countdown n` fits everything, including 0. All you have to do is swap the lines. `evens` does get closer, but it **skips it**: from 7 it goes through 5, 3, 1 and −1, and never lands on 0. You fix it with a guard:

   ```text
   evens n
     | n <= 0    = 0
     | otherwise = n + evens (n - 2)
   ```

5. The last digit, plus the sum of the others:

   ```text
   sumDigits :: Int -> Int
   sumDigits n
     | n < 10    = n
     | otherwise = n `mod` 10 + sumDigits (n `div` 10)
   ```

6. The small case is the empty string:

   ```text
   copies :: Int -> String -> String
   copies 0 _    = ""
   copies n text = text ++ copies (n - 1) text
   ```

::::{div}
:class: afondo
7. You move forward one place, and there's one less to go:

   ```text
   advance a b n = advance b (a + b) (n - 1)
   ```

   For `fib 90` it makes 91 calls to `advance`, instead of more than nine quintillion, and it answers right away: 2880067194370816120.

8. Two towers of `n - 1` disks and one move:

   ```text
   hanoi :: Integer -> Integer
   hanoi 0 = 0
   hanoi n = 2 * hanoi (n - 1) + 1
   ```

   For 64 disks it takes 18446744073709551615 moves. That's 2⁶⁴ − 1: the same as the grains of wheat on the chessboard, in chapter 3! At one per second, it would take more than 580 billion years.
::::
