---
title: Mirar y ver · Haskell
subtitle: how your code thinks
---

A book for learning Haskell by watching how each program thinks: the expression changes before your eyes, equality by equality, as if on a blackboard, and at every moment you can see **what has been calculated and what is still to be calculated**. *Mirar y ver* is Spanish for “to look and to see”. It's part of a collection, with the books on Python, R, Julia, SageMath, Lean 4, MATLAB, SQL, C and Rust, and it follows the same method. Each idea starts from an everyday situation, is built with code and is checked by visualizing how it runs.

In almost every language, a program is a list of orders: do this, then do that, store the result here. In Haskell, a program is a list of **equalities**, like the ones in a math book. You say what each thing is. How and when to calculate it is Haskell's business.

And it decides in a curious way: **it doesn't calculate anything until somebody needs it**. It's a **lazy** language. Thanks to that, you can work with lists that never end, and an impossible calculation is no trouble if nobody asks for it. You can't see laziness: it happens inside the machine. In this book, you can.

The whole book uses **GHC 9.14**, the Haskell compiler. You don't need to have programmed before.

## One book, two routes

Like the IB courses, with their standard level and their higher level, this book has **two routes** that live side by side on the same pages.

- The **core route** is the one everybody follows: the idea with a worked example, the program visualized step by step and the exercises. It works for class and for learning on your own.
- The **In depth** sections have a black label. They explain what GHC does internally and how professionals work with Haskell. You can skip them without losing the thread.

Choose your route here. Your choice is remembered throughout the book, and you can change it whenever you like from any chapter.

```{anywidget} ./widgets/rutas.mjs
{}
```

## What's here

The book is complete. It starts with [How to read this book](chapters/00-how-to-read.md), and then come the chapters: [GHC and GHCi](chapters/01-ghci.md), [Names that don't change](chapters/02-names.md), [Types and numbers](chapters/03-types.md), [Deciding: guards and patterns](chapters/04-deciding.md), [Repeating without loops: recursion](chapters/05-recursion.md), [Lists](chapters/06-lists.md), [Functions that receive functions](chapters/07-map-filter.md), [Folding](chapters/08-folding.md), [Partial application and composition](chapters/09-partial-application.md), [Proving with equalities](chapters/10-proving.md), [`data`: sums and products](chapters/11-data.md), [`Maybe` and `Either`](chapters/12-maybe-either.md), [Trees](chapters/13-trees.md), [Type classes](chapters/14-classes.md), [`Map` and `Set`](chapters/15-map-set.md), [Laziness](chapters/16-laziness.md), [Infinite lists](chapters/17-infinite-lists.md), [When laziness is expensive](chapters/18-space-leaks.md), [Talking to the world: `IO`](chapters/19-io.md), [`Functor` and `Applicative`](chapters/20-functor.md), [Monads](chapters/21-monads.md), [Modules and Cabal](chapters/22-modules.md), [Testing with QuickCheck](chapters/23-quickcheck.md), [Several things at once: STM](chapters/24-stm.md), [Performance: measuring](chapters/25-measuring.md) and the two projects, [Counting words](chapters/26-words.md) and [A differentiation machine](chapters/27-differentiating.md).

To try your own programs and watch them think step by step, there is the [Lab](chapters/lab.md).

The 27 chapters, part by part:

| Part | Chapters |
|---|---|
| I · First steps | **GHC and GHCi** · **Names that don't change** · **Types and numbers** · **Deciding: guards and patterns** · **Repeating without loops: recursion** |
| II · Thinking with functions | **Lists** · **Functions that receive functions: `map` and `filter`** · **Folding: `foldr` and `foldl`** · **Partial application and composition** · **Proving with equalities** |
| III · Giving data a shape | **`data`: sums and products** · **`Maybe` and `Either`** · **Trees** · **Type classes** · **`Map` and `Set`** |
| IV · Laziness and the world | **Laziness** · **Infinite lists** · **When laziness is expensive** · **Talking to the world: `IO`** · **`Functor` and `Applicative`** · **Monads** |
| V · Working like a professional | **Modules and Cabal** · **Testing with QuickCheck** · **Several things at once: STM** · **Performance: measuring** |
| Projects | **Counting words** · **A differentiation machine** |

:::{note} How to cite this book
Chanes Espigares, A. (2026). *Mirar y ver · Haskell · cómo piensa tu código* (version 0.1.0). AC Institut. [https://doi.org/10.5281/zenodo.25641627](https://zenodo.org/records/25641627)

That reference is for the original Spanish edition; you're reading its English translation. The version cited is stored on Zenodo and doesn't change. To recommend the book, use [https://doi.org/10.5281/zenodo.25641626](https://zenodo.org/records/25641626), which always leads to the latest one.
:::

:::{note} License
Text, diagrams and design: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.en) © Antonio Chanes Espigares. In addition, the example programs in the book may be freely copied, changed and shared for learning or teaching.
:::
