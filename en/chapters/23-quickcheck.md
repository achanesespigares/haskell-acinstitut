---
title: "Testing with QuickCheck"
subtitle: The toddler and the remote
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You give the TV remote to a three-year-old. She doesn't read the instructions: she presses buttons at random, fast, in combinations that would never occur to you. After a while, the TV freezes.

Now you want to know why. What the toddler pressed is a very long string of buttons. So you repeat it, taking out presses one at a time: if the TV still freezes, that press wasn't needed. In the end you're left with the shortest combination that freezes it: “menu, 7”. With that, you can understand the failure.

## The question

In chapter 22, `clean` was hidden inside the module `Words`, and you can change it without touching anything outside. But does `wordsIn` still do the same thing after the change? Trying three sentences isn't enough: Euler's formula in chapter 10 gave primes up to 39. And proving it every time you touch something is expensive.

Can the computer play the part of the toddler with the remote: try hundreds of random inputs and, if something fails, give you the smallest case?

## The idea

:::{important} One property, a hundred cases
A **property** is a function that gives a `Bool` and that should give `True` with **any** data. QuickCheck looks at the type of its arguments, makes random data of that type, and tests the property with a hundred cases.

If they all give `True`, it says `+++ OK, passed 100 tests.` If one gives `False`, it **shrinks** the data that failed, removing and simplifying as long as it keeps failing, and shows you the simplest case it finds: a **counterexample**.
:::

It's the half of chapter 10 that was missing. There, a single example that fails was enough to know that something is false. QuickCheck is a machine for finding that example.

:::{note} To compile the programs in this chapter
QuickCheck doesn't come with GHC: it's a Hackage package. The easiest way is a project like the one in chapter 22, with QuickCheck on the card:

```text
    build-depends:    base ^>=4.22, containers ^>=0.8, QuickCheck ^>=2.19
```

Then use `cabal run`. The first time, Cabal downloads QuickCheck and the two packages it needs, `random` and `splitmix`.

If you'd rather stick with plain `ghc`, install it with `cabal install --lib QuickCheck containers`. With just `--lib QuickCheck`, GHC can no longer see `containers`, and `import Data.Map` stops compiling: *It is a member of the hidden package ‘containers-0.8.1’*.
:::

## Building it

### 1 · The first property

:::{tip} Predict
Does turning a train around twice leave it as it was? With any train?
:::

```haskell
rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

prop_twice :: [Int] -> Bool
prop_twice xs = rev (rev xs) == xs

main :: IO ()
main = print (prop_twice [1, 2])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-1.json","config":{"etiqueta":"a property","idea":"A property is a function like any other. Watch rev turn the train around, turn it around again, and == compare the result with the one it started from.","titulo":"Turning around twice"}}
```

`True`. Nothing new: `prop_twice` is a function, and with `[1, 2]` it gives `True`. Its name starts with `prop_` by convention, so that you can see it's a property.

What's new is who chooses the data. Instead of `[1, 2]`, let QuickCheck choose:

```text
import Test.QuickCheck

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

prop_twice :: [Int] -> Bool
prop_twice xs = rev (rev xs) == xs

main :: IO ()
main = quickCheck prop_twice
```

```text
+++ OK, passed 100 tests.
```

`quickCheck` read `[Int]` in the signature of `prop_twice` and made a hundred lists of integers: the empty one, short ones, longer ones, with negatives. With all of them, the property gave `True`.

That isn't a proof. In chapter 10 we said it's true for any finite list, and it is. But QuickCheck's hundred lists are only a hundred. If they pass, it means that QuickCheck hasn't found a failure, not that there isn't one.

### 2 · A counterexample, shrunk

:::{tip} Predict
In chapter 10, somebody thought that reversing two trains hooked together is the same as reversing each one and hooking them together. What will QuickCheck say?
:::

```text
prop_reverse :: [Int] -> [Int] -> Bool
prop_reverse xs ys = rev (xs ++ ys) == rev xs ++ rev ys

main :: IO ()
main = quickCheck prop_reverse
```

```text
*** Failed! Falsified (after 3 tests and 4 shrinks):
[0]
[1]
```

