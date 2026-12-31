---
title: How to read this book
---

Every chapter follows the same path, which comes from the genetic-constructive method:

1. An everyday **starting point**.
2. The **question** that generalizes it.
3. The smallest **idea** that holds it up.
4. **Building it** with code.
5. The **connections** to other topics.
6. **What is still missing**: something the chapter leaves open, which leads to the next one.

## The two routes

What isn't essential goes in sections marked **In depth**, with their black label and a line down the left side. If you follow the core route, you can hide them with the switch at the start of every chapter. That way, what you read never skips a step.

```{anywidget} ../widgets/rutas.mjs
{}
```

:::{div}
:class: afondo
This is an “In depth” section. If you choose the core route, it disappears from the page.
:::

## The viewers

Below each key program there's a viewer. Here's how to use it:

- **Step ▶** moves forward one step; **◀** goes back; **Play** moves forward on its own.
- In the **program**, the arrow marks the line that has just been used.
- The **board** shows the expression that's being calculated. At each step one piece is replaced by another that is **equal**, and that's why each line starts with an = sign. The shaded piece is the next one that's going to change; the green one is what has just changed.
- The **terminal** shows what you'll see on your computer: the command that compiles the program, what the compiler says and what the program prints.
- A sentence tells you what has happened at each step.

Here it is in action. You don't need to understand the program: it belongs to chapter 1. Watch what happens to `3 + 4`.

```haskell
double :: Int -> Int
double x = x + x

main :: IO ()
main = print (double (3 + 4))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-how-to-read-1.json","config":{"etiqueta":"trial run","idea":"Move forward with the Step button and watch the board.","titulo":"The double of a sum"}}
```

Did you see the dotted underline? It says that those two pieces are actually **the same calculation**. That's why, when one is calculated, both of them change.

### What's calculated and what's pending

When a program gives something a name, another panel appears, the **memory**. It shows what is known about each name. The green boxes are already calculated. The ones with a dashed border are **pending**: Haskell knows how to calculate them, but it hasn't done it yet, because nobody has asked.

The list `[10 ..]` starts at 10, goes on with 11, 12… and never ends. The program asks for the first two numbers. Watch how much of it gets calculated.

```haskell
main :: IO ()
main = do
  let numbers = [10 ..]
  print (take 2 numbers)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-how-to-read-2.json","config":{"etiqueta":"trial run","idea":"There are infinitely many numbers, and only two are needed.","titulo":"A list with no end"}}
```

Two boxes, and not one more. The rest of the list stays pending.

### When the program doesn't compile

The Haskell compiler is demanding and rejects many programs. When that happens, the viewer changes: it shows, on the code itself, where GHC found the error.

```haskell
double :: Int -> Int
double x = x + x

main :: IO ()
main = print (doubel 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-how-to-read-3.json","config":{"etiqueta":"doesn't compile","idea":"Two letters swapped. GHC doesn't run anything, but it spots the mistake and even suggests the fix.","titulo":"A misspelled name"}}
```

## Trying out your own code

That's what the [Lab](lab.md) is for. There you write your program, or start from one in the book, and you see it step by step with the same viewer as in the chapters, checked with real GHC. It also explains how to use the [Haskell Playground](https://play.haskell.org/), the official page for trying Haskell, and how to install Haskell on your computer with [GHCup](https://www.haskell.org/ghcup/).

## Checked with the compiler

All the code in the book has been compiled with **GHC 9.14.2** on Linux and actually run. What appears in the terminals, including the errors, is what GHC said.

The board is different, and you should know where it comes from. GHC calculates very fast and doesn't tell you how, so the steps come from a program made for this book, which follows the same rules as GHC. You shouldn't just trust it. That's why, every time the original Spanish edition changes, each program is checked twice: what the board prints has to be the same as what GHC prints, and the program's equations have to be used in the same order in which GHCi's debugger uses them. If something doesn't match, the program that builds the viewers stops, and there's no viewer. The programs in this English edition are the same ones with their names translated, and they've passed the same two checks.

:::{div}
:class: afondo
A technical detail. Library functions, such as `map` or `head`, appear on the board with the definition in the official Haskell report, which is the easiest one to read. Internally, GHC has faster versions, which give the same result.
:::

## The same idea in three languages

Some chapters have a box with the same problem solved in Haskell, in Python and in Lean 4. Python is the contrast: there, a program is a list of orders. Lean goes in the other direction: it takes Haskell's ideas even further, all the way to proving theorems.

## The same thread in other books

This book is part of a collection, and many ideas pass from one language to another. At the end of each chapter, some cards take you to the same thread in another book. The ones marked “(in Spanish)” haven't been translated yet.
