---
title: "Project: counting words"
subtitle: Sancho's goats
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

It's night, in chapter XX of the first part of *Don Quixote*. Something is pounding in the dark, nobody knows what, and Sancho, scared to death, tells a story to pass the time. The shepherd Lope Ruiz has to cross the river Guadiana with his flock, and the only boat he finds is *so small that it could only hold one person and one goat*. The fisherman takes one goat across, comes back, takes another…

Sancho warns his master: *let your worship keep count of the goats the fisherman is taking across, for if one escapes the memory there will be an end of the story*. Don Quixote loses patience: *Take it for granted he brought them all across*; one at a time, they won't be done in a year. Sancho asks him how many have gone across so far. Don Quixote doesn't know, and that's where the story ends.

(The words are John Ormsby's, from his translation of 1885.)

That's what counting is: not losing a single goat. And if the boat only takes one at a time, it takes forever.

## The question

The word counter has appeared in chapters 22, 23, and 25, always with toy texts. Now it's time for all of *Don Quixote*, in the original Spanish: more than two million characters.

How many words does it have, how many different ones, and which ones appear the most? And one condition: the answer has to be **the same**, letter for letter, as the answer in the C and Rust books, which count the same text with the same rules.

You don't have to know Spanish to follow the chapter: whenever a word matters, its meaning is next to it.

## The idea

:::{important} The pieces from before, a real book, and the exact count
The program is the pieces from the previous chapters: the pure functions from chapter 22 count, and `IO` only reads the file and prints the result.

To trust the count there are two tests: that we get the same result as in C and in Rust, and that QuickCheck (chapter 23) can't find a text in which a goat gets lost. And so that it doesn't take a year, we measure it (chapter 25) and change what's expensive: **how the text is stored**.
:::

## Building it

### 1 · The text and the rules

The text is `textos/quijote.txt`, the same file in all the books in the collection. It's the [Project Gutenberg](https://www.gutenberg.org/ebooks/2000) edition (eBook no. 2000), in the public domain, without Project Gutenberg's notes at the beginning and the end. It takes up 2,168,288 bytes in UTF-8: 37,671 lines and 2,110,705 characters.

The rules are the same in all the books:

- **Letter**: from `a` to `z`, from `A` to `Z`, and letters with an accent, two dots, or a tilde: `á`, `Ñ`, `ü`…
- **Word**: a run of letters. Anything else ends it: spaces, punctuation, hyphens, dashes, numbers.
- **Lowercase**: `Que` and `que` are the same word. Accents are kept: `está` (“is”) and `esta` (“this”) are two different words.
- **Order**: from most frequent to least frequent; if two tie, in alphabetical order.
- **Output**: `N words, M different` and the first ten, each one with its count in seven columns.

`isAlpha` and `toLower`, from `Data.Char`, know all the letters in Unicode. In this text they give exactly those rules: checked with every one of its 2,110,705 characters. (`isAlpha` is the same as `isLetter`, another function from `Data.Char`.) So `clean` is the one from chapter 22, and the counting is the one from chapter 15:

```haskell
import Data.Char (isAlpha, toLower)
import qualified Data.Map as Map

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

count :: [String] -> Map.Map String Int
count []       = Map.empty
count (w : ws) = Map.insertWith (+) w 1 (count ws)

main :: IO ()
main = print (Map.toList (count (words (map clean "¡Ya, ya!"))))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/26-words-1.json","config":{"etiqueta":"a phrase","idea":"The punctuation turns into spaces, and the Y turns into a y. Then words splits the text, and count writes down each word in the Map. (“¡Ya, ya!” is something like “All right, all right!”)","titulo":"¡Ya, ya!"}}
```

`[("ya",2)]`: two goats, and none lost.

### 2 · The program

`Words.hs` is the one from chapter 22 with one more function, `top`, which sorts:

```text
module Words (wordsIn, frequencies, top) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

-- letters, in lowercase; everything else, a space
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

frequencies :: [String] -> Map.Map String Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]

-- from most to least frequent; if two tie, in alphabetical order
top :: Int -> Map.Map String Int -> [(String, Int)]
top k m = take k (sortOn (\(w, n) -> (Down n, w)) (Map.toList m))
```

- `sortOn f`, from `Data.List`, sorts a list by what `f` gives for each item.
- `Down n`, from `Data.Ord`, reverses the order: the largest number goes first. With the pair `(Down n, w)`, if two words appear the same number of times, the word decides.

`Main.hs` reads the file and prints the result. `printf`, from `Text.Printf`, works like the one in C: `%7d` is a number in seven columns.

```text
module Main (main) where

import qualified Data.Map.Strict as Map
import Text.Printf (printf)
import Words (frequencies, wordsIn, top)

main :: IO ()
main = do
  text <- readFile "quijote.txt"
  let ws = wordsIn text
      m  = frequencies ws
  printf "%d words, %d different\n" (length ws) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n w) (top 10 m)
```

The card `count.cabal` is the one from chapter 22, with `quijote.txt` in the project's folder.

:::{tip} Predict
How many words do you think *Don Quixote* has? And which one appears the most?
:::

```text
$ cabal run -v0 count
383633 words, 22943 different
  20769 que
  18410 de
  18272 y
  10492 la
   9876 a
   8285 en
   8265 el
   6346 no
   4769 los
   4752 se
```

383,633 words, and `que` (“that”) appears 20,769 times: more than one in every twenty. After it come `de` (“of”), `y` (“and”), `la` (“the”), `a` (“to”), `en` (“in”), `el` (“the”), `no` (“not”), `los` (“the”), and `se` (“himself”, “herself”). `diff` compares the ten words and their counts with those of the programs in C and Rust, and doesn't find a single difference.

### 3 · Reading in UTF-8

`readFile` turns the file's bytes into characters according to the terminal's settings. The encoding is almost always UTF-8, but not always. With `LC_ALL=C`, the most basic setting in Unix, `readFile` only understands ASCII:

```text
$ LC_ALL=C cabal run -v0 count
count: Uncaught exception ghc-internal:GHC.Internal.IO.Exception.IOException:

quijote.txt: hGetContents: invalid argument (cannot decode byte sequence starting from 195)
```

Byte 195 (`0xC3`) is the first one of `á`, `é`, `ñ`, and the other letters with accents in UTF-8. Without UTF-8, `readFile` doesn't know what to do with it, and it stops.

The fix is to say in the program how the file is written, instead of trusting the terminal. `openFile` opens the file, `hSetEncoding` sets its encoding, and `hGetContents` reads it, all from `System.IO`:

```text
  h <- openFile "quijote.txt" ReadMode
  hSetEncoding h utf8
  text <- hGetContents h
```

With this change, the program gives the same output with `LC_ALL=C` too.

### 4 · Is the count right?

Getting the same result as in C and in Rust is a strong test, but it's only one text. QuickCheck (chapter 23) tries many. The texts are made with letters and punctuation marks from Spanish:

```text
text :: Gen String
text = listOf (elements "aAáÁñÑ ,.¡!-\n")
```

The first property compares the `Map` count with the slow count from chapter 25, the one that goes through the words once for each different word. There's no simpler way of counting, and that's why it works as a reference:

```text
slowCount :: [String] -> Map.Map String Int
slowCount ws = Map.fromList [ (w, length (filter (== w) ws)) | w <- nub ws ]

prop_exact :: Property
prop_exact = forAll text (\t -> frequencies (wordsIn t) == slowCount (wordsIn t))
```

The second says that no goat gets lost: the sum of the counts is the number of words.

```text
prop_total :: Property
prop_total = forAll text (\t -> sum (Map.elems (frequencies (wordsIn t))) == length (wordsIn t))
```

```text
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
```

And the same with 50 different seeds: both always pass.

`prop_total` is good for something else. `Main.hs` uses `ws` twice, for `length` and for `frequencies`. Until one of the two has finished, the entire list of 383,633 words stays in memory: it's the expensive laziness of chapter 18. If the sum of the counts is the number of words, the program can use the sum:

```text
  let m = frequencies (wordsIn text)
  printf "%d words, %d different\n" (sum (Map.elems m)) (Map.size m)
```

The output is the same, and `+RTS -s` (chapter 18) says how much it takes up at any one moment: 35 MB before, 5 MB now. The property lets us make the change without fear.

### 5 · How long does it take?

Compiled with Cabal, which optimizes with `-O1` (chapter 25), the program takes 0.48 seconds. On the same type of machine, the C program takes 29 thousandths of a second and the Rust one takes 27, not counting the time to read the text.

Where's the difference? A `String` is a list of characters (chapter 6): each letter goes in a car of its own, with its hook to the next one. It's the fisherman's boat, one goat at a time. The package `text`, which comes with GHC, has the type **`Text`**: the entire text in a single block of memory, as in C and in Rust.

The change is small, because `Data.Text` has its own `words`, `map`, and `readFile`:

```text
import qualified Data.Text as T

wordsIn :: T.Text -> [T.Text]
wordsIn text = T.words (T.map clean text)
```

`frequencies` and `top` only change `String` to `T.Text` in their types. In `Main.hs`, the text is read with `Data.Text.IO.Utf8`, which always reads in UTF-8, without asking the terminal, and `T.unpack` turns each word into a `String` for `printf`. In `count.cabal`, `text ^>=2.1` is added to the `build-depends`.

The output is the same, with `LC_ALL=C` too. Medians of seven runs on the test machine, with `+RTS -s`:

| version | time | memory allocated in total | memory in use at any one moment |
|---|---|---|---|
| `String`, with `length ws` | 0.61 s | 769 MB | 35.0 MB |
| `String`, with the sum of the counts | 0.48 s | 771 MB | 5.1 MB |
| `Text` | 0.19 s | 251 MB | 3.6 MB |

With `Text`, it's two and a half times faster. Reading the file hardly counts: one thousandth of a second. But the program still takes six or seven times as long as the ones in C and Rust. The `String` wasn't the only small boat: C and Rust store the words in hash tables, and `Map` is a tree (chapter 15), which compares each new word with several of the ones it already has. The profiler (chapter 25) shows where the time goes in the version with `Text`: about two thirds of it is spent putting the words into the `Map`, and one third splitting the text.

::::{div}
:class: afondo
### 6 · Two boats

With two processors, you can take the goats across in two boats: each thread (chapter 24) counts one half of the text, and at the end the two counts are put together.

Cutting exactly in the middle can split a word in two. That's why `halves` cuts in the middle and moves the letters right after the cut over to the first half (`T.span isAlpha` separates them):

```text
halves :: T.Text -> (T.Text, T.Text)
halves text = (T.append a rest, b')
  where
    (a, b) = T.splitAt (T.length text `div` 2) text
    (rest, b') = T.span isAlpha b
```

QuickCheck tests it: with any text and any cutting point, counting the two parts and putting them together gives the same as counting it all. With this cut, the property passes with all 50 seeds. With the exact cut, without moving the letters, it fails with all 50. One counterexample:

```text
*** Failed! Falsified (after 5 tests):
"\n\193\241"
2
```

The text is `"\nÁñ"` (`print` writes the `Á` and the `ñ` with their numbers, as in chapter 23), and the cut is after the second character: `Áñ` is counted as two words, `á` and `ñ`.

The program with two threads:

```text
main :: IO ()
main = do
  text <- T.readFile "quijote.txt"
  let (a, b) = halves text
  box <- newEmptyMVar
  _ <- forkIO (evaluate (force (count a)) >>= putMVar box)
  mb <- evaluate (force (count b))
  ma <- takeMVar box
  let m = Map.unionWith (+) ma mb
  printf "%d words, %d different\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n (T.unpack w)) (top 10 m)
```

- `count t` is `frequencies (wordsIn t)`.
- The new thread counts the first half and leaves the `Map` in the `MVar`; `main` counts the second in the meantime.
- `evaluate (force …)` is the lesson from chapter 25. Without it, the thread would leave the order in the box, not yet done, and `main` would do the counting when printing: just one boat.
- `Map.unionWith (+)` puts the two `Map`s together and adds the counts of the words that are in both.

In `count.cabal`, the program has `ghc-options: -threaded -with-rtsopts=-N2`: real threads, on two processors. The output is the same, and it takes 0.125 seconds instead of 0.19: one and a half times faster, not twice. The Rust program, with two threads, doesn't get down to half the time either: it goes from 26 to 16 thousandths. Reading the file, putting the counts together, and sorting them are done by a single thread.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Reading the file in UTF-8 | `Data.Text.IO.Utf8.readFile`, or `hSetEncoding h utf8` | `open("quijote.txt", encoding="utf-8")` | `IO.FS.readFile` |
| Is it a letter? | `isAlpha`: all the ones in Unicode | `str.isalpha`: all the ones in Unicode | `Char.isAlpha`: only the ASCII ones |
| Counting | `Map.fromListWith (+)` | `collections.Counter` | `Std.HashMap` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. Python gives the same output, in 0.28 seconds. In Lean, `'á'.isAlpha` is `false`: `está` is cut down to `est`, and with its `isAlpha` and its `toLower` you get 410,289 words and 20,208 different ones. If you write the rules for letters and for lowercase by hand, you get the same as in the others. With `lean --run`, which interprets the program, it takes about 30 seconds.
:::

## Connections

- **Zipf's law.** George Kingsley Zipf, a philologist at Harvard, described it in *The Psycho-Biology of Language* (1935) and came back to it in *Human Behavior and the Principle of Least Effort* (1949): in a text, the second most frequent word appears more or less half as many times as the first, the third a third as many, and so on. A few words appear an enormous number of times, and most hardly ever appear. Exercise 8 checks it with *Don Quixote*.
- **Project Gutenberg.** It's a library of books in the public domain, free and made by volunteers. The *Don Quixote* in this chapter is its transcription by Joaquín Cuenca Abela and an anonymous volunteer.
- **Cervantes, 1605 and 1615.** The two parts of *Don Quixote* came out ten years apart, and the file has both. The story of the goats is in the first.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"c","ruta":"/chapters/words","texto":"The same Don Quixote and the same output, with a handmade hash table that doubles in size when it fills up, and Valgrind to check that every allocation is freed."},
{"libro":"rust","ruta":"/capitulos/palabras","texto":"The C program translated into Rust in eighteen lines, with the same output. It also counts with two threads, cutting without splitting a word, as in section 6."},
{"libro":"cpp","ruta":"/chapters/words","texto":"Master Pedro's puppet show: the same Don Quixote and the same output, with string_view to count without copying the words."}
]}
```

## What is still missing

The counter now reads an entire book, gives the same counts as C and Rust, and QuickCheck hasn't found a text in which it loses a goat. But all it does is count: the text goes in as data and comes out as numbers.

The math on the board is something else: expressions that are transformed into other expressions. The `data` from chapter 11 and the trees from chapter 13 let you write `x² · sin x` as a piece of data. Can a program differentiate it, as on the board, and simplify the result?

## Exercises

1. **Predict.** Which appears more times in the text: `quijote` or `sancho`? Write the line that checks it with the `Map` from section 2.

2. **No lowercase.** If `clean` doesn't turn the letters into lowercase, are there more different words or fewer? How many times do `que` and `Que` appear then?

3. **The other way around.** If `top` sorts with `sortOn snd`, which word comes first? Why that one, if there are thousands that appear just once?

4. **Just once.** How many words appear just once in all of *Don Quixote*? Write it with `Map.filter`.

5. **The longest one.** What's the longest word in the text, and how many letters does it have?

6. **Plain `Data.Text.IO`.** If the version with `Text` reads with `Data.Text.IO.readFile` instead of `Data.Text.IO.Utf8.readFile`, what happens with `LC_ALL=C`?

::::{div}
:class: afondo
7. **The exact cut.** If *Don Quixote* is cut exactly in the middle, without moving letters, what counts do you get? Which word is split?

8. **Zipf.** If Zipf's law held to the letter, a word's rank times its count would always give the same number. Calculate that product from rank 2 to rank 1000. Between which values does it stay? What about rank 1?
::::

## Answers

1. `quijote`, by a little: 2241 times, compared with 2174 for `sancho`.

   ```text
   print (Map.lookup "quijote" m, Map.lookup "sancho" m)
   ```

2. More: 24,484 different ones instead of 22,943, because `Que` and `que`, or `Sancho` and `SANCHO`, count separately. `que` appears 20,668 times and `Que` appears 101: between the two, the 20,769 from before.

3. `abades` (“abbots”). `sortOn snd` puts first the ones that appear the fewest times, and among the ones that appear just once, it leaves the order they came in. `Map.toList` gives them in alphabetical order, and the first one that appears once is `abades`. `sortOn` keeps ties in their original order.

4. 11,151, almost half of the different words:

   ```text
   print (Map.size (Map.filter (== 1) m))
   ```

5. `bienintencionadamente` (“with good intentions”), with 21 letters. There's no other one that long.

6. It fails just like `readFile`: *cannot decode byte sequence starting from 195*. `Data.Text.IO.readFile` also asks the terminal how the file is written; only `Data.Text.IO.Utf8` always reads in UTF-8.

::::{div}
:class: afondo
7. 383,634 words and 22,944 different ones: one more of each. The middle falls at character 1,055,352, inside `desapercebido` (“unprepared”), which is counted as `desa` and `percebido`. `desa` was already in the text (it's an old way of writing “of that”), so it gains one; `percebido` is a new different word.

8. From rank 2 to rank 1000, the product stays between 35,640 and 57,855: it isn't constant, but it doesn't stray very far either. Rank 1, `que`, gives 20,769, far below. Zipf's is an approximate law, and it holds less well for the first words of a text.
::::
