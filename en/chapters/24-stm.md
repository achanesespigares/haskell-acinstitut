---
title: "Several things at once: STM"
subtitle: The apartment's money jar
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In the apartment there's a jar for shared groceries, and on the fridge, a sticky note with how much is in it. Whoever puts money in reads the note, adds, and writes the new number.

One Saturday, Marta and Joan put in ten euros each, at the same time. Both read “30”, both add ten, and both write “40”. The jar has 50 in it; the note says 40. Nobody got the addition wrong.

The apartment fixes it with a rule. Before you write, check whether the note still says what you read. If somebody has changed it, your calculation is no good anymore: read again and add again. And if you're going to take out 50 and it isn't there, don't stand there staring at the jar: wait until somebody puts money in.

## The question

Everything QuickCheck tested in chapter 23 was pure functions: the same data always gives the same thing. But a large program does several things at once, and sometimes two of them touch the same thing, like two deposits in the piggy bank from chapter 22.

How do you do several things at once without them getting in each other's way?

## The idea

:::{important} Threads and transactions
A **thread** is another to-do list, like the ones in chapter 19, that's carried out at the same time as `main`'s. `forkIO` sets it going.

If two threads read and write the same data, they can overwrite each other's work. A **transaction** groups several reads and writes: with `atomically`, either they're all carried out in a single stroke, as if nobody else existed, or none of them is. If another thread has changed something the transaction read, the transaction is repeated automatically. It's the rule about the note.
:::

Haskell's transactions are called **STM** (*software transactional memory*). They come with GHC, in the package `stm`.

:::{note} To compile the programs in this chapter
The threads in this chapter really run at the same time if the program is compiled with `-threaded` and you tell it how many processors to use:

```text
$ ghc -threaded program.hs
$ ./program +RTS -N2
```

`+RTS -N2` asks GHC for two processors. Without `-threaded`, the threads take turns on a single one. What the programs in this chapter print changes from one run to the next, so they have no viewer. What you can see step by step is a model of the note, in section 2.
:::

## Building it

### 1 · Another to-do list

```text
import Control.Concurrent

main :: IO ()
main = do
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "dinner is ready")
  putStrLn "time to set the table"
```

`forkIO` receives an action and sets it going in a new thread, without waiting for it. `threadDelay 100000` waits for 100,000 microseconds, one tenth of a second.

```text
time to set the table
```

The message about dinner never appears. When `main` finishes, the program finishes, and the other threads are cut off wherever they are. To wait for another thread you need a signal. An **`MVar`** is a box with room for just one thing: `newEmptyMVar` creates it empty, `putMVar` leaves something inside, and `takeMVar` takes it out. If it's empty, `takeMVar` waits.

```text
main :: IO ()
main = do
  done <- newEmptyMVar
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "dinner is ready"
         putMVar done ())
  putStrLn "time to set the table"
  takeMVar done
```

```text
time to set the table
dinner is ready
```

`main` announces that it's time to set the table and stays at `takeMVar done` until the other thread leaves its `()` in the box.

### 2 · The note

:::{tip} Predict
Two threads each deposit one euro a hundred thousand times in the same balance. How much should there be? How much will there be?
:::

An **`IORef`** is a box you can change from `IO`: `newIORef` creates it, `readIORef` reads it, and `writeIORef` writes in it.

```text
import Control.Concurrent
import Control.Monad (replicateM_)
import Data.IORef

main :: IO ()
main = do
  balance <- newIORef (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (do
        b <- readIORef balance
        writeIORef balance (b + 1))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readIORef balance >>= print
```

`replicateM_ 100000` carries out the same action a hundred thousand times, and `main` waits for the two threads with two `takeMVar`s. Five runs in a row:

```text
138732
138732
137528
109934
172253
```

It should give 200,000, and none of the five runs does. And there's no telling what the next one will give. It's the note again: between the moment a thread reads the balance and the moment it writes its own, the other one may have read the same number. Both of them write the same number, and one deposit is lost. This is called a **race**: the result depends on who gets there first.