You read it like this: it failed on the third test (*after 3 tests*), it shrank the data four times (*4 shrinks*), and the counterexample is `xs = [0]` and `ys = [1]`, one per line.

It's the toddler with the remote. The pair of lists that failed first was longer. QuickCheck tried removing cars and replacing their numbers with simpler ones, and it kept the smallest case that still failed: one car in each train. In chapter 10, we looked for the counterexample ourselves, `[1, 2]` and `[3]`. Here it found one by itself:

```haskell
rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

main :: IO ()
main = print (rev ([0] ++ [1]), rev [0] ++ rev [1])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-2.json","config":{"etiqueta":"the counterexample","idea":"The two sides of the property, with QuickCheck's counterexample: the same cars, in a different order.","titulo":"[0] and [1]","entera":true}}
```

`([1,0],[0,1])`: the same cars in a different order, so `prop_reverse [0] [1]` gives `False`. If you run it yourself, the number of tests and shrinks will be different, because the data is random. Sometimes you get `[1]` and `[0]`, the other way around. The size doesn't change: with fifty different seeds, it ends up with two trains of one car all fifty times.

The right rule, the one you proved in exercise 8 of chapter 10, hooks them together in the opposite order:

```text
prop_reverseGood :: [Int] -> [Int] -> Bool
prop_reverseGood xs ys = rev (xs ++ ys) == rev ys ++ rev xs
```

```text
+++ OK, passed 100 tests.
```

### 3 · What it doesn't see

Now for Euler. His formula n² + n + 41 gives primes for n = 0, 1, 2… up to 39. The property has a condition: `n` can't be negative.

```text
isPrime :: Int -> Bool
isPrime n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

prop_euler :: Int -> Property
prop_euler n = n >= 0 ==> isPrime (n * n + n + 41)

main :: IO ()
main = quickCheck prop_euler
```

You read `==>` as “if…, then…”. When QuickCheck makes a negative `n`, the condition isn't satisfied and that case **is discarded**: it neither passes nor fails. It just doesn't count. That's why the property no longer gives a `Bool`, but a `Property`, QuickCheck's type for properties with conditions.

```text
*** Failed! Falsified (after 53 tests):
40
```

40 · 40 + 40 + 41 = 1681 = 41 · 41. But run it again:

```text
*** Failed! Falsified (after 62 tests and 1 shrink):
49
```

49 · 49 + 49 + 41 = 2491 = 47 · 53. That's a counterexample too, but not the smallest one. Shrinking doesn't look for the smallest of all. It tries a few simpler candidates, like 0 or half the number, and keeps the last one that still fails. With fifty seeds, QuickCheck brings down the formula all fifty times, but it ends up at 40, at 44, or at 49.

And there are things it never sees. This property is false:

```text
main :: IO ()
main = quickCheck (withMaxSuccess 10000 (\n -> n < (1000 :: Int)))
```

```text
+++ OK, passed 10000 tests.
```

Ten thousand tests (`withMaxSuccess` changes the usual hundred), and not one has failed. QuickCheck starts with small data and makes it larger little by little. With its default settings, its `Int`s never go above 99. A failure that only appears with large numbers is one it won't find.

### 4 · Testing the laws

In chapter 14, the equality of fractions broke a law. In chapter 20, the cheating instance of `Pair` broke another. Both compiled: GHC doesn't check the laws. QuickCheck doesn't prove them either, but it puts them to the test in a moment.

```text
data Pair a = Pair a a deriving (Show, Eq)

instance Functor Pair where
  fmap f (Pair x y) = Pair (f y) (f x)

instance Arbitrary a => Arbitrary (Pair a) where
  arbitrary = Pair <$> arbitrary <*> arbitrary

prop_fmapId :: Pair Int -> Bool
prop_fmapId p = fmap id p == p

main :: IO ()
main = quickCheck prop_fmapId
```

QuickCheck knows how to make integers and lists, but not pairs of this kind: `Pair` is ours. The instance of **`Arbitrary`** teaches it how: a random pair is two random pieces of data, put together with `<$>` and `<*>`, the ones from chapter 20. QuickCheck's generators are an `Applicative` too. And you need `deriving Show` so that it can print the counterexample.

