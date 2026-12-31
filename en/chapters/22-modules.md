---
title: "Modules and Cabal"
subtitle: The coffee machine
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In the office there's a coffee machine. On the outside it has a panel with four buttons: black, with a splash of milk, latte, and hot water. Inside it has a boiler, a pump, tubes, and a grinder that nobody sees.

Not seeing them is an advantage. The technician can change the pump on a Tuesday, and on Wednesday the latte button still gives you a latte. Nobody has to learn anything new. And the machine doesn't make the coffee beans: they arrive in sacks from a supplier, with a label that says which coffee it is and from which batch.

## The question

The programs in this book fit in one file. A real one, like the word counter in chapter 26, has parts that are best kept separate: cleaning the text, splitting it into words, counting them, printing the result. And it uses pieces that somebody else wrote, like `Data.Map`.

How do you split a Haskell program into files? How do you decide what can be seen from the outside? And how do you use the libraries that don't come with GHC?

## The idea

:::{important} A module is a file with a panel
Each Haskell file is a **module**. It starts by saying what it's called and what it lets others see:

`module Words (wordsIn, frequencies) where`

The list in parentheses is the panel of buttons: what other modules can use. Everything else stays inside. Another module uses it with `import Words`.

A **package** is a set of modules with a card, the `.cabal` file: what it's called, which version it is, and which other packages it depends on. **Cabal** is the tool that reads that card, gets the packages from **Hackage**, Haskell's package store, and compiles everything.
:::

You've been using modules since chapter 1 without writing them. Each program was the module `Main`, and `import qualified Data.Map as Map`, in chapter 15, brought in another. What's new is writing your own.

## Building it

In this chapter the programs have several files, so there's no board: the viewers work with a single file. Instead, each terminal block is what GHC 9.14.2 printed when it really compiled and ran them.

### 1 · Two files

The functions that count words go in a file of their own, `Words.hs`:

```text
module Words (wordsIn, frequencies) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map

-- letters, in lowercase; everything else, a space
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

frequencies :: [String] -> Map.Map String Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]
```

And `Main.hs` only talks to the world, as chapter 19 asked:

```text
module Main (main) where

import qualified Data.Map.Strict as Map
import Words (frequencies, wordsIn)

main :: IO ()
main = do
  text <- getContents
  print (Map.toList (frequencies (wordsIn text)))
```

:::{tip} Predict
You only ask GHC to compile `Main.hs`. Will it find `Words.hs`? How many files does it compile?
:::

```text
$ ghc Main.hs
[1 of 3] Compiling Words            ( Words.hs, Words.o )
[2 of 3] Compiling Main             ( Main.hs, Main.o )
[3 of 3] Linking Main
$ echo "The cat, the tree. THE CAT!" | ./Main
[("cat",2),("the",3),("tree",1)]
```

GHC reads the `import` lines in `Main.hs`, sees that it needs `Words`, and looks for the file `Words.hs` in the same folder. It first compiles the one that doesn't depend on anybody, then `Main`, and at the end it puts everything together into one program (the third step, *Linking*). `getContents` gives all the input as a single text, which is read as it's needed, like the one in `interact` in chapter 19.

### 2 · What isn't on the panel

`clean` isn't on the list in `module Words (…)`. From `Main`, it doesn't exist:

```text
Main.hs:6:22: error: [GHC-88464]
    Variable not in scope: clean :: Char -> Char
```

It isn't an oversight: it's what lets you change the machine's pump. If tomorrow `clean` has to remove accents too, you change it in `Words.hs`, and `Main` doesn't notice. As long as `wordsIn` and `frequencies` keep doing the same thing, no other module has to change.

:::{tip} Predict
Now you change something in `Main.hs` and compile again. Does it compile `Words.hs` again?
:::

```text
$ ghc Main.hs
[2 of 3] Compiling Main             ( Main.hs, Main.o ) [Source file changed]
[3 of 3] Linking Main [Objects changed]
```

No. GHC keeps what it compiled (the `.o` and `.hi` files) and only compiles again what has changed. And it looks at the contents, not at the date: if you save `Main.hs` without changing anything, it doesn't compile anything. In a program with a hundred modules, that's the difference between waiting for a second and waiting for a minute.

### 3 · Importing with care

A plain `import Words` brings in everything on the panel. There are three other ways:

| You write | It brings in | You use it as |
|---|---|---|
| `import Data.Char (isAlpha, toLower)` | Just those two names | `toLower c` |
| `import qualified Data.Map.Strict as Map` | Everything, but with a prefix | `Map.fromListWith` |
| `import Data.List hiding (insert)` | Everything except `insert` | `sort xs` |

Why not always bring in everything? Because the names clash. `Data.Map` has its own `filter`, for maps, and the `Prelude` has the one for lists:

:::{tip} Predict
This program imports `Data.Map` without a prefix and uses `filter` with a list. Which `filter` does GHC choose?
:::

```text
import Data.Map

main :: IO ()
main = print (filter even [1, 2, 3, 4])
```

```text
Main.hs:4:15: error: [GHC-87543]
    Ambiguous occurrence ‘filter’.
    It could refer to
       either ‘Prelude.filter’,
              imported from ‘Prelude’ at Main.hs:1:1
              (and originally defined in ‘GHC.Internal.List’),
           or ‘Data.Map.filter’,
              imported from ‘Data.Map’ at Main.hs:1:1-15
              (and originally defined in ‘Data.Map.Internal’).
```

Neither: GHC doesn't guess, and it says so. That's why `Data.Map` is almost always imported with `qualified`: you can't mix up `Map.filter` and `filter`.

### 4 · The name and the folder

The module's name says where the file is. `Words` goes in `Words.hs`. A name with dots, like `Book.Words`, goes in a folder: `Book/Words.hs`. That's what happens with `Data.Map.Strict`: a module `Strict` inside `Map` inside `Data`.

```text
$ ghc Main.hs
[1 of 3] Compiling Book.Words       ( Book/Words.hs, Book/Words.o )
[2 of 3] Compiling Main             ( Main.hs, Main.o )
[3 of 3] Linking Main
```

If the file and the name don't match, GHC refuses. A file `Book.hs` that starts with `module Words`:

```text
Book.hs:1:8: error: [GHC-28623]
    File name does not match module name:
    Saw     : ‘Words’
    Expected: ‘Book’
```

### 5 · A package with Cabal

`Data.Char` and `Data.Map` come with GHC, in the packages `base` and `containers`. For the rest there's Hackage, and to use it you need Cabal. You create a new project with:

```text
$ cabal init count --non-interactive
```

which creates a folder `count` with `app/Main.hs`, a `CHANGELOG.md`, a `README.md`, and the card `count.cabal`. The card that `cabal init` writes has more than you need here: the license, the author, the compiler warnings. With just what's needed, and with the two modules from section 1 in the `app` folder, it looks like this:

```text
cabal-version:      3.18
name:               count
version:            0.1.0.0

executable count
    main-is:          Main.hs
    other-modules:    Words
    build-depends:    base ^>=4.22, containers ^>=0.8
    hs-source-dirs:   app
    default-language: GHC2021
```

Line by line: the program is called `count`; its `main` is in `Main.hs`; it also uses the module `Words`; the files are in the folder `app`; and it needs two packages. With that, `cabal build` compiles it:

```text
$ cabal build
Resolving dependencies...
Build profile: -w ghc-9.14.2 -O1
In order, the following will be built (use -v for more details):
 - count-0.1.0.0 (exe:count) (first run)
Configuring executable 'count' for count-0.1.0.0...
Preprocessing executable 'count' for count-0.1.0.0...
Building executable 'count' for count-0.1.0.0...
[1 of 2] Compiling Words            ( app/Words.hs, … )
[2 of 2] Compiling Main             ( app/Main.hs, … )
[3 of 3] Linking …
```

First it decides which packages to use (*Resolving dependencies*) and then it compiles the two modules, as `ghc` did in section 1. `cabal run count` runs it, and compiles it again first if anything has changed:

```text
$ echo "The cat, the tree. THE CAT!" | cabal run count
[("cat",2),("the",3),("tree",1)]
```

If `other-modules` is missing from the card, the program still compiles, but GHC warns you that there's a module the card doesn't name:

```text
<no location info>: warning: [GHC-32850] [-Wmissing-home-modules]
    These modules are needed for compilation but not listed in your .cabal file's other-modules for ‘count-0.1.0.0-inplace-count’ :
        Words
```

