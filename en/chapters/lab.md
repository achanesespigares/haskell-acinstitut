---
title: Lab
subtitle: Your own Haskell, step by step
---

Here you write your own programs and watch them think, with the same viewer as in the chapters. There are three places to run them, from the handiest to the most complete. Start with the first one.

## 1 · Here, step by step

Choose an example from the book or write your program, and press **Run and see it step by step**. There's nothing to install.

```{anywidget} ../widgets/laboratorio.mjs
{}
```

When you press the button, two things happen at the same time:

- Your program travels to the [Haskell Playground](https://play.haskell.org), at play.haskell.org, where it's compiled and run by GHC 9.14.2, the same GHC as in this book. The errors and what the program prints come back from there.
- Here, in your browser, the book's evaluator rewrites it step by step, as in the chapters, and the viewer draws it with the board and the memory.

You'll only see it step by step if the evaluator prints **the same as GHC**. If the program doesn't compile, you go through GHC's errors one by one, as in the chapters. And if the evaluator can't follow your program, you'll see what GHC says and a notice: the evaluator knows the Haskell in the chapters, not all of Haskell.

If your program uses `getLine`, a second box appears for what gets typed, one line for each `getLine`. The Playground has no keyboard: before the program is sent, each `getLine` is replaced by another action that gives those lines one by one.

:::{note} How do I know that the evaluator isn't wrong?
An evaluator made by hand could be wrong without anybody noticing. In the chapters, each trace is checked twice: that it prints the same as GHC, and that it uses the equations in the same order as GHCi's debugger. GHCi also tells the evaluator the type of each number.

There's no GHCi in the lab, so only the first check is left, and it's done on every run. The evaluator reads the types from the program itself: from the signatures, such as `area :: Shape -> Double`, and from the fields of each `data`. With that, it knows whether a number is an `Int`, an `Integer`, or a `Double`, which type `maxBound` has, and which monad a `do` belongs to: `IO`, `Maybe`, or `Either`.

It has been tested with the programs in the chapters: the 118 that compile print the same as GHC, and their steps match the ones in their chapter, one by one. If your program has no signatures, the evaluator may be missing some type. Write them, as in chapter 3: they help GHC, whoever reads the program, and the evaluator too.

It's also checked that the errors that come back from the Playground are drawn the same as in the chapters, and that replacing `getLine` doesn't change what the program prints. All of this is repeated every time the book changes.
:::

Your program travels to play.haskell.org to be compiled. Don't write anything in it that you don't want to send.

## 2 · All of GHC, in the Playground

The book's evaluator knows what's in the chapters. For everything else there's the Playground, with the complete GHC and some libraries: QuickCheck (chapter 23) and `Data.Text` (chapter 26) work there just as they are.

The **Copy and open the Playground** button copies your program and opens the Playground in another tab: paste it in place of the program that's there. At the top you choose the version of GHC: the one in this book is 9.14.2.

The Playground has no keyboard. A program with `getLine` stops with *hGetLine: end of file*.

## 3 · On your computer

To work for real, with your own files and with Cabal (chapter 22), install GHC with [GHCup](https://www.haskell.org/ghcup/). On Linux, macOS, FreeBSD, and WSL2, type this in a terminal (you don't need to be an administrator):

```text
curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org | sh
```

On Windows, the command for PowerShell is on the [GHCup installation page](https://www.haskell.org/ghcup/install/).

GHCup installs the version of GHC it recommends, which may not be the one in this book. To get the same one:

```text
ghcup install ghc 9.14.2
ghcup set ghc 9.14.2
```

`ghcup tui` shows the versions you have installed and the ones available, and lets you switch from one to another. After that, everything is as in chapter 1: `ghci` for trying things out, and `ghc program.hs` to create the program.