```text
*** Failed! Falsified (after 2 tests):
Pair (-1) 1
```

This time it didn't shrink anything: with a type of our own, QuickCheck doesn't know how to simplify it unless we tell it (section 6). Even so, you can see the failure:

```haskell
data Pair a = Pair a a deriving (Show, Eq)

instance Functor Pair where
  fmap f (Pair x y) = Pair (f y) (f x)

prop_fmapId :: Pair Int -> Bool
prop_fmapId p = fmap id p == p

main :: IO ()
main = print (fmap id (Pair 0 1), prop_fmapId (Pair 0 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-3.json","config":{"etiqueta":"the first law","idea":"fmap id should leave the pair as it was. Look at what the instance does with the two numbers.","titulo":"fmap id with the cheating pair"}}
```

`(Pair 1 0,False)`. `fmap id` turns the pair around, and the first law says that it shouldn't do anything.

Now take the fractions from chapter 14, whose `==` compares cross products, and test the transitive law: if a = b and b = c, then a = c.

```text
data Fraction = Fraction Int Int deriving Show

instance Eq Fraction where
  Fraction a b == Fraction c d = a * d == b * c

instance Arbitrary Fraction where
  arbitrary = Fraction <$> arbitrary <*> arbitrary

prop_trans :: Fraction -> Fraction -> Fraction -> Property
prop_trans a b c = (a == b && b == c) ==> a == c

main :: IO ()
main = quickCheck prop_trans
```

```text
*** Failed! Falsified (after 2 tests):
Fraction 1 1
Fraction 0 0
Fraction (-1) 1
```

1/1 = 0/0 and 0/0 = −1/1, but 1/1 isn't −1/1. The culprit, as in chapter 14, is the `Fraction 0 0` in the middle: with 0 on the top and 0 on the bottom, all its cross products give 0. With fifty seeds, QuickCheck brings the law down 43 times, and in all of them the fraction in the middle is `Fraction 0 0`. The other 7 times it gives up, for a reason you'll see in exercise 8.

### 5 · What was missing in chapter 22

At last, `wordsIn`. This `clean2` is shorter than the one in chapter 22: it only looks at the letters from a to z, lowercase or uppercase. Does it give the same thing?

```text
import Data.Char (isAlpha, toLower)
import Test.QuickCheck

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

clean2 :: Char -> Char
clean2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

wordsIn2 :: String -> [String]
wordsIn2 text = words (map clean2 text)

prop_same :: String -> Bool
prop_same t = wordsIn t == wordsIn2 t

main :: IO ()
main = quickCheck prop_same
```

```text
*** Failed! Falsified (after 6 tests and 3 shrinks):
"\15034"
```

A string with a single character, number 15034: that's how `show` prints characters that aren't ASCII. It's a Chinese character. `isAlpha` says that it's a letter, and `clean` leaves it alone; `clean2` changes it to a space. QuickCheck chooses one in every four characters from all of Unicode, and that's why it finds what you wouldn't have typed. In English, the failure is much closer to home:

```haskell
import Data.Char (isAlpha, toLower)

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

clean2 :: Char -> Char
clean2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

wordsIn2 :: String -> [String]
wordsIn2 text = words (map clean2 text)

main :: IO ()
main = print (wordsIn "café", wordsIn2 "café")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-4.json","config":{"etiqueta":"the é","idea":"The two cleaners with the same word. Notice what each one does with the é.","titulo":"“café”, with both cleaners","entera":true}}
```

`(["caf\233"],["caf"])`. The `\233` is the é, printed by `show` with its number, like the 15034 from before. The old one keeps the é; the new one changes it to a space, and `caf` is what's left.

The property doesn't say which of the two is right. It says that they **don't do the same thing**, and gives you the case so that you can see it. Here, the right one is the old one: `clean2` stays in the drawer, and `prop_same` stays in the project, for the next change.

::::{div}
:class: afondo
### 6 · Inside QuickCheck

**What it makes.** `collect` writes down each case on a list, and at the end QuickCheck says how many there were of each kind. With the length of the lists:

```text
main :: IO ()
main = quickCheck (\xs -> collect (length xs) (prop_twice xs))
```

```text
+++ OK, passed 100 tests:
 6% 0
 6% 11
 4% 19
 4% 4
…
```

