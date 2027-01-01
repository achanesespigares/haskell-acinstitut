---
title: "Performance: measuring"
subtitle: The cake order
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You walk into the bakery, order a chocolate cake, and look at your watch: thirty seconds. That was fast! But you don't have any cake. The baker has only written down the order in her notebook. To find out how long a cake takes you have to keep timing until it's in your hands.

And just once isn't enough. One day the oven was already hot; another day, there was a line. If you want the bakery to work faster, don't just give it a new mixer without asking. The baker writes down how long each thing takes, and it turns out that the cake spends almost all the time in the oven.

## The question

In chapter 24, the threads ran at the same time on two processors. But did the program go any faster? To find out, you have to measure, and the laziness from chapter 16 makes that harder: in Haskell, a calculation may not have been done yet when you look at the clock.

How do you really measure how long a program takes, and where its time goes, without fooling yourself?

## The idea

:::{important} Measure the work done, many times, and ask before you change anything
Measuring means timing work **that has really been done**, repeating it **many times**, and looking at the measurement in the middle: the **median**.

In Haskell there are two traps that come from laziness: timing something that hasn't been calculated yet, and timing something that was already calculated earlier. And before improving anything, you ask the **profiler** where the time goes.
:::

In this chapter we measure time. We already measured memory in chapter 18, with `+RTS -s` and `-hT`. The times in the examples are from the test machine, an Intel Xeon at 2.1 GHz. On yours they'll be different: what counts is how much faster one is than the other.

## Building it

### 1 · A stopwatch

`getMonotonicTime`, from `GHC.Clock`, gives the seconds that have passed since a fixed moment. Subtract two readings and you get how long whatever was in between took.

:::{tip} Predict
Between `t0` and `t1` the numbers from 1 to ten million are added up. What will the stopwatch say?
:::

```text
import Control.Exception (evaluate)
import GHC.Clock (getMonotonicTime)
import Text.Printf (printf)

main :: IO ()
main = do
  t0 <- getMonotonicTime
  let s = sum [1 .. 10000000 :: Int]
  t1 <- getMonotonicTime
  printf "without evaluate: %.4f s\n" (t1 - t0)
  t2 <- getMonotonicTime
  _ <- evaluate s
  t3 <- getMonotonicTime
  printf "with evaluate:    %.4f s\n" (t3 - t2)
  t4 <- getMonotonicTime
  _ <- evaluate s
  t5 <- getMonotonicTime
  printf "once more:        %.4f s\n" (t5 - t4)
  print s
```

```text
without evaluate: 0.0000 s
with evaluate:    0.1441 s
once more:        0.0000 s
50000005000000
```

Both traps show up at once:

- **Without `evaluate`**, the stopwatch says 0. `let s = …` doesn't add anything: it writes down the order, like the baker. The addition would be done when somebody needed `s`.
- **`evaluate`**, from `Control.Exception`, is an action that forces the calculation now. With it, the sum takes 0.14 seconds.
- **Once more**, 0. `s` is already calculated, and Haskell doesn't repeat a calculation it has already done (chapter 16): the second time costs nothing.

```haskell
sumTo :: Int -> Int
sumTo n = sum [1 .. n]

main :: IO ()
main = do
  let s = sumTo 4
  print (s + s)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/25-measuring-1.json","config":{"etiqueta":"once","idea":"s is used twice, but sumTo 4 is calculated only once. Watch the memory: after the first time, s is already 10.","titulo":"s + s"}}
```

`20`. If you timed the second `s`, you'd be measuring nothing.

### 2 · Many times, and the one in the middle

To make the program calculate the sum again each time, we put it in a function, `sumTo n`, and call it with a different number on each pass.

```text
sumTo :: Int -> Int
sumTo n = sum [1 .. n]

stopwatch :: IO a -> IO Double
stopwatch action = do
  t0 <- getMonotonicTime
  _ <- action
  t1 <- getMonotonicTime
  return (t1 - t0)

main :: IO ()
main = do
  ts <- mapM (\k -> stopwatch (evaluate (sumTo (10000000 + k)))) [1 .. 9]
  mapM_ (printf "%.4f\n") ts
  printf "median: %.4f\n" (sort ts !! 4)
```

`stopwatch` receives any action and says how long it took. `sort` is the one from `Data.List`.

```text
0.1052
0.1012
0.1024
0.1014
0.1020
0.1048
0.1317
0.1320
0.1340
median: 0.1048
```

