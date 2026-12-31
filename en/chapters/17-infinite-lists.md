---
title: "Infinite lists"
subtitle: The numbers at the fish counter
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

At the fish counter there's a red machine with a roll of paper: “Take a number”. Each customer who arrives pulls on the strip and tears off the next one: 41, 42, 43…

Nobody prints all the numbers for the day in the morning. The machine doesn't know how many customers will come, and it doesn't care: each number is made when somebody pulls. And the roll, in practice, never ends; when it runs out, somebody puts in another one and the counting goes on.

The one who decides how many numbers come out isn't the machine. It's the customers.

## The question

The previous chapter ended with `map double [1, 2, 3]`: there were three numbers to double, and `first` decided that only one was needed. If it's always somebody else who decides how much data is used, does the list need to **end**?

Can a program store a list that never ends, and use only the piece it needs?

## The idea

:::{important} A list with no end is a list with its tail closed
`[1 ..]` is all the numbers from 1 on, with no end. It isn't a trick: it's a list like any other, `1 : [2 ..]`, whose rest is a **closed box** (chapter 16). Each time somebody needs the next car, the box is opened and a new car appears with another closed box behind it. As long as nobody wants to get to the end, nothing happens.
:::

That's why an infinite list doesn't take up infinite memory: in memory there are only the cars that have already been asked for, and a box with the calculation that makes the rest.

## Building it

### 1 · A roll that never ends

In chapter 7, `filter (< 5) [1 ..]` got stuck: it printed `[1,2,3,4` and kept looking forever. The problem wasn't the infinite list. It was that nobody said how many numbers were needed.

:::{tip} Predict
Now `take` says how many. Will it get stuck?
:::

```haskell
main :: IO ()
main = print (take 3 (filter even [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-1.json","config":{"etiqueta":"take","idea":"take asks for a car; filter pulls on the roll until it finds an even one. With three, it's over.","titulo":"Three even numbers from a roll with no end"}}
```

`[2,4,6]`, and it finishes. `take` asks `filter` for a car; `filter` pulls on `[1 ..]` until it finds an even number, the 2, and hands it over. That happens three times. When `take` has three, it doesn't ask for more, and not one more number comes off the roll: the 7 never gets made.

### 2 · Who decides how much

There are two ways of saying “up to here”. `take n` counts. `takeWhile` looks: it keeps the cars **while** they satisfy a condition, and stops at the first one that doesn't. It's the `keepWhile` function from exercise 8 in chapter 7.

:::{tip} Predict
The squares of all the numbers, with no end. Which is the last square `takeWhile` has to calculate to know that it must stop?
:::

```haskell
squares :: [Int]
squares = map (^ 2) [1 ..]

main :: IO ()
main = print (takeWhile (< 30) squares)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-2.json","config":{"etiqueta":"takeWhile","idea":"Look at the memory at the end: how many squares have been calculated, and what's left in the tail's box?","titulo":"The squares less than 30"}}
```

`[1,4,9,16,25]`. But in memory there are **six** squares: to know that it had to stop, `takeWhile` had to look at the 36. Behind it, the tail is still closed: `map (^ 2) [7 ..]`.

With `filter (< 30)` instead of `takeWhile`, the answer would be the same… and it would never finish. In GHCi you see `[1,4,9,16,25` and it stays there waiting, until you press Ctrl+C. `filter` doesn't know that the squares keep growing: as far as it's concerned, after the 36 there could be a 3.

:::{warning} What never finishes
With a list that has no end, anything that has to get to the last car never finishes: `length`, `sum`, `last`, `reverse`, `maximum`, `foldl`. Neither does a `filter` that's looking for something that will never come. What does finish is whatever settles for a piece: `take`, `takeWhile`, `!!`, `head`, `zip` with a short list, `foldr` with a function that stops soon (chapter 8).
:::

### 3 · Making lists with no end

You don't have to write the recursion by hand. The library comes with several machines:

| You write | It gives | What it's like inside |
|---|---|---|
| `[1 ..]` | `1, 2, 3, 4…` | counting from a number |
| `[7, 14 ..]` | `7, 14, 21, 28…` | counting by 7s |
| `repeat 'a'` | `'a', 'a', 'a'…` | `repeat x = x : repeat x` |
| `cycle [1, 2, 3]` | `1, 2, 3, 1, 2, 3…` | the list, over and over |
| `iterate (* 2) 1` | `1, 2, 4, 8, 16…` | `iterate f x = x : iterate f (f x)` |

And a list with no end makes a good partner for one that does end. To number the letters of a word you don't need to know how many it has:

:::{tip} Predict
`zip` joins two lists into pairs. One has no end. How many pairs do you get?
:::

```haskell
main :: IO ()
main = print (zip [1 ..] "word")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-3.json","config":{"etiqueta":"zip","idea":"zip stops as soon as one of the two ends. Which one ends first?","titulo":"Numbering without counting"}}
```

`[(1,'w'),(2,'o'),(3,'r'),(4,'d')]`. `zip` stops as soon as **one** of the two ends. Here the word decides, and only four numbers get used. (In step 10 a fifth one does come off the roll: `zip` looks at its first list first, and only then sees that there are no letters left.)

### 4 · Producing and choosing

Newton's method for the square root of `n` starts with any positive number, `x`, and improves it again and again with `(x + n / x) / 2`. The approximations to the square root of 2, starting at 1, are 1, 1.5, 1.4167, 1.41422… and each one gets closer.

How many times do you have to improve it? It depends on the precision you want. The usual thing would be to write a loop that improves and checks at the same time. With a list that has no end, there are **two separate programs**: one makes all the approximations, without ever stopping, and the other looks at them and decides when they're good enough.

:::{tip} Predict
`iterate` makes the infinite list of approximations. `within` looks for two in a row that differ by at most one thousandth. How many approximations end up being calculated?
:::

```haskell
next :: Double -> Double -> Double
next n x = (x + n / x) / 2

within :: Double -> [Double] -> Double
within eps (a : b : rest)
  | abs (a - b) <= eps = b
  | otherwise          = within eps (b : rest)

main :: IO ()
main = print (within 0.001 (iterate (next 2) 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-4.json","config":{"etiqueta":"Newton","idea":"iterate only makes the next approximation when within needs it to compare.","titulo":"The square root of 2, one approximation at a time"}}
```