You can't follow real threads step by step, but you can follow the note. This model is pure: each step belongs to Marta or to Joan, and the state is the note along with what each of them has read.

```haskell
data Step = MartaReads | MartaWrites | JoanReads | JoanWrites

-- the note, what Marta has read and what Joan has read
step :: (Int, Int, Int) -> Step -> (Int, Int, Int)
step (n, m, j) MartaReads  = (n, n, j)
step (n, m, j) JoanReads   = (n, m, n)
step (n, m, j) MartaWrites = (m + 10, m, j)
step (n, m, j) JoanWrites  = (j + 10, m, j)

note :: [Step] -> Int
note steps = first (foldl step (30, 0, 0) steps)

first :: (Int, Int, Int) -> Int
first (n, _, _) = n

main :: IO ()
main = print (note [MartaReads, MartaWrites, JoanReads, JoanWrites], note [MartaReads, JoanReads, MartaWrites, JoanWrites])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/24-stm-1.json","config":{"etiqueta":"the note","idea":"The same four steps in two orders. Notice what Joan has read when it's Joan's turn to write.","titulo":"Marta and Joan put in ten euros","entera":true}}
```

`(50,40)`. With all of Marta's steps and then Joan's, the note ends up at 50. If both read before anybody writes, Joan writes 40 on top of Marta's 40. In the real program the same thing happens, thousands of times, and each time in a different place.

### 3 · A lock

The first way to fix it is to let only one thread at a time touch the balance. A full `MVar` works as a lock: whoever does `takeMVar` takes away what's inside, and the others wait until it's put back. `modifyMVar_` does both things: it takes out the balance, changes it, and puts it back.

```text
main :: IO ()
main = do
  balance <- newMVar (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (modifyMVar_ balance (\b -> return (b + 1)))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readMVar balance >>= print
```

```text
200000
```

Always 200,000. It's the apartment with just one pen: while one person has it, nobody else writes on the note.

### 4 · Transactions

The second way is the rule about the note. A **`TVar`** is a box you can only change inside a transaction, and `atomically` carries out the entire transaction.

```text
import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

main :: IO ()
main = do
  balance <- newTVarIO (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (atomically (modifyTVar' balance (+ 1)))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readTVarIO balance >>= print
```

```text
200000
```

Here nobody takes any lock. Each transaction reads what it needs and writes its changes down separately, on a draft. When it finishes, GHC checks whether any of the `TVar`s it read has changed in the meantime. If not, it copies the draft all at once. If so, it throws away the draft and starts again.

To make that possible, a transaction can only contain things that can be undone. And the type makes sure of it: `atomically` receives an `STM a`, not an `IO a`. A transaction that wants to print something on the screen doesn't compile:

```text
main :: IO ()
main = do
  bank <- newTVarIO (20 :: Int)
  atomically (do
    b <- readTVar bank
    putStrLn "about to take out"
    writeTVar bank (b - 5))
```

```text
ioinstm.hs:8:5: error: [GHC-83865]
    • Couldn't match type ‘IO’ with ‘STM’
      Expected: STM ()
        Actual: IO ()
    • In a stmt of a 'do' block: putStrLn "about to take out"
```

What's been printed on the screen can't be erased if the transaction has to be repeated. It's the border from chapter 19, between what's pure and what touches the world, now with a third side: what can be repeated.

### 5 · Waiting until there's enough

:::{tip} Predict
The piggy bank has 20 euros and a thread wants to take out 50. What does it do while there isn't enough?
:::

```text
import Control.Concurrent
import Control.Concurrent.STM

withdraw :: TVar Int -> Int -> STM ()
withdraw bank n = do
  b <- readTVar bank
  if b < n then retry else writeTVar bank (b - n)

main :: IO ()
main = do
  bank <- newTVarIO 20
  done <- newEmptyMVar
  _ <- forkIO (do
         atomically (withdraw bank 50)
         putStrLn "Took out 50"
         putMVar done ())
  threadDelay 100000
  putStrLn "Putting in 40"
  atomically (modifyTVar' bank (+ 40))
  takeMVar done
  readTVarIO bank >>= print
```