Nine measurements of the same work, and the last three are 30% slower. The computer is doing other things at the same time, and GHC's garbage collector (the part that throws away what's no longer used) comes in whenever it likes. Once they're sorted, the one in the middle, the fifth, is the **median**: 0.1048. An odd measurement, very slow or very fast, doesn't move it, but it does move the average.

### 3 · Only the first layer

`evaluate` calculates, but only until it knows **what shape** the result has. With a number, that's the entire number. With a list, it's enough to know whether it's empty or has a first item, and the rest is left undone: `evaluate` opens the list **from the outside**, up to the weak head normal form from chapter 16.

```text
  let xs = [1 .. 1000000] :: [Int]
  a <- stopwatch (evaluate (map (* 2) xs))
  b <- stopwatch (evaluate (force (map (* 2) xs)))
  printf "evaluate: %.6f  force: %.4f\n" a b
```

```text
evaluate: 0.000002  force: 0.1502
```

Two millionths of a second, without doubling a single number. **`force`**, from `Control.DeepSeq` (it comes with GHC, as in chapter 18), opens the entire list and each item. Now the work really gets done: 0.15 seconds.

Between the two there's a middle ground. `length` goes through the list to count its cars, but it doesn't need to know what's inside:

```haskell
main :: IO ()
main = do
  let xs = map (* 2) [1, 2, 3]
  print (length xs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/25-measuring-2.json","config":{"etiqueta":"the list's spine","idea":"length counts the cars in the list. Look at what happens to (* 2) 2: it appears, but nobody calculates it.","titulo":"length of a list that hasn't been calculated","entera":true}}
```

`3`, and not a single number doubled. Timing `evaluate (length …)` measures going through the list, not calculating its items. When you measure in Haskell you have to ask yourself how much of the work has really been done.

### 4 · Where does the time go?

This is the word counter from chapters 22 and 23, with a test text of 60,000 words taken from a thousand different ones. `frequencies` is written in the simplest way: for each different word (`nub`, from `Data.List`), it counts how many times it appears by going through the entire text.

```text
count :: String -> [String] -> Int
count w ws = length (filter (== w) ws)

frequencies :: [String] -> [(String, Int)]
frequencies ws = [ (w, count w ws) | w <- nub ws ]

main :: IO ()
main = print (mostFrequent (frequencies (wordsIn text)))
```

It takes 2.4 seconds. Which part takes so long? You don't have to guess: you ask the **profiler**.

```text
$ ghc -prof -fprof-auto -rtsopts profile.hs
$ ./profile +RTS -p
```

`-prof` prepares the program for profiling; `-fprof-auto` puts a **cost center** on each function, a separate account of what's spent in it. When it finishes, the program leaves `profile.prof`. In its tree, the column that matters is the percentage of **inherited** time: the function's own time plus the time of everything it calls. Trimmed, with only the program's functions:

```text
                 entries   %time inherited
 main                  1       98.2
  frequencies          1       97.5
   count             976       62.6
  wordsIn              1        0.6
   clean          239999        0.1
 text                  1        1.8
```

`frequencies` takes 97.5% of the time. Of those 97.5 points, 62.6 go to `count`, which is called 976 times, once per different word. The rest goes to `nub`, which compares each word with all the ones already seen. And `clean`, the function we changed in chapters 22 and 23, takes 0.1%: nobody would ever notice if you made it faster.

What has to change is the way of counting. With the `Map` from chapter 15, each word is written down just once:

```text
frequencies :: [String] -> [(String, Int)]
frequencies ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])
```

Both versions print the same thing:

```text
[("aab",1472),("aib",1234),("aeb",833)]
```

But when you time them with `time`, the slow one takes 2.42 seconds and the fast one takes 0.14: it's about seventeen times faster. One detail about the profile: with `-prof`, the slow program takes 7 seconds instead of 2.4. Profiling costs time: you can trust the profile's **percentages**, but not its seconds.

### 5 · Measuring what's going to be used

The sum from section 2, compiled with `ghc -O1`:

```text
0.0067
0.0066
0.0064
…
median: 0.0065
```

0.0065 seconds compared with 0.1048: about sixteen times faster, without changing a letter of the program. With `-O1`, GHC realizes that there's no need to build the list `[1 .. n]` and adds up the numbers as it goes. `+RTS -s` confirms it: `print (sum [1 .. 10000000 :: Int])` allocates 880 MB without optimizing and 50 KB with `-O1`.

