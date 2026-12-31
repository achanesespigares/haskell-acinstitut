---
title: "Maybe and Either"
subtitle: The pharmacy counter
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You ask for a syrup at a pharmacy counter. The pharmacist goes into the back room and comes back. Two things can happen: the pharmacist brings the box, or comes back empty-handed and says “we're out”.

What they never do is give you an empty box as if it were the syrup. And they don't close the pharmacy just because they've run out.

Sometimes they also tell you **why** you're not getting it: “it's coming tomorrow” or “not without a prescription”. And the two aren't the same. With the first answer, you come back tomorrow; with the second, you go to the doctor.

## The question

At the end of the previous chapter there was a half-finished function. `phone` looks for a name in your contacts, and when it doesn't find it, it has nothing to return:

```text
phone _ [] = ???
```

`""` looks like just another phone number. `error` stops the program. How does a function say “there's no answer”, without lying and without stopping? And how does it say why?

## The idea

With a type that has the pharmacist's two answers: **either** there's nothing, **or** there's something, and here it is.

```text
data Maybe a = Nothing | Just a
```

:::{important} An answer that may not be there
A `Maybe String` is **either** `Nothing` **or** `Just` with a string inside. The `a` is a **blank**: the type of whatever it carries goes in its place. `Maybe String`, `Maybe Int`, `Maybe Shape`.
:::

You don't have to write it: it's already in the library, just like `Bool`.

## Building it

### 1 · A type with a blank

Until now, a `data` said exactly what it had inside: `Circle` had a `Double`. `Maybe` leaves a blank, and the blank gets filled in when you use it.

:::{tip} Predict
What type is `Just` without its data? What about `Just "600 111 222"`?
:::

```haskell
found :: Maybe String
found = Just "600 111 222"

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-1.json","evaluador":{"tipos":"found"},"config":{"etiqueta":"types","idea":"Just is a constructor, like Rectangle: a function. With a string inside, the blank is filled in with String.","titulo":"The types in an answer"}}
```

Ask GHCi and you'll see the blank before it's filled in:

```text
ghci> :type Just
Just :: a -> Maybe a
ghci> :type Nothing
Nothing :: Maybe a
```

`Just` receives **anything**, `a`, and wraps it. `Nothing` works for a `Maybe` of whatever you like: it doesn't bring anything, so it makes no difference what it isn't bringing.

And here a promise from the previous chapter is kept. The `List` we wrote by hand only worked for integers. Haskell's lists, `[a]`, have a blank, like `Maybe a`. With a blank, our list would work for everything:

```text
data List a = Empty | Car a (List a)
```

### 2 · Looking through your contacts

Now `phone` can be finished. If it finds the name, it brings back the phone number in a `Just`. If it runs out of contacts, it answers `Nothing`.

:::{tip} Predict
Look for Eva, who isn't there. How many times is a name compared?
:::

```haskell
contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

phone :: String -> [(String, String)] -> Maybe String
phone _ [] = Nothing
phone n ((name, tel) : rest)
  | n == name = Just tel
  | otherwise = phone n rest

main :: IO ()
main = print (phone "Eva" contacts)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-2.json","evaluador":{"decide":true},"config":{"etiqueta":"searching","idea":"Two names, two comparisons. When the contacts run out, the first equation answers: there's nothing.","titulo":"Looking for Eva"}}
```

It prints `Nothing`. With `"Luis"`, it would print `Just "600 333 444"`. Both answers are of the same type, `Maybe String`, and both are honest: neither a fake phone number nor a stopped program.

Look at the pattern `((name, tel) : rest)`: it opens the first car and, at the same time, the tuple it has inside.

### 3 · Opening the answer

A `Maybe String` **is not** a `String`. If you try to use it as a string, GHC won't let you:

```text
main = putStrLn (lookup "Ana" contacts ++ "!")
```

```text
error: [GHC-83865]
    • Couldn't match expected type: [Char]
                  with actual type: Maybe String
```