```text
Putting in 40
Took out 50
10
```

**`retry`** abandons the transaction and leaves it waiting. It doesn't try again every so often: it sleeps until any of the `TVar`s it read changes. When `main` puts in 40, the piggy bank changes and the transaction is repeated. Now there are 60, and it takes out 50.

Notice that `withdraw` doesn't say who to wait for or what to keep an eye on. It only says “I can't go on like this”. `atomically` takes care of the rest.

::::{div}
:class: afondo
### 6 · Composing transactions

Transferring money from one piggy bank to another means taking it out of one and putting it into the other, and the two things have to go together: if only the first were done, the money would disappear.

```text
deposit :: TVar Int -> Int -> STM ()
deposit bank n = modifyTVar' bank (+ n)

transfer :: TVar Int -> TVar Int -> Int -> STM ()
transfer from to n = do
  withdraw from n
  deposit to n
```

`transfer` is a transaction made of two, and `atomically (transfer a b 10)` carries out both together. With two threads, one transferring from `a` to `b` ten thousand times and the other from `b` to `a`, and 100 euros in each piggy bank:

```text
(100,100,200)
```

With locks, the same idea gets stuck. If one thread takes `a`'s lock and then `b`'s, and the other takes `b`'s first and then `a`'s, each one is left waiting for the lock the other one has. GHC detects it and stops the program:

```text
deadlock: Uncaught exception ghc-internal:GHC.Internal.IO.Exception.BlockedIndefinitelyOnMVar:

thread blocked indefinitely in an MVar operation
```

It's a **deadlock**. With transactions there are no locks to take in order, so it can't happen.

And you can choose between two transactions. **`orElse`** tries the first one; if that one does a `retry`, it tries the second:

```text
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically (withdraw c 50 `orElse` withdraw d 50)
```

There aren't 50 euros in `c`, so it takes them out of `d`: what's left is `(30,50)`.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Another thread | `forkIO action` | `threading.Thread(target=f).start()` | `IO.asTask action .dedicated` |
| Reading and writing separately, with two threads | Deposits are lost (`IORef`) | None were lost in this loop. With the GIL, only one thread runs at a time, but they can still switch between reading and writing, so it isn't guaranteed | Deposits are lost (`IO.Ref`, with `get` and `set`) |
| A lock | `MVar`, with `modifyMVar_` | `threading.Lock`, with `with` | `Std.Mutex`, with a method called `atomically`, although it's a lock |
| Transactions | STM: `TVar`, `atomically`, `retry`, `orElse` | It doesn't come with them | It doesn't come with them |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36: two threads with a hundred thousand deposits each (in Python, with two million too). In Lean, `IO.Ref.modify` doesn't lose any either.
:::

## Connections