Lists of all sizes, from the empty one to several dozen cars. QuickCheck increases a **size** from one test to the next, from 0 to 99: that's what limits the `Int`s in section 3 and the length of these lists.

**Custom generators.** A generator is a piece of data of type `Gen a`, and `Gen` is a monad: you can write it with `do`, as in chapter 21. These fractions have their numerator and denominator between 0 and 2:

```text
small :: Gen Fraction
small = do
  a <- elements [0, 1, 2]
  b <- elements [0, 1, 2]
  return (Fraction a b)

main :: IO ()
main = quickCheck (forAll small (\a -> forAll small (\b -> forAll small (\c ->
         (a == b && b == c) ==> a == c))))
```

`elements` chooses one from the list, and `forAll` uses that generator instead of the one from `Arbitrary`.

```text
*** Failed! Falsified (after 5 tests):
Fraction 1 1
Fraction 0 0
Fraction 0 1
```

**Teaching it to shrink.** `shrink` gives, for a piece of data, a list of simpler data to try. For a pair, that means the pairs you get by shrinking its two numbers, with the `shrink` QuickCheck already has for tuples of two:

```text
instance Arbitrary a => Arbitrary (Pair a) where
  arbitrary = Pair <$> arbitrary <*> arbitrary
  shrink (Pair x y) = [Pair a b | (a, b) <- shrink (x, y)]
```

```text
*** Failed! Falsified (after 3 tests and 3 shrinks):
Pair 0 1
```

Now it does shrink it, down to the simplest pair where turning it around makes a difference. Sometimes you get `Pair 1 0`, which is just as simple.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The property | `prop_reverse xs ys = …`, a function that gives a `Bool` | `def prop_reverse(xs, ys): return …`, the same | A statement: `rev (xs ++ ys) = rev xs ++ rev ys` |
| Testing it with random data | `quickCheck prop_reverse` | By hand: a loop with `random` | It doesn't come with Lean: it's in the Plausible package |
| Shrinking the counterexample | QuickCheck does it by itself | The loop gives the first one that fails, without shrinking | — |
| Checking the counterexample | `prop_reverse [0] [1]` gives `False` | `prop_reverse([0], [1])` gives `False` | `#eval` of the two sides gives `false` |
| Proving the right one | By hand, with equalities (chapter 10) | You can't | `induction` and `simp`; with the false one, a goal is left unsolved |

Checked with GHC 9.14.2 and QuickCheck 2.19, Python 3.13 (just the standard library), and Lean 4.36 without packages. Python also has a library that tests at random and shrinks, Hypothesis, which hasn't been used here.
:::

## Connections