That's the whole point. Before using the phone number, you have to open the answer and decide what to do if there's nothing. You open it with patterns, like a shape:

```haskell
import Data.Maybe (fromMaybe)

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

message :: Maybe String -> String
message Nothing  = "not in the contacts"
message (Just t) = t

main :: IO ()
main = do
  putStrLn (message (lookup "Luis" contacts))
  putStrLn (fromMaybe "not found" (lookup "Eva" contacts))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-3.json","config":{"etiqueta":"opening","idea":"lookup is phone, already made in the library. message opens the answer with patterns; fromMaybe opens it with a value to use if there's nothing.","titulo":"Using the answer"}}
```

Three new things:

- **`lookup`** is our `phone`, in the library and for any type: `lookup :: Eq a => a -> [(a, b)] -> Maybe b`. The `Eq a =>` says that it must be possible to compare the keys; you'll learn to read it properly in chapter 14.
- **`fromMaybe`** (from `Data.Maybe`) opens the answer with a fallback value: `fromMaybe "not found"`.
- **`maybe`** does the same and also transforms what it finds: `maybe "not found" (\t -> "call " ++ t)`.

If you forget the `Nothing` case and compile with `-Wall`, GHC warns you, as in chapter 11:

```text
warning: [GHC-62161] [-Wincomplete-patterns]
    Patterns of type ‘Maybe String’ not matched: Nothing
```

There's an emergency exit, `fromJust`, which opens without looking. With `Nothing` it stops: *Maybe.fromJust: Nothing*. It's a partial function, like `head`: better not to use it.

### 4 · The first one, without stopping

In chapter 6, `first []` stopped the program: an empty train has no first car. There was a promise: giving an answer when there isn't one.

:::{tip} Predict
What does `map first [[3, 1], [], [7]]` print?
:::

```haskell
first :: [Int] -> Maybe Int
first []      = Nothing
first (x : _) = Just x

main :: IO ()
main = print (map first [[3, 1], [], [7]])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-4.json","config":{"etiqueta":"first","idea":"The empty list doesn't stop anything anymore: it answers Nothing, and map moves on to the next one.","titulo":"The first item of each list","entera":true}}
```

`[Just 3,Nothing,Just 7]`. The function is now **total**: it has an answer for every list. What changes is the signature, which no longer promises an `Int`, but maybe an `Int`. Whoever uses it knows that before compiling.

### 5 · Saying why: `Either`

`Nothing` says that there's no answer, but it doesn't say why. It's the pharmacist who comes back empty-handed. When the reason matters, you use `Either`:

```text
data Either a b = Left a | Right b
```

It has **two** blanks. `Right` carries the good answer, and `Left` carries whatever there is to say when there isn't one, almost always a string. It's an easy convention to remember: *right* also means “correct”.

:::{tip} Predict
You map `divide 12` over `[4, 0, 5]`. Does it stop at the 0?
:::

```haskell
divide :: Int -> Int -> Either String Int
divide _ 0 = Left "can't divide by 0"
divide a b = Right (a `div` b)

main :: IO ()
main = print (map (divide 12) [4, 0, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-5.json","config":{"etiqueta":"Either","idea":"The 0 doesn't stop anything: it gives a Left with the reason, and map goes on with the 5.","titulo":"Dividing 12"}}
```

`[Right 3,Left "can't divide by 0",Right 2]`. In chapter 1, ``7 `div` 0`` stopped the program with *divide by zero*. Now the failure is one more value, which travels along the list and can be looked at whenever you like.

To open an `Either` there are patterns (`Left m` and `Right x`) and the function `either`, which asks what to do in each case.

### 6 · Counting again

With what you learned in chapter 11 you can count how many values these types have:

| Type | Values | How many |
|---|---|---|
| `Maybe Bool` | `Nothing`, `Just False`, `Just True` | 1 + 2 = 3 |
| `Either Bool TrafficLight` | `Left False`, `Left True`, `Right Red`… | 2 + 3 = 5 |