Plain `ghc` compiles without optimizing; `cabal build` compiles with `-O1` (it says so at the start: *Build profile: -w ghc-9.14.2 -O1*, chapter 22). You have to measure the program the way it's going to be used. And always compare with the same options: `-O1` can even make the race from chapter 24 disappear.

::::{div}
:class: afondo
### 6 · Time and memory together

`+RTS -s` (chapter 18) also gives the time, split into what the program itself uses (`MUT`) and what the garbage collector uses (`GC`). The two versions of the counter, compiled with `-rtsopts`:

```text
                            slow           fast
bytes allocated       93,939,160    120,292,704
maximum residency      4,645,824        243,096
MUT time                  2.238s         0.109s
GC time                   0.038s         0.004s
```

The fast one **allocates more** memory in total, 120 MB compared with 94, and even so it goes twenty times faster. Allocating memory in GHC is cheap; what was expensive was going through the text 976 times. What does go down a lot is the memory in use at any one moment (`maximum residency`): from 4.6 MB to 0.24.

So one measurement isn't enough to say which is better: you have to know what's been measured.

**With a library.** `tasty-bench`, from Hackage, does methodically what we've done by hand in this chapter. You install it with Cabal, like QuickCheck in chapter 23: just add `tasty-bench` to the `build-depends`.

```text
import Test.Tasty.Bench

main :: IO ()
main = defaultMain
  [ env (return (wordsIn text)) (\ws -> bgroup "frequencies"
      [ bench "slow" (nf slow ws)
      , bcompare "slow" (bench "fast" (nf fast ws))
      , bench "fast, outside only" (whnf fast ws)
      ])
  ]
```

```text
All
  frequencies
    slow:               OK
      2.021 s ± 144 ms
    fast:               OK
      25.2 ms ± 1.5 ms, 0.01x
    fast, outside only: OK
      24.3 ms ± 837 μs
```

- `env` prepares the data once, before measuring: the list of words isn't included in the time.
- `nf slow ws` calculates all of `slow ws`, and `whnf` only from the outside. Both ask for **the function and the data separately** (exercise 8 says why).
- Each measurement is repeated, doubling the number of times, until the deviation goes below 5%. The `±` is two standard deviations, and `0.01x` is how long the fast one takes compared with the slow one: about eighty times less.

The last line has a surprise. Calculating only the outside costs almost the same as calculating everything: 24.3 ms compared with 25.2. To give the first pair of `Map.toList` you have to build the entire `Map`. Calculating from the outside isn't always cheap.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| A stopwatch | `getMonotonicTime`, from `GHC.Clock` | `time.perf_counter()` | `IO.monoNanosNow` |
| Can you time something without calculating it? | Yes, because of laziness: you need `evaluate`, or `force` | No: the addition is done on the line with the `sum` | No: the `let` already calculates |
| Repeating and comparing | By hand, or with `tasty-bench` or `criterion` (Hackage) | `timeit.repeat`, in the standard library | By hand |
| Where the time goes | `-prof` and `+RTS -p` | `cProfile`, in the standard library | Not tried here |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36: the sum from 1 to ten million takes 0.19 s in Python and 1.6 s in Lean with `lean --run`, which interprets the program instead of compiling it.
:::

## Connections

