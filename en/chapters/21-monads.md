---
title: "Monads"
subtitle: The scavenger hunt
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In a scavenger hunt, each stop hides the clue to the next one. You solve the riddle at the fountain and it tells you where the bench is; on the bench there's an envelope that sends you to the newsstand. You can't go to the newsstand without having been to the bench: you wouldn't know that you have to go there.

And if you get no clue at one of the stops, the hunt is over for you. Nobody lets you go on “just in case”. You have nothing to go on.

## The question

In chapter 20, `<*>` put two bags together, but each one was prepared on its own. In chapter 12, `phoneOf` looked for a nickname and, **with what it found**, looked for a phone number: the second step needed the result of the first. Doing it with `case` was a staircase that went down one step with each search. And with `fmap` you got a bag inside another, `Maybe (Maybe String)`.

How do you chain steps that can fail, when each one uses what the previous one gave?

## The idea

:::{important} `>>=`: take what you get and go on
`>>=` (read “bind”) receives a container and a function that, with what's inside, makes **another container**:

`(>>=) :: Monad m => m a -> (a -> m b) -> m b`

For `Maybe` it's two equations. If `Nothing` arrives, it's over. If `Just x` arrives, the function receives the `x` and decides the next step.

A **monad** is a container with `>>=` and with `return`, which puts in a value without doing anything else. `Maybe`, `Either e`, lists, and `IO` are monads. And the `do` from chapter 19 is another way of writing `>>=`: it works for all of them.
:::

`>>=` is the `chain` from exercise 8 of chapter 12, under another name. There you wrote it by hand for `Maybe`; here each container comes with its own, just as it came with its `fmap`.

## Building it

### 1 · The staircase, without a staircase

:::{tip} Predict
With `"Lu"`, both searches find something. With `"Pepe"`, the first one fails. Does the program ever look at the contacts?
:::

```haskell
nicknames :: [(String, String)]
nicknames = [("Lu", "Luis"), ("Anita", "Ana")]

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

phoneOf :: String -> Maybe String
phoneOf nickname = lookup nickname nicknames >>= \name -> lookup name contacts

main :: IO ()
main = do
  print (phoneOf "Lu")
  print (phoneOf "Pepe")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monads-1.json","config":{"etiqueta":">>=","idea":"Look at what >>= does with each answer from the first search: with a Just, it passes the name to the lambda; with a Nothing, it ends.","titulo":"Lu's phone number, without a staircase"}}
```

`Just "600 333 444"` and `Nothing`. The narration shows the two equations of the `Monad Maybe` instance:

```text
Nothing >>= _ = Nothing
Just x  >>= f = f x
```

With `"Lu"`, the first search gives `Just "Luis"`, and `>>=` passes `"Luis"` to the lambda, which looks in the contacts. With `"Pepe"`, it gives `Nothing`, and the lambda **never gets used**: nobody even looks at the contacts.

It's the `case` from chapter 12, taken out and given a name. There's no staircase anymore: a third search would be another `>>=` on the right, without going down another step.

### 2 · The third search, with `do`

In chapter 12 we left the third search pending: the country code. Now there are three steps that can fail, and you can write them with the same `do` as in `main`.

:::{tip} Predict
For `"Anita"`, the first two searches find something, but `countries` knows nothing about Ana. What does the second line print?
:::

```haskell
nicknames :: [(String, String)]
nicknames = [("Lu", "Luis"), ("Anita", "Ana")]

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

countries :: [(String, String)]
countries = [("Luis", "+351")]

call :: String -> Maybe (String, String)
call nickname = do
  name   <- lookup nickname nicknames
  phone  <- lookup name contacts
  prefix <- lookup name countries
  return (prefix, phone)

main :: IO ()
main = do
  print (call "Lu")
  print (call "Anita")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monads-2.json","config":{"etiqueta":"do","idea":"Look at the board on the first step: the do is already a chain of >>=. Each <- is a stop on the scavenger hunt.","titulo":"Three stops in a row"}}
```

`Just ("+351","600 333 444")` and `Nothing`. On the first step of each line, the board no longer shows the `do`, but a chain of `>>=`. That's what GHC does: each `x <- e` followed by the rest turns into `e >>= \x -> rest`.