You read `^>=0.8` as “0.8 or any version that doesn't break it”: from 0.8 up to, but not including, 0.9. It's Haskell's versioning rule: if either of the first two numbers changes, something may have broken; if one of the next ones changes, nothing should break. GHC 9.14.2 comes with `base` 4.22.1.0 and `containers` 0.8.1, which fit those bounds, so Cabal doesn't have to get anything. If the card asked for `containers ^>=0.7`, which isn't the one that comes with GHC, Cabal would download it from Hackage and compile it before the program:

```text
$ cabal build
Resolving dependencies...
Build profile: -w ghc-9.14.2 -O1
In order, the following will be built (use -v for more details):
 - containers-0.7 (lib) (requires download & build)
 - count-0.1.0.0 (exe:count) (configuration changed)
Downloading  containers-0.7
Downloaded   containers-0.7
Starting     containers-0.7 (lib)
Building     containers-0.7 (lib)
Installing   containers-0.7 (lib)
Completed    containers-0.7 (lib)
…
```

:::{note} What has been checked here
The commands in this section were run with Cabal 3.18.2.0 and GHC 9.14.2. In the output of `cabal build`, `…` replaces the long paths of the folder `dist-newstyle`, where Cabal leaves what it compiles.
:::

::::{div}
:class: afondo
### 6 · A border for types

The panel works for types too. This piggy bank holds euros, and it should never have a negative balance:

```text
module PiggyBank (PiggyBank, empty, putIn, takeOut, howMuch) where

newtype PiggyBank = PiggyBank Int

empty :: PiggyBank
empty = PiggyBank 0

putIn :: Int -> PiggyBank -> PiggyBank
putIn n (PiggyBank m) = PiggyBank (m + max 0 n)

takeOut :: Int -> PiggyBank -> Maybe PiggyBank
takeOut n (PiggyBank m)
  | n > m     = Nothing
  | otherwise = Just (PiggyBank (m - n))

howMuch :: PiggyBank -> Int
howMuch (PiggyBank m) = m
```

`newtype` is a `data` with just one constructor and just one piece of data: for GHC, a `PiggyBank` is an `Int` under another name, with no cost at runtime, but you can't mix up the two types. And the panel says `PiggyBank`, the type, but not `PiggyBank(..)`, which would be the type **with** its constructor. From the outside you can have a piggy bank, but you can't make one by hand:

```text
main :: IO ()
main = do
  let b = putIn 20 (putIn 30 empty)
  print (howMuch b)
  print (fmap howMuch (takeOut 40 b))
  print (fmap howMuch (takeOut 60 b))
```

prints `50`, `Just 10`, and `Nothing`. And `howMuch (PiggyBank (-500))` doesn't compile:

```text
Bad.hs:4:24: error: [GHC-01928]
    • Illegal term-level use of the type constructor ‘PiggyBank’
```

The only way to get a piggy bank is with `empty`, `putIn`, and `takeOut`, and none of them leaves the balance below zero, as long as the numbers fit in an `Int`. So **no piggy bank** in any program will ever have a negative balance. The module guarantees it, once and for all, instead of every function that uses it having to check.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| A file is a module | `module Words (wordsIn) where` | `words.py`, without declaring it | `Words.lean`, without declaring it |
| Hiding a function | Not putting it on the list | `_clean`, by convention: `from words import _clean` works | `private def clean`: from another file, *Unknown identifier* |
| Bringing in just one name | `import Words (wordsIn)` | `from words import wordsIn` | `import Words`, and the names with `open` |
| Packages and store | Cabal and Hackage | `pip` and PyPI | Lake |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `__all__` only decides what `from words import *` brings in; whoever asks for `_clean` by name gets it. Haskell and Lean do lock the door.
:::

## Connections