- **Knuth.** Donald Knuth wrote it in 1974, in *Structured Programming with go to Statements*: programmers waste enormous amounts of time worrying about the speed of parts that don't matter, and small improvements should be forgotten 97% of the time. But not the 3% that does matter, and to find it he asked for tools that would say where the time goes. The sentence people quote, without the rest, is the one in the middle: *premature optimization is the root of all evil*.
- **GHC's profiler.** Measuring where the time goes is harder in a lazy language: the program isn't carried out in the order it's written in, and what's calculated in one place is paid for in another. Patrick Sansom and Simon Peyton Jones solved it in Glasgow with **cost centers**: Sansom in his 1994 thesis, and both of them at POPL 1995, with the first profiler of time and memory for a compiled language of this kind. It's the `-prof` from section 4.
- **Measuring methodically.** Bryan O'Sullivan published `criterion` in September 2009, and it's still maintained. Andrew Lelechenko wrote `tasty-bench` in 2021, lighter and used in the same way: the one in section 6.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/chapters/measuring","texto":"The commute: one day tells you almost nothing; you have to measure many and keep the median. There black_box does what evaluate does here: it keeps the compiler from skipping the work."},
{"libro":"c","ruta":"/chapters/performance","texto":"Two programs with the same instructions, one five times slower just because of the order in which it reads memory. There, as here, the profiler says where the work goes."},
{"libro":"julia","ruta":"/chapters/performance","texto":"The first call takes longer than the next ones because Julia compiles: another way of measuring something that isn't the work."},
{"libro":"cpp","ruta":"/chapters/performance","texto":"The counterweight backstage: there you measure with -O2 and the median, and a sum whose result nobody uses disappears, like a calculation nobody asks for here."}
]}
```

## What is still missing

Chapter 25 closes Part V: the program can now be split into modules, is tested with QuickCheck, does several things at once, and is measured. What's missing is putting it all together in a real program.

The word counter has appeared in chapters 22, 23, and 25, always with toy examples. How long does it take with all of *Don Quixote*? And does it give the same words, with the same counts, as the counters in C and in Rust?

## Exercises

1. **Predict.** What does `stopwatch (return (sumTo 10000000))` say? Why?

2. **Average and median.** Five measurements: 0.10, 0.10, 0.11, 0.10, and 0.95. What are the average and the median? Which one better describes how long it takes?

3. **The same sum nine times.** If in section 2 you time `evaluate (sumTo 10000000)` nine times, with the same number, what happens with plain `ghc`? What about with `ghc -O1`?

4. **Counting without calculating.** Let `xs` be a list of a million doubled numbers that haven't been calculated yet. Order these from fastest to slowest: `evaluate xs`, `evaluate (length xs)`, and `evaluate (force xs)`.

5. **Reading the profile.** In the profile in section 4, `clean` has 239,999 entries and `count` has 976. What does each number count?

6. **Cabal's options.** If you measure a program with `ghc program.hs` but then use it compiled with `cabal build`, what's wrong with your measurement?

::::{div}
:class: afondo
7. **Predict with `+RTS -s`.** Before looking at the table in section 6: which of the two versions of the counter will allocate more memory in total? And which one will take up more at any one moment?

8. **Comparing two versions.** Write `ratio :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double`, which calculates all of each result nine times, alternating them, and gives the ratio of the two medians. What does it give with the two versions of `frequencies` and the list of words already calculated? Why does it receive the functions and the data, and not two actions like `evaluate (force (slow ws))`?
::::

## Answers

1. Almost nothing: 0.000001 s. `return` doesn't calculate what it returns. It puts the order in the bag without opening it, like the baker who writes down the cake.

2. The average is 0.272 and the median is 0.10. The median describes it better: the 0.95 is an odd measurement (another program, the garbage collector), and it drags the average up to almost triple.

3. With plain `ghc`, all nine take the same, about 0.09 s: each pass calculates it again. With `-O1`, the first one takes 0.004 s and the others take 0: GHC sees that `sumTo 10000000` is the same on every pass, moves it out of the passes, and calculates it just once. You're measuring the second cake, which was already made. That's why each pass in section 2 uses a different number.

4. `evaluate xs` (almost nothing: the first layer), then `evaluate (length xs)` (it goes through the million cars: 0.012 s), and then `evaluate (force xs)` (it also doubles each number: 0.12 s).

5. `clean` is called once per character in the text: 239,999. `count` is called once per different word: there are 976, and each call goes through all 60,000 words.

6. You're measuring the program without optimizing. `cabal build` compiles with `-O1`, which can change the time a lot: in section 5, sixteen times.

::::{div}
:class: afondo
7. The fast one allocates more in total (120 MB compared with 94), but it takes up much less at any one moment (0.24 MB compared with 4.6). Allocating in GHC is cheap: the collector quickly throws away what's no longer used.

8. For example (`NFData` and `force` are from `Control.DeepSeq`):

   ```text
   ratio :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double
   ratio f g x = do
     pairs <- mapM (\_ -> do
                tf <- stopwatch (evaluate (force (f x)))
                tg <- stopwatch (evaluate (force (g x)))
                return (tf, tg)) [1 .. 9 :: Int]
     let median xs = sort xs !! 4
     return (median (map fst pairs) / median (map snd pairs))
   ```

   On the test machine, `ratio slow fast ws` gives about 80. That's more than the seventeen in section 4, because there we were measuring the entire program, which also makes the text and splits it into words, and both versions pay the same for that.

   With two actions that are already built, the ratio is about 1.0. `evaluate (force (slow ws))` is a single value: the first pass calculates the frequencies and the others find them already done, so you're comparing nothing with nothing. It's the second trap from section 1. That's why `tasty-bench` and `criterion` ask for the function and the data separately: `nf slow ws`.
::::