```text
lookup nickname nicknames >>= \name ->
  lookup name contacts >>= \phone ->
    lookup name countries >>= \prefix ->
      return (prefix, phone)
```

With Anita, the first two stops go well and the third doesn't: a single `Nothing` at any step, and the entire result is `Nothing`. And `return`, in `Maybe`, is `Just`: the narration says so when it uses the instance's equation `return x = Just x`.

Notice that `name` is used twice, in the second search and in the third. With `<*>` you couldn't do that: there each bag went its own way, without seeing what was in the others.

### 3 · With the reason: `Either`

With `Either`, the `do` is the same, but a failure carries its reason. This program withdraws money three times in a row, and each withdrawal starts from the balance the previous one left.

:::{tip} Predict
With 120 euros there's enough for all three withdrawals. With 100, which one does it stop at?
:::

```haskell
withdraw :: Int -> Int -> Either String Int
withdraw balance n
  | n > balance = Left "not enough"
  | otherwise   = Right (balance - n)

three :: Int -> Either String Int
three balance = do
  b1 <- withdraw balance 30
  b2 <- withdraw b1 50
  withdraw b2 40

main :: IO ()
main = do
  print (three 120)
  print (three 100)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monads-3.json","config":{"etiqueta":"Either","idea":"Each withdrawal receives the balance the previous one left. With a Left, >>= doesn't go on: the reason goes through to the end.","titulo":"Three withdrawals"}}
```

`Right 0` and `Left "not enough"`. With 100 euros, the first two withdrawals leave 20, and the third asks for 40. The equations of `>>=` for `Either` are the ones for `Maybe` with the reason inside:

```text
Left e  >>= _ = Left e
Right x >>= f = f x
```

Compare it with the form in chapter 20. There the name and the age were checked separately, and `<*>` was enough. Here each step needs the balance from the previous one, and you need `>>=`. That's the difference between `Applicative` and `Monad`: with `>>=`, what comes out of one step decides the next.

### 4 · `IO` was a monad

The `do` in `main` is `>>=` too. Since chapter 19 you've been using a monad without saying so.

:::{tip} Predict
`getLine >>= putStrLn` has no `do` in it. What does it do if somebody types `echo`?
:::

```haskell
main :: IO ()
main = getLine >>= putStrLn
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monads-4.json","entrada":"echo\n","config":{"etiqueta":"IO","idea":">>= carries out the first action and passes whatever it gives to the function, which makes the next action.","titulo":"Reading and repeating"}}
```

It prints `echo`. `>>=` carries out `getLine`, takes the string, and gives it to `putStrLn`, which uses it to make the next action. It's the `x <- getLine` from chapter 19, without writing the `x`.

The scavenger hunt works just as well here: each stop is an action, and the clue is what it gives. In `Maybe` the hunt ends with a `Nothing`; in `IO`, with an error, like the `divide by zero` in chapter 19.

### 5 · The bag inside the bag

This is what was still missing at the end of chapter 20: with `fmap`, a function that returns another `Maybe` leaves a bag inside another.

```text
fmap (\name -> lookup name contacts) (lookup "Lu" nicknames)
```

gives `Just (Just "600 333 444")`. To remove a bag there's `join`, from the module `Control.Monad`: `join (Just (Just 5))` is `Just 5`, and `join (Just Nothing)` is `Nothing`. With that, `>>=` is exactly “`fmap` and then `join`”:

```text
m >>= f  =  join (fmap f m)
```

And the other way around, you can get `fmap` from `>>=` and `return`: `fmap f m = m >>= \x -> return (f x)`. Every monad is a functor, and that's why GHC asks for an instance of `Monad` to have the ones for `Functor` and `Applicative` too.

### 6 · Lists: every combination

In a list, `>>=` applies the function to each item and joins all the lists it gets. So the `do` gives every combination:

```text
do
  n <- [1, 2]
  c <- "ab"
  return (n, c)
```

gives `[(1,'a'),(1,'b'),(2,'a'),(2,'b')]`. It's the same as the comprehension `[(n, c) | n <- [1, 2], c <- "ab"]`. And that's no coincidence: in 1990, Philip Wadler showed that list comprehensions can be generalized to any monad. A list is a scavenger hunt in which each stop gives several clues, and you follow all of them.