- **History.** The idea that a module should hide its decisions comes from David Parnas, in *On the criteria to be used in decomposing systems into modules* (Communications of the ACM, December 1972). His advice: don't split a program by steps, but by **secrets**. Each module keeps a decision that may change, like `clean` in section 2 or the `Int` in the piggy bank. Cabal grew out of a talk by Isaac Jones in 2003, and its proposal was signed, together with him, by Simon Peyton Jones, Simon Marlow, Malcolm Wallace, and Ross Paterson. The first version came out in 2005.
- **Mathematics.** A theorem is a panel: to use the Pythagorean theorem you don't need to repeat its proof, only to know what it says and when it holds. The proof is what's inside, and it can be improved without changing any of the books that use it. The laws in chapters 20 and 21 are just that: what the panel promises.
- **Versions.** Version numbers are a promise between whoever writes a package and whoever uses it. `^>=0.8` says which promise you accept. If somebody breaks it, the program stops compiling instead of failing silently.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/modulos","texto":"The bakery with its counter and its back room: there everything belongs to the back room until you put pub on it. In Haskell, the list in module plays the part of pub."},
{"libro":"python","ruta":"/chapters/modules","texto":"The toolbox: there import brings in modules, pip brings in packages from outside, and requirements.txt plays the part of the project's card."},
{"libro":"go","ruta":"/capitulos/compilar","texto":"The recipe and the lunch box: there the project's card is called go.mod, and go mod init creates it."},
{"libro":"cpp","ruta":"/chapters/headers","texto":"Each department's script: there #include copies the text of one file into another, and real modules arrived with C++20."}
]}
```

## What is still missing

In section 2, `clean` could be changed without anybody noticing, as long as `wordsIn` kept doing the same thing. But how do you know that it's still doing the same thing? Trying three sentences by hand isn't enough: you saw that with Euler's formula in chapter 10. And proving everything takes a long time.

What if the computer tried a thousand random texts, and told you the first one that fails?

## Exercises

1. **What you didn't ask for.** `Main` says `import Words (wordsIn)` and uses `frequencies`. What does GHC say? Do you have to change `Words.hs`?

2. **No list.** What does `module Words where`, without parentheses, let others see? Why is it a bad idea in this module?

3. **Two `lookup`s.** `Data.Map` also has a `lookup`. This program doesn't compile. Fix it in two different ways.

   ```text
   import Data.Map

   phone :: Maybe String
   phone = lookup "Ana" [("Ana", "600 111 222")]
   ```

4. **Where does it go?** In which folder and with what file name does the module `Book.Cleaning.Accents` go?

5. **Bounds.** With `build-depends: containers ^>=0.8`, does version 0.8.1 fit? What about 0.9? And 0.7.2?

6. **A module of your own.** Write a module `Temperature` that exports `toFahrenheit :: Double -> Double` and hides everything else, and a `Main` that prints `toFahrenheit 100`.

::::{div}
:class: afondo
7. **The open panel.** If the piggy bank's panel said `PiggyBank(..)`, what would `print (howMuch (PiggyBank (-500)))` print? What's lost?

8. **The chicken and the egg.** Module `A` imports `B`, and `B` imports `A`. What does GHC say? How do you fix it?
::::

## Answers

1. *Variable not in scope: frequencies* (GHC-88464). `Words.hs` does export it, but `Main` only asked for `wordsIn`. All you have to do is change the `import` line: `import Words (frequencies, wordsIn)`.

2. It lets others see everything, `clean` too. Then another module could use it, and changing it would no longer be a matter for `Words.hs` alone: you'd have to check everyone who uses it. Without a list, the panel has all the tubes in plain view.

3. There are two `lookup`s in view, the one from the `Prelude` and the one from `Data.Map`. With a prefix:

   ```text
   import qualified Data.Map as Map
   ```

   Or by bringing in only what you need, for example the type: `import Data.Map (Map)`. In both cases, `lookup` is the one for lists again, and `phone` is `Just "600 111 222"`.

4. In `Book/Cleaning/Accents.hs`: each part of the name before a dot is a folder, and the last part is the file.

5. 0.8.1, yes: `^>=0.8` accepts from 0.8 up to, but not including, 0.9. 0.9, no: the second number changes, and that warns you that something may have broken. 0.7.2, no: it's earlier.

6. With two files:

   ```text
   module Temperature (toFahrenheit) where

   toFahrenheit :: Double -> Double
   toFahrenheit c = c * 9 / 5 + 32
   ```

   ```text
   import Temperature (toFahrenheit)

   main :: IO ()
   main = print (toFahrenheit 100)
   ```

   `ghc Main.hs` compiles both, and the program prints `212.0`.

::::{div}
:class: afondo
7. It would print `-500`. With the constructor on the panel, anybody can make a piggy bank with whatever they like, and the promise that the balance is never negative is no longer true. The module no longer guarantees it: every function that receives a piggy bank would have to check.

8. *Module graph contains a cycle* (GHC-92213): GHC doesn't know which one to start with, because each one needs the other to be compiled. You fix it by moving what they share into a third module, `C`, which both of them import and which imports neither.
::::