- **History.** Maurice Herlihy and Eliot Moss gave **transactional memory** its name in 1993, at a computer architecture conference (ISCA): it was a proposal to do it in the processor itself. In 2005, Tim Harris, Simon Marlow, Simon Peyton Jones, and Herlihy brought it to Haskell, done in software, in *Composable memory transactions* (PPoPP, Chicago), with two new pieces: `retry` and `orElse`. That same year it reached GHC, in version 6.4. Peyton Jones explained it with the example of transferring money between two accounts in *Beautiful concurrency*, which is chapter 24 of the book *Beautiful Code* (O'Reilly, 2007).
- **Databases.** That's where transactions come from: either everything is done or nothing is, and nobody sees what's half done. STM takes that idea from tables to the program's memory. There's no disk, though: if the power goes out, what's in the `TVar`s is lost.
- **Why in Haskell.** A transaction can only be repeated if it hasn't touched anything that can't be undone. In almost every language, any function can write to a file or change a variable, and nothing stops it. In Haskell the type stops it: inside `STM` there are only `TVar`s and pure calculations. The purity of chapter 2 is what makes chapter 24 possible.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/hilos","texto":"The two cooks who salt the same broth: there the race is fixed with Arc<Mutex<…>>, the ladle only one of them can hold, like the MVar in section 3."},
{"libro":"go","ruta":"/capitulos/goroutines","texto":"The head chef who calls out the order and doesn't wait: go does what forkIO does, and sync.WaitGroup waits for everybody, like main's takeMVars."},
{"libro":"sql","ruta":"/chapters/transactions","texto":"Two secretaries and the last place in class 2C: BEGIN and COMMIT do in the database what atomically does in the program's memory."},
{"libro":"cpp","ruta":"/chapters/threads","texto":"Two ticket sellers at the same box office: there the race is fixed with std::mutex or std::atomic, and the viewer shows each thread with its stack."}
]}
```

## What is still missing

With `-threaded` and `+RTS -N2`, the two threads run at the same time on two processors. But does the program go any faster? Transactions that are repeated, locks that make you wait, and GHC itself dividing up the work cost something too. And chapter 18 already showed that laziness can cost memory without warning you.

How do you really measure how long a program takes, and how much memory it uses, without fooling yourself?

## Exercises

1. **Predict.** In the second program of section 1, what does it print if you remove the `takeMVar done` at the end?

2. **A deposit in a single stroke.** `atomicModifyIORef' balance (\b -> (b + 1, ()))` reads and writes the `IORef` in a single step. Use it in the program from section 2. What do you get?

3. **Waiting forever.** With 30 euros in a piggy bank, `main` does `atomically (withdraw bank 50)`, and no thread ever puts money in. What happens?

4. **Other orders.** With the model in section 2, what do `note [MartaReads, JoanReads, JoanWrites, MartaWrites]` and `note [JoanReads, JoanWrites, MartaReads, MartaWrites]` give?

5. **All the orders.** Marta reads before writing, and so does Joan. In how many ways can the four steps be ordered? In how many are ten euros lost?

6. **The types.** With the `withdraw` from section 5, what's the type of `withdraw bank 50`? What about `atomically (withdraw bank 50)`? Can you write `withdraw bank 50` in `main`'s `do`?

::::{div}
:class: afondo
7. **The same order.** In the program from section 6 that gets stuck, what would you change so that it doesn't, without STM? If `a` and `b` start with 100 euros each, the first thread transfers 10 from `a` to `b`, and the second transfers 5 from `b` to `a`, how much is left in each?

8. **Undoing halfway.** With `c` at 30 and `d` at 100, how much is in each after this transaction?

   ```text
   atomically ((withdraw d 50 >> withdraw c 50) `orElse` withdraw d 60)
   ```
::::

## Answers

1. Only `time to set the table`. `main` finishes without waiting for the other thread, and the message about dinner never gets printed.

2. 200,000, always: there's no longer room for the other thread between reading and writing.

3. The transaction does a `retry` and is left waiting for the piggy bank to change. Since there's no other thread left that could change it, GHC detects it and stops the program: *thread blocked indefinitely in an STM transaction*.

4. 40 and 50. In the first, both read 30 before writing, and Marta writes last. In the second, Joan does everything before Marta.

5. Six: you have to choose which two of the four places Marta's steps go in, and 4 · 3 / 2 = 6. Only in two of them does the note end up at 50: all of Marta's steps and then Joan's, or the other way around. In the other four, both read 30 and the note ends up at 40.

6. `withdraw bank 50 :: STM ()` and `atomically (withdraw bank 50) :: IO ()`. In `main`'s `do` you can't: `main` is `IO`, and an `STM ()` isn't an `IO` action until `atomically` turns it into one.

::::{div}
:class: afondo
7. Make both threads take the locks in the same order: first `a` and then `b`. That way, whoever gets there second waits at the first lock, without having taken anything. What's left is `(95,105)`: `a` loses 10 and gains 5, and `b` the other way around.

8. `(30,40)`. The first branch takes 50 out of `d`, but then it can't take 50 out of `c` and does a `retry`. `orElse` also undoes what it had taken out of `d` and tries the second one, which takes out 60 of the 100.
::::