`Maybe a` is **a sum**: one more value, `Nothing`, on top of the values of `a`. So is `Either a b`: the values of `a` plus those of `b`. They're the `data` from chapter 11, with blanks.

::::{div}
:class: afondo
### 7 · Chaining searches

Now your contacts hold names, and another list holds nicknames. To call “Lu” you have to search twice: first for the name, and then for the phone number. And either of the two searches can fail.

```haskell
nicknames :: [(String, String)]
nicknames = [("Lu", "Luis"), ("Anita", "Ana")]

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

phoneOf :: String -> Maybe String
phoneOf nickname = case lookup nickname nicknames of
  Nothing   -> Nothing
  Just name -> lookup name contacts

main :: IO ()
main = print (phoneOf "Lu")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-6.json","config":{"etiqueta":"in depth","idea":"If the first search finds something, you search again with it. If not, Nothing goes straight through.","titulo":"Lu's phone number"}}
```

It works, but look at its shape. With a third search (the country code, for example), there would be another `case` inside the `Just`, with another `Nothing -> Nothing`. A staircase that goes down one step with each search, and on each step the same line: if there's nothing, there's nothing.

When a piece is repeated like that, you know what happens in this book: you take it out and give it a name. Exercise 8 starts it. Chapter 21 finishes it, and that name is the most feared word in Haskell: monad.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| There's no answer | `Nothing` | `None` | `none` |
| There is one | `Just "600 333 444"` | `"600 333 444"`, not wrapped | `some "600 333 444"` |
| Looking for Eva | `lookup "Eva" contacts` gives `Nothing` | `contacts.get("Eva")` gives `None`; `contacts["Eva"]` raises `KeyError` | `contacts.lookup "Eva"` gives `none` |
| Using it as a string | It doesn't compile (GHC-83865) | `None + "!"` fails when it runs: *TypeError* | It doesn't compile |
| Forgetting the empty case | A warning with `-Wall` | Nobody warns you | It doesn't compile: *Missing cases* |
| With the reason | `Either String Int` | An exception | `Except String Nat` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, a string and a `None` travel the same road, and you only find out which one you have when it's too late.
:::

## Connections