`1.4142135623746899`. (On the board, `0.001` shows up as `1.0e-3`: that's how Haskell writes small numbers.) Five approximations were calculated: the fourth and the fifth differ by two millionths, and it stopped there. The sixth was never made.

What matters is the separation. If tomorrow you want another rule for stopping, you don't touch `next` or `iterate`: you write another function like `within` (exercise 6). And if you want another method for getting closer, you don't touch `within`. It's one of the examples John Hughes used to defend laziness in *Why Functional Programming Matters*: being lazy lets you **glue** together two programs that in another language would have to be mixed up with each other.

### 5 · The primes

One way to get the primes: the first number in the list, 2, is prime. You remove its multiples, and what's left starts with a prime, 3. You remove the multiples of 3, and so on forever.

:::{tip} Predict
How many filters does the 7 have to get through before it comes out?
:::

```haskell
notMultiple :: Int -> Int -> Bool
notMultiple p x = x `mod` p /= 0

sieve :: [Int] -> [Int]
sieve (p : xs) = p : sieve (filter (notMultiple p) xs)

primes :: [Int]
primes = sieve [2 ..]

main :: IO ()
main = print (take 4 primes)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-5.json","config":{"etiqueta":"primes","idea":"Each new prime puts one more filter in front of the roll. Watch the tower grow.","titulo":"A tower of filters"}}
```

`[2,3,5,7]`. Each prime that comes out adds a `filter` to the tower. In the end, to come out as a prime, a number has to get through the filters of all the primes before it: the 7 goes through the ones for 2, 3, and 5.

It's pretty, and Haskell books often call it the “sieve of Eratosthenes”. It isn't. Melissa O'Neill explained it in *The Genuine Sieve of Eratosthenes* (*Journal of Functional Programming*, 2009): the real sieve crosses out the multiples of each prime by counting by *p*s, without dividing; this program tries dividing each number by the primes before it, one by one, until one of them divides it. It's **trial division**, and it's much slower for large numbers.

::::{div}
:class: afondo
### 6 · A list that reads itself

The Fibonacci numbers: 0, 1, and each one is the sum of the two before it. If you put the list below itself, shifted by one place, and add in columns, you get the same list, shifted by two places:

```text
         0   1   1   2   3   5   8 …   fibs
         1   1   2   3   5   8  13 …   drop 1 fibs
      +  ─────────────────────────
         1   2   3   5   8  13  21 …   what comes after the 0 and the 1
```

You can write that just as it is:

```haskell
fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

main :: IO ()
main = print (take 6 fibs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinite-lists-6.json","evaluador":{"comparte":true},"config":{"etiqueta":"in depth","idea":"The two lists zipWith is given are pieces of fibs itself. Look at what happens in memory when 0 + 1 is calculated.","titulo":"Fibonacci, biting its own tail"}}
```

`[0,1,1,2,3,5]`. `fibs` uses itself to make itself, and it works because each car only needs the **ones before it**, which are already made. The two lists `zipWith` is given aren't copies: they're `fibs` itself, read from two places. When `0 + 1` is calculated, the result appears at the same time in the list and in what `zipWith` is going to add next.

And since each car is calculated once (chapter 16), it's fast. In chapter 5, `fib 40` made more than 300 million calls. Here, `fibs !! 90` does about ninety additions and gives `2880067194370816120`, the same number you got in exercise 7 of that chapter.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| All the numbers from 1 on | `[1 ..]` | `count(1)`, from `itertools` | There are no lists without an end: `def from_ n := n :: from_ (n + 1)` doesn't compile |
| The first three | `take 3` | `islice(…, 3)` | |
| While a condition holds | `takeWhile` | `takewhile` | |
| Repeating | `repeat`, `cycle`, `iterate` | `repeat`, `cycle` | |
| Using it twice | You get the same thing: what's been calculated stays | A generator **gets used up**: the second time, it picks up where it left off | |
| An infinite object | A list | A generator | A function `ℕ → α`, or a `Std.Stream` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Lean everything has to end, and a `List` can't be infinite: Lean doesn't accept it because it can't prove that the definition ends. Infinite sequences are written as functions of the natural numbers.
:::

## Connections

- **History.** The sieve for primes with lazy lists was made popular by David Turner, the author of the languages SASL and Miranda, forerunners of Haskell. According to O'Neill, it's been in introductions to functional programming since 1975. Newton's method with `iterate` and a separate stopping rule is section 4.1 of *Why Functional Programming Matters* (John Hughes), where `iterate` is called `repeat`.
- **Hamming's numbers.** The numbers whose only prime factors are 2, 3, and 5, in order and with no repeats: 1, 2, 3, 4, 5, 6, 8, 9, 10, 12… Edsger Dijkstra proposed them in *A Discipline of Programming* (1976), in a chapter titled “An Exercise Attributed to R. W. Hamming”. With lists that have no end, you write them like `fibs`: a list that reads itself (exercise 7).
- **Mathematics.** On the board, a sequence can be infinite without any problem: *a*ₙ = 1/(*n* + 1) for all *n*. Nobody writes out all its terms; you give the rule and calculate whichever one you need. A lazy list is exactly that: the rule, and the terms somebody has asked for.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"python","ruta":"/chapters/loops","texto":"The countdown to liftoff and the trap of the infinite loop: there, a loop that never ends is an error; here, a list that never ends is data."},
{"libro":"lean","ruta":"/capitulos/sucesiones","texto":"1, ½, ⅓, ¼…: there an infinite sequence is a function of the natural numbers, and you prove what it approaches."},
{"libro":"sql","ruta":"/chapters/with","texto":"WITH RECURSIVE: a query that uses itself, like fibs, and that can go around forever if the data has a cycle."}
]}
```

## What is still missing

`fibs` and `primes` keep in memory all the cars somebody has asked for. With `take 4` it doesn't matter. But what if a program asks for the millionth prime, or adds up a hundred million numbers from a roll with no end? Closed boxes take up space too, as we saw with `foldl` in chapter 8.

When is laziness expensive, and how do you find out where the memory is being used?

## Exercises

1. **Doubling.** What does `take 5 (iterate (* 2) 1)` give?

2. **Repeating.** What do `take 7 (cycle [1, 2, 3])` and `take 3 (repeat 'a')` give?

3. **Multiples of 7.** Write the multiples of 7 less than 100 with `[7, 14 ..]`. Why doesn't `filter (< 100) [7, 14 ..]` work?

4. **Does it finish?** Which of these finish, and what do they give? `head (dropWhile (< 1000) (map (^ 2) [1 ..]))`, `length (take 5 [1 ..])`, `take 5 (reverse [1 ..])`.

5. **The Collatz trip.** With ``collatz n = if even n then n `div` 2 else 3 * n + 1``, what does `takeWhile (/= 1) (iterate collatz 6)` give? How many steps are there from 27 to 1?

6. **Another rule.** The square root of 0.000001 is 0.001. What does `within 0.001 (iterate (next 0.000001) 1)` give? Write `relative`, which stops when **the ratio** between two approximations in a row gets close to 1 (`abs (a / b - 1) <= eps`), without touching `next` or `iterate`.

::::{div}
:class: afondo
7. **Hamming.** With `merge`, which joins two sorted lists into one, also sorted and with no repeats, complete `hamming = 1 : merge (map (* 2) hamming) (merge (map (* 3) hamming) (map (* 5) hamming))`. Write `merge` and calculate the first 15.

8. **Fibonacci, number 90.** What does `fibs !! 90` give? Why does it take so little time, if the `fib` from chapter 5 would have needed more than nine quintillion calls?
::::

## Answers

1. `[1,2,4,8,16]`.

2. `[1,2,3,1,2,3,1]` and `"aaa"`: a list of characters is printed as text.

3. With `takeWhile`, which stops at the first number that doesn't satisfy the condition:

   ```text
   takeWhile (< 100) [7, 14 ..]
   ```

   It gives `[7,14,21,28,35,42,49,56,63,70,77,84,91,98]`. `filter (< 100)` would give those same numbers and then keep looking, forever, in case another one less than 100 came along.

4. The first gives `1024`, the first square that isn't less than 1000. The second gives `5`: `length` counts a piece that does end. The third doesn't finish: to turn a list around you have to get to the end.

5. `[6,3,10,5,16,8,4,2]`. From 27 there are 111 steps, and on the way it climbs to 9232:

   ```text
   length (takeWhile (/= 1) (iterate collatz 27))
   ```

6. `within 0.001` gives `1.2961915927068783e-3`, almost 30% more than the real root: with such small numbers, a difference of one thousandth is a huge amount. With the ratio that doesn't happen:

   ```text
   relative :: Double -> [Double] -> Double
   relative eps (a : b : rest)
     | abs (a / b - 1) <= eps = b
     | otherwise              = relative eps (b : rest)
   ```

   `relative 0.001 (iterate (next 0.000001) 1)` gives `1.0000001533016628e-3`. We've changed the rule without touching the method: it's the separation from section 4, and the same fix that Hughes proposes.

::::{div}
:class: afondo
7. `merge` compares the first item of each list and takes out the smaller one; if they're equal, it takes out one and moves forward in both:

   ```text
   merge :: [Integer] -> [Integer] -> [Integer]
   merge (x : xs) (y : ys)
     | x < y     = x : merge xs (y : ys)
     | x > y     = y : merge (x : xs) ys
     | otherwise = x : merge xs ys
   ```

   `take 15 hamming` gives `[1,2,3,4,5,6,8,9,10,12,15,16,18,20,24]`. `merge` doesn't need a case for the empty list: here neither of them ends.

8. `2880067194370816120`. Each car of `fibs` is calculated once and stays in memory, so car 90 costs one more addition than car 89. The `fib` from chapter 5 calculated each number again from scratch in each branch.
::::