::::{div}
:class: afondo
### 7 · The three laws

Like `fmap`, `>>=` and `return` have to satisfy some laws. There are three:

```text
return x >>= f   =  f x
m >>= return     =  m
(m >>= f) >>= g  =  m >>= (\x -> f x >>= g)
```

The first two say that `return` does nothing: neither at the beginning of a chain nor at the end. The third says that it makes no difference how the steps are grouped, as in an addition. That's what lets you write a long `do` without thinking about parentheses.

The first one, for `Maybe`, takes two lines: `return x >>= f` is `Just x >>= f`, by the definition of `return`, and that's `f x`, by the definition of `>>=`. The other two are proved by cases, like the ones in chapter 20:

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/21-monads-1.json","config":{"etiqueta":"second law","idea":"return at the end of the chain changes nothing. One case for Nothing and another for Just x."}}
```

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/21-monads-2.json","config":{"etiqueta":"third law","idea":"In the Just x case, both sides get to f x >>= g. On the right side, a lambda has to be applied backward."}}
```

In mathematics, a monad is a structure from category theory that satisfies these same laws, written in a different way. Saunders Mac Lane summed it up in a sentence that has become famous in Haskell: a monad is a monoid in the category of endofunctors. The monoid is what we just saw with addition: an associative operation with an element that does nothing.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Two searches in a row | `lookup a nicknames >>= \n -> lookup n contacts` | `n = nicknames.get(a)`, and then `if n is None: …` | `nicknames.lookup a >>= fun n => contacts.lookup n` |
| With `do` | `do { n <- lookup a nicknames; lookup n contacts }` | There isn't one | `do let n ← nicknames.lookup a; contacts.lookup n` |
| Failing with a reason | `Either String` with `do` | Exceptions: `raise` and `try` | `Except String` with `do` |
| Every combination | `do` with lists | `[(n, c) for n in [1, 2] for c in "ab"]` | `List` has no `>>=`: *failed to synthesize instance of type class Bind List* |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. Python doesn't chain: you check each `None` by hand, or you let an exception jump out. Lean has `do` for any monad, like Haskell, but it doesn't give lists a `>>=`.
:::

## Connections