- **History.** In 1965, when he was designing ALGOL W, Tony Hoare let any reference point to “nothing”, because it was so easy to program. In 2009 he gave a talk to express his regret, [*Null References: The Billion Dollar Mistake*](https://www.infoq.com/presentations/Null-References-The-Billion-Dollar-Mistake-Tony-Hoare/). In Haskell, “nothing” isn't a value that slips into any type: it has a type of its own, and it shows in the signature.
- **Mathematics.** The square root over the reals and 1/x aren't defined everywhere: they're **partial functions**. You can make them total by adding an element “with no value” to the codomain: B ∪ {⊥}, which is `Maybe B`. The cardinality goes up by one, as in section 6.
- **Surveys.** “Don't know / no answer” responses go in a separate box. If they were recorded as a 0, the average would be wrong. A `""` instead of `Nothing` is the same mistake.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/option","texto":"The library's closed package, which sometimes comes with a note giving the reason: there they're called Option and Result."},
{"libro":"sql","ruta":"/chapters/where","texto":"Nora has no grade: there, missing data is NULL, and comparing it with something gives neither true nor false."},
{"libro":"python","ruta":"/chapters/exceptions","texto":"The closed subway station and plan B: there the reason travels in an exception."},
{"libro":"cpp","ruta":"/chapters/optional","texto":"The understudy's empty box on the cast list: there Maybe is called std::optional, and Either is similar to std::expected. Opening an empty one without looking compiles all the same."}
]}
```

## What is still missing

`lookup` goes through your contacts name by name, from the beginning. With two names, it makes no difference. With a thousand, looking for somebody who isn't there costs a thousand questions.

Nobody searches a phone book like that. You open it in the middle, see whether the name comes before or after, and throw away the half you don't need. With a thousand names, about ten questions are enough.

But a list can't be opened in the middle: you can only go through the train from the engine. What shape would the data need to have for you to throw away half of it with each question?

## Exercises

1. **The last one.** Write `lastOne :: [Int] -> Maybe Int`. With `[3, 1, 7]` it has to give `Just 7`, and with `[]`, `Nothing`.

2. **Safe root.** Write `root :: Double -> Maybe Double`, which gives `Nothing` with negative numbers. `sqrt` will come in handy.

3. **Where is it?** Write `position :: Char -> String -> Maybe Int`, which gives the position where a letter first appears, counting from 0. `position 'l' "hello"` gives `Just 2`.

4. **Saying hello.** With `maybe`, write `greeting :: Maybe String -> String`: with `Just "Ana"` it gives `"Hello, Ana"`, and with `Nothing`, `"Hello, stranger"`.

5. **A valid age.** Write `age :: Int -> Either String Int`: with a negative number it gives `Left "negative"`; with more than 130, `Left "too big"`; otherwise, `Right` with the number.

6. **Counting values.** How many values does `Maybe (Maybe Bool)` have? What about `Either Bool Bool`? And `Maybe ()`, if `()` has just one value?

::::{div}
:class: afondo
7. **Only the ones that are there.** Write `onlyJusts :: [Maybe Int] -> [Int]`, which keeps what's inside each `Just`. With `[Just 3, Nothing, Just 7]` it gives `[3,7]`.

8. **The staircase, just once.** Write `chain :: Maybe a -> (a -> Maybe b) -> Maybe b`: if `Nothing` comes in, it gives `Nothing`; if `Just x` comes in, it applies the function to `x`. Rewrite `phoneOf` with it, without `case`.
::::

## Answers

1. You have to get to the last car:

   ```text
   lastOne :: [Int] -> Maybe Int
   lastOne []       = Nothing
   lastOne [x]      = Just x
   lastOne (_ : xs) = lastOne xs
   ```

2. A guard decides:

   ```text
   root :: Double -> Maybe Double
   root x
     | x < 0     = Nothing
     | otherwise = Just (sqrt x)
   ```

3. If you find it in the rest, it's one position further along. That's why you have to open the answer for the rest before adding:

   ```text
   position :: Char -> String -> Maybe Int
   position _ [] = Nothing
   position c (x : xs)
     | c == x    = Just 0
     | otherwise = case position c xs of
         Nothing -> Nothing
         Just p  -> Just (p + 1)
   ```

   The staircase from section 7 again.

4. `maybe` asks for the fallback value and what to do with what it finds:

   ```text
   greeting :: Maybe String -> String
   greeting = maybe "Hello, stranger" (\n -> "Hello, " ++ n)
   ```

5. The guards, in order:

   ```text
   age :: Int -> Either String Int
   age n
     | n < 0     = Left "negative"
     | n > 130   = Left "too big"
     | otherwise = Right n
   ```

6. `Maybe (Maybe Bool)` has 1 + (1 + 2) = 4: `Nothing`, `Just Nothing`, `Just (Just False)` and `Just (Just True)`. `Either Bool Bool` has 2 + 2 = 4. `Maybe ()` has 1 + 1 = 2: it's like a `Bool`.

::::{div}
:class: afondo
7. One pattern for each form:

   ```text
   onlyJusts :: [Maybe Int] -> [Int]
   onlyJusts []             = []
   onlyJusts (Nothing : ms) = onlyJusts ms
   onlyJusts (Just x : ms)  = x : onlyJusts ms
   ```

   In the library it's called `catMaybes`, in `Data.Maybe`.

8. The step of the staircase, written just once:

   ```text
   chain :: Maybe a -> (a -> Maybe b) -> Maybe b
   chain Nothing  _ = Nothing
   chain (Just x) f = f x

   phoneOf :: String -> Maybe String
   phoneOf nickname =
     chain (lookup nickname nicknames) (\name -> lookup name contacts)
   ```

   With a third search you'd only need another `chain`, without going down another step. In the library, this function is an operator, `>>=`. You'll see it in chapter 21.
::::