- **History.** Koen Claessen and John Hughes started QuickCheck in 1998, almost for fun, at Chalmers University in Gothenburg, and published it at the ICFP conference in 2000, in Montreal. In 2010 it received the award for the most influential paper of that conference. The original was about three hundred lines of Haskell, and the idea has been copied in dozens of languages: proptest in Rust, Hypothesis in Python.
- **Testing and proving.** Edsger Dijkstra put it in writing in his *Notes on Structured Programming* (1970): testing a program can show that it has errors, but never that it doesn't. QuickCheck doesn't contradict him. It's very good at looking for errors, as in section 2, and sometimes it sees nothing, as in section 3. Only a proof, like the ones in chapter 10, says that there are none.
- **Mathematics.** In 1769 Euler conjectured that at least five fifth powers are needed to add up to a fifth power. It lasted almost two hundred years. In 1966, L. J. Lander and T. R. Parkin brought it down with a computer search, and their paper was five lines long: 27⁵ + 84⁵ + 110⁵ + 133⁵ = 144⁵. A single counterexample, found by a machine, like QuickCheck's.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/pruebas","texto":"The teacher who said “now check it”: there, proptest tests a property with a thousand random cases, like quickCheck here."},
{"libro":"c","ruta":"/chapters/testing","texto":"A thousand random pairs catch an overflow in midpoint that the tests written by hand didn't see. Exactly what QuickCheck doesn't see with its small Ints."},
{"libro":"python","ruta":"/chapters/testing-and-debugging","texto":"The bridge and the trucks: there each test is a case written by hand with its expected result. Here, QuickCheck chooses the cases."}
]}
```

## What is still missing

All QuickCheck has tested in this chapter is pure functions. With the same data, they always give the same result, and that's why a counterexample can be repeated and shrunk. But a large program does several things at once. If two parts take money out of the same piggy bank from chapter 22 at the same time, the result may depend on which one gets there first.

How do you do several things at once without them getting in each other's way?

## Exercises

1. **Predict.** Does `quickCheck (\xs -> rev xs == xs)` pass? If not, what will the shrunk counterexample be?

2. **Lengths.** Write a property that says that the length of `xs ++ ys` is the sum of the lengths. Does it pass?

3. **Sorting.** With `sort` from `Data.List` and this function:

   ```text
   sorted :: [Int] -> Bool
   sorted (x : y : zs) = x <= y && sorted (y : zs)
   sorted _            = True
   ```

   write the property “`sort` gives a sorted list”. Does it pass? Would it pass too if `sort` were `\_ -> []`? What's missing from the property?

4. **The dots on the ï.** What do `wordsIn "naïve idea"` and `wordsIn2 "naïve idea"` give?

5. **A square.** Does `quickCheck (\n -> n * n >= (0 :: Int))` pass? Is it true for any `Int`? Try `3037000500 * 3037000500`.

6. **The second law.** For the cheating `Pair`, write `fmap ((+ 1) . (* 2)) p == fmap (+ 1) (fmap (* 2) p)` as a property. Does it break that one too? With which pairs does it fail?

::::{div}
:class: afondo
7. **Shrinking without `shrink`.** The `shrink` in section 6 uses the one for tuples. Write it without that one, with two list comprehensions: one that shrinks the first number and another the second. What counterexample does `prop_fmapId` give now?

8. **It gives up.** With this generator of fractions with a denominator between 1 and 10:

   ```text
   positive :: Gen Fraction
   positive = do
     a <- arbitrary
     b <- choose (1, 10)
     return (Fraction a b)
   ```

   What does QuickCheck say about the transitive law with `forAll positive`? Why isn't it an `OK`?
::::

## Answers

1. It doesn't pass:

   ```text
   *** Failed! Falsified (after 6 tests and 2 shrinks):
   [0,1]
   ```

   Sometimes you get `[1,0]`. The empty list and the lists with one car are the same in reverse, so you need two different cars. `[0,1]` is the simplest: two cars, with the two simplest numbers you can tell apart.

2. It passes all hundred:

   ```text
   prop_length :: [Int] -> [Int] -> Bool
   prop_length xs ys = length (xs ++ ys) == length xs + length ys
   ```

3. `prop_sort xs = sorted (sort xs)` passes all hundred. With `\_ -> []` it would pass too: the empty list is sorted. What's missing is saying that `sort` doesn't lose cars or make them up. For example, that the length doesn't change, or that each number appears the same number of times.

4. `["na\239ve","idea"]` and `["na","ve","idea"]` (the `\239` is the ï): `clean2` changes the ï to a space and splits the word in two.

5. It passes all hundred, and it's false: `3037000500 * 3037000500` gives `-9223372036709301616`. With `Int`, the multiplication goes past what fits and wraps around to the negatives. QuickCheck doesn't see it because its `Int`s don't go above 99.

6. It breaks that one too. With `Pair 0 1`, the left side gives `Pair 3 1` and the right side gives `Pair 1 3`: each `fmap` turns it around, and the right side does it twice. It fails with any pair of different numbers.

::::{div}
:class: afondo
7. With the two lists:

   ```text
   shrink (Pair x y) = [Pair a y | a <- shrink x] ++ [Pair x b | b <- shrink y]
   ```

   It shrinks one number at a time, and with fifty seeds it still always ends up at `Pair 0 1` or `Pair 1 0`.

8. `*** Gave up! Passed only 1 test; 1000 discarded tests.` With random numbers you almost never get three equal fractions, so `==>` discards almost every case. When it gets to a thousand discarded, QuickCheck gives up. It isn't an `OK`: with just one real case, it hasn't tested anything. For this law you'd need a generator that makes equal fractions on purpose.
::::