- **History.** Monads started out in algebraic topology: Roger Godement used them in 1958 under the name “standard construction”, and later they were called “triples”. The name “monad” was proposed by Jean Bénabou in 1967, after a meeting of category theorists in Oberwolfach. Eugenio Moggi brought them to programming languages in *Computational lambda-calculus and monads* (LICS, 1989), as a way of describing effects: failing, keeping a state, talking to the world. Philip Wadler brought them to functional programming, with *Comprehending monads* (1990) and *The essence of functional programming* (POPL, 1992). Haskell 1.3, in 1996, made monadic input and output and the `do` notation official.
- **Mathematics.** Mac Lane's sentence is in his book *Categories for the Working Mathematician* (1971). The joke “what's the problem?” that usually goes with it isn't his: it's from a humorous history of programming languages. The serious part is the idea: a monoid is an associative operation with an identity, like addition with 0 or joining lists with `[]`, and a monad is the same thing, but with steps of a calculation instead of numbers.
- **Composing steps.** The three laws say that chaining steps with `>>=` behaves like composing functions with the dot from chapter 9: there's a step that does nothing (`return`, like `id`), and how you group them makes no difference. A monad is a way of composing functions that, besides giving a result, can fail, give several results, or touch the world.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/errores","texto":"The order that comes back with the note “no octopus left”: there, each step that can fail is followed by an if err != nil. The staircase from chapter 12, written by hand on each step."},
{"libro":"python","ruta":"/chapters/exceptions","texto":"The closed subway station and plan B: there a failure jumps out with an exception and leaves whatever came after it undone, like a Nothing in a chain of >>=."},
{"libro":"rust","ruta":"/capitulos/option","texto":"Rust's ? does what the <- in a do with Either does: if an Err arrives, the function leaves with it; if an Ok arrives, it goes on with what's inside."}
]}
```

## What is still missing

The programs in this book are small: they fit in one file. A real one, like the word counter in chapter 26, has parts that are best kept separate: reading the text, splitting it into words, counting them, printing the result. And it has parts that somebody else has already written, like `Data.Map`.

How do you split a Haskell program into pieces, each one in its own file, and how do you use the libraries that don't come with GHC?

## Exercises

1. **Predict.** What do `Just 3 >>= \x -> Just (x + 1)` and `Nothing >>= \x -> Just (x + 1)` give? Is the lambda used in the second one?

2. **Halves.** `half n` gives ``Just (n `div` 2)`` if `n` is even and `Nothing` if it's odd. What does `Just 20 >>= half >>= half >>= half` give? At which step does the scavenger hunt end?

3. **Translating a `do`.** Write this expression without `do`, with `>>=`, and say what it gives:

   ```text
   do
     x <- Just 2
     y <- Just 3
     return (x * y)
   ```

4. **They don't mix.** Why doesn't this compile?

   ```text
   main :: IO ()
   main = do
     name <- lookup "Lu" nicknames
     putStrLn name
   ```

5. **Combinations.** What does this `do` give? Write it as a list comprehension too.

   ```text
   do
     x <- [1, 2, 3]
     y <- [x, 10 * x]
     return y
   ```

6. **Removing a bag.** With `join` from `Control.Monad`, fix what was still missing in chapter 20: write `phoneOf` with `fmap` and `join`, without `>>=` or `do`. What do `join (Just Nothing)` and `join [[1, 2], [3]]` give?

::::{div}
:class: afondo
7. **The first law with `Either`.** Prove, with the definition of `>>=` for `Either` and `return x = Right x`, that `return x >>= f = f x`. Do you need cases?

8. **One check per item.** `mapM` is the `map` of monads: it applies a function that returns a monadic value to each item and puts the results together. What do `mapM positive [3, 1, 2]` and `mapM positive [3, -1, 2]` give, with `positive x = if x > 0 then Just x else Nothing`? What does it have to do with the `mapM_` from chapter 19?
::::

## Answers

1. `Just 4` and `Nothing`. In the second one, `Nothing >>= _ = Nothing` doesn't look at the function: the lambda isn't used.

2. `Nothing`. 20 gives `Just 10`, 10 gives `Just 5`, and 5 is odd: the third stop fails. With `half`:

   ```text
   half :: Int -> Maybe Int
   half n
     | even n    = Just (n `div` 2)
     | otherwise = Nothing
   ```

3. `Just 2 >>= \x -> Just 3 >>= \y -> return (x * y)`, which gives `Just 6`. Each `<-` turns into a `>>=` with a lambda, and the last line stays as it is.

4. All the lines of a `do` have to belong to the same monad. `main` is an `IO` action, and `lookup "Lu" nicknames` is a `Maybe String`. GHC says so: *Couldn't match type ‘Maybe’ with ‘IO’* (error GHC-83865). To use the result of the search in `main`, you open it with a `case` or with `maybe`:

   ```text
   main :: IO ()
   main = case lookup "Lu" nicknames of
     Nothing   -> putStrLn "not found"
     Just name -> putStrLn name
   ```

5. `[1,10,2,20,3,30]`. For each `x`, two answers: `x` and `10 * x`. As a comprehension: `[y | x <- [1, 2, 3], y <- [x, 10 * x]]`.

6. With `fmap` you get a bag inside another, and `join` removes one:

   ```text
   import Control.Monad (join)

   phoneOf :: String -> Maybe String
   phoneOf nickname = join (fmap (\name -> lookup name contacts) (lookup nickname nicknames))
   ```

   With `"Lu"` it gives `Just "600 333 444"`. `join (Just Nothing)` is `Nothing`, and `join [[1, 2], [3]]` is `[1,2,3]`: in lists, `join` is the library's `concat`, which joins a list of lists into one.

::::{div}
:class: afondo
7. You don't need cases, because the value on the left is known: it's `Right x`.

   ```text
   return x >>= f
   = Right x >>= f      { definition of return }
   = f x                { definition of >>= }
   ```

8. `Just [3,1,2]` and `Nothing`. `mapM` does one check per item and, if they all go well, puts the results together in a list inside the `Just`; if a single one fails, everything is `Nothing`. `mapM_` is the same, but it doesn't keep the results: that's why, in chapter 19, it was good for carrying out actions when all that mattered was what they did.
::::
