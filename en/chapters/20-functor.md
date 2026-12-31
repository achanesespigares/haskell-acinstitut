---
title: "Functor and Applicative"
subtitle: The dry cleaner's
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You take a bag with a shirt in it to the dry cleaner's. The next day they give you the same bag, with the same tag, and inside it, the shirt, clean. Nobody swaps the bag for another one or puts a pair of pants in it: what changes is what's inside.

If your claim ticket is for a bag that arrived empty, they give it back to you empty. The dry cleaner's doesn't make up a shirt. And if you bring in a rack with five garments, you pick up a rack with five clean garments, hanging in the same order.

The suit is another story. The jacket and the pants come in two bags, and to hand over the suit they need both. If one piece is missing, there's no suit.

## The question

`map` changes what's inside a list and leaves the list as it was: the same number of cars, in the same order. In chapter 13 you wrote the same thing for trees, `mapTree`. And in chapter 12, to double the number in a `Just 3` you had to open it with a `case` and close it again.

Do you have to write a different `map` for each container? And what do you do when you have to put together what **two** containers carry?

## The idea

:::{important} A `map` for any container
`Functor` is the type class (chapter 14) of the containers that have their own `map`. It's called `fmap`:

`fmap :: Functor f => (a -> b) -> f a -> f b`

It receives a function and a container, and applies the function to what's inside. The container doesn't change: a `Just` is still a `Just`, a `Nothing` is still a `Nothing`, and a tree keeps its branches.

`Applicative` adds putting things together. With `<*>`, a function inside one container is applied to a piece of data inside another. If either of the two is missing, there's no result.
:::

As in chapter 14, the class is about the container, not about what it carries: there's `instance Functor Maybe`, not `instance Functor (Maybe Int)`. The `f` in the signature is the container, with a blank: `Maybe`, `[]`, `IO`, or your `Tree`.

## Building it

### 1 · A `Maybe`'s bag

:::{tip} Predict
`fmap (* 2)` doubles what's inside. What does it give with `Nothing`: an error, `Just 0`, or something else?
:::

```haskell
main :: IO ()
main = do
  print (fmap (* 2) (Just 3))
  print (fmap (* 2) Nothing)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-1.json","config":{"etiqueta":"fmap","idea":"fmap looks at the container to know which equation to use. With a Just, it changes what's inside; with a Nothing, there's nothing to change.","titulo":"Doubling what's in the bag"}}
```

`Just 6` and `Nothing`. Look at the narration: both equations are from the `Functor Maybe` instance, which comes with the library. Here they are:

```text
fmap _ Nothing  = Nothing
fmap f (Just x) = Just (f x)
```

It's the `case` from chapter 12, written just once. In the first equation, `(* 2)` isn't even used: with an empty bag there's nothing to clean.

You'd already seen it without its name. In exercise 8 of chapter 15, `fmap fst` took the word out of the pair that came inside a `Just`: `fmap fst (Just ("the", 2))` is `Just "the"`, and `fmap fst Nothing` is `Nothing`.

With an `Either`, `fmap` only touches the `Right`. `fmap (+ 1) (Right 5)` gives `Right 6`, and `fmap (+ 1) (Left "no data")` gives `Left "no data"`: the reason for the failure goes through untouched. With lists, `fmap` is `map`. And it works with the maps from chapter 15 too: `fmap (* 2)` doubles each value and leaves the keys.

### 2 · The rack: the tree from chapter 13

In chapter 13 you wrote `mapTree`. Now you can write it as an instance, and the tree becomes one more container:

:::{tip} Predict
`(> 15)` asks whether a number is greater than 15. What type is `fmap (> 15) members`: `Tree Int`, or another one?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)
  deriving Show

instance Functor Tree where
  fmap _ Empty        = Empty
  fmap f (Node l x r) = Node (fmap f l) (f x) (fmap f r)

members :: Tree Int
members = Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)

main :: IO ()
main = print (fmap (> 15) members)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-2.json","config":{"etiqueta":"instance","idea":"The equations are the ones from mapTree. Look at the shape of the tree on the board: it doesn't change in any step. What changes is what hangs from each node.","titulo":"A rack of numbers"}}
```

`Node (Node Empty False Empty) True (Node Empty True Empty)`. The same branches, in the same place, and at each node the answer to the question. The type has changed: it's a `Tree Bool`. `fmap` can change what's inside into something of another type, and that's why the signature says `f a -> f b`.

The instance is `mapTree` from chapter 13 under another name. That's why `map` and `mapTree` looked so much alike: `map`, `mapTree`, and the `case` on the `Maybe` do the same thing, each with its own container. `Functor` gives all three a single name.

### 3 · The claim ticket: what an action will give

In chapter 19, `length getLine` didn't compile: `getLine` isn't a string, but the instruction to read one. But an action is a container too: inside, it holds what it will give when it's carried out.

:::{tip} Predict
`fmap length getLine` hasn't read anything yet. What is it: a number, or an action?
:::

```haskell
main :: IO ()
main = do
  n <- fmap length getLine
  print n
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-3.json","entrada":"Ana\n","evaluador":{"deUnaVez":true},"config":{"etiqueta":"fmap with IO","idea":"fmap doesn't carry out the action: it makes another one which, when it's carried out, will read the line and give its length.","titulo":"Counting what's typed"}}
```

`3`. `fmap length getLine` is a new action, of type `IO Int`: “read a line and give how many letters it has”. On the board, the `Functor IO` instance is a `do`: it carries out the action, takes whatever it gives, and hands it over with the function applied.

Look at the memory: `n` isn't a `3`, but `length "Ana"`, a closed box. `return` doesn't calculate anything; it just hands it over. The calculation is done when `print` needs it. It's like the ticket for a garment that hasn't arrived yet: the order to clean it has already been given, and it will be carried out when the garment arrives.

The same goes for any transformation: `fmap (map toUpper) getLine` reads a line and gives it in capital letters.

### 4 · The suit: putting two bags together

To add what's in two `Maybe`s, `fmap` isn't enough: it only knows about one container. You need `<*>`, from the `Applicative` class. And to make it easier to write, there's `<$>`, which is `fmap` placed in the middle, like `div` between slanted quotes.

:::{tip} Predict
`(+) <$> Just 3` is a bag with something inside. What is it? And what do you get on the second line?
:::

```haskell
main :: IO ()
main = do
  print ((+) <$> Just 3 <*> Just 4)
  print ((+) <$> Just 3 <*> Nothing)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-4.json","config":{"etiqueta":"<*>","idea":"First, fmap puts the 3 into the addition: what's left is a function inside a bag. Then, <*> applies it to what's in the other bag.","titulo":"Adding two bags"}}
```

`Just 7` and `Nothing`. The first line works in two stages:

1. `(+) <$> Just 3` is `fmap (+) (Just 3)`, and it gives `Just (3 +)`: a bag with a **function** inside, the one that adds 3. It's the partial application from chapter 9, done inside the bag.
2. `<*>` takes the function out of the first bag and applies it to what's in the second: `Just (3 + 4)`.

These are the equations of `<*>` for `Maybe`:

```text
Just f  <*> m = fmap f m
Nothing <*> _ = Nothing
```

On the second line of the program, the function is there, but the other bag arrives empty: `fmap (3 +) Nothing` is `Nothing`. A piece is missing, and there's no suit.

The form `f <$> a <*> b` works for functions of any number of arguments: with three, `f <$> a <*> b <*> c`. And `pure` is what puts a value into the simplest container, without doing anything else: `Just 5` in a `Maybe`, `[5]` in a list, `Right 5` in an `Either`, and `return 5` in `IO`. The type that's expected in that place decides which container it is.

### 5 · A form

`Applicative` shines when it comes to checking data. A form has a name and an age, and each field is checked on its own. If everything is right, the program makes the person's record; if not, it says what's wrong.

:::{tip} Predict
On the second line, both fields are wrong. Which error do you get: the one for the name, the one for the age, or both?
:::

```haskell
data Person = Person String Int
  deriving Show

name :: String -> Either String String
name s
  | null s    = Left "name missing"
  | otherwise = Right s

age :: Int -> Either String Int
age n
  | n < 0     = Left "negative age"
  | otherwise = Right n

main :: IO ()
main = do
  print (Person <$> name "Ana" <*> age 30)
  print (Person <$> name "" <*> age (-1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-5.json","config":{"etiqueta":"form","idea":"Person is a function of two arguments, and it's applied inside the Either. On the second line, look at when age (-1) is calculated.","titulo":"Checking a record"}}
```

`Right (Person "Ana" 30)`, and then `Left "name missing"`. The constructor `Person` is used as a function of two arguments: `Person <$> name "Ana"` gives `Right (Person "Ana")`, a half-filled record, and `<*>` puts in the age.

On the second line, `name ""` gives a `Left`, and the equation `Left e <*> _ = Left e` doesn't look at what's on the right. `age (-1)` **never gets calculated**: it's the laziness from chapter 16 again. That's why you only get the first error.

`Person <$> name … <*> age …` reads almost like `Person name age`, the line you'd write if nothing could fail. The only new things are the two operators, which take care of the failures.

### 6 · Every combination

In lists, `<*>` doesn't pair things up: it combines each function with each piece of data.

```text
[(+ 1), (* 2)] <*> [10, 20]
```

gives `[11,21,20,40]`: first `(+ 1)` with both numbers, then `(* 2)` with both. A list can be seen as several possible answers at the same time, and `<*>` calculates every combination.

::::{div}
:class: afondo
### 7 · The two laws

`fmap` can't do whatever it likes. Every instance of `Functor` has to satisfy two **laws**:

```text
fmap id      = id
fmap (f . g) = fmap f . fmap g
```

The first says that, if the function doesn't change anything, neither does `fmap`: the bag comes back just as it was. The second says that cleaning and then ironing in two trips is the same as doing both things in one. Together, they say that `fmap` changes **only** what's inside: it doesn't reorder, doesn't repeat, and doesn't leave anything out.

With what you saw in chapter 10, you can prove them. For `Maybe` you don't need induction: a `Maybe` is either `Nothing` or `Just x`, and all you have to do is look at the two cases.

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/20-functor-1.json","config":{"etiqueta":"first law","idea":"One case for Nothing and another for Just x. In both, you get from the left side to m."}}
```

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/20-functor-2.json","config":{"etiqueta":"second law","idea":"In the Just x case, the definition of fmap is also used backward: to put g x back in its bag."}}
```

In the `Just x` case of the second law, the definition of `fmap` is used **backward**: `Just (g x)` is replaced with `fmap g (Just x)`. An equality holds in both directions.

As in chapter 14, GHC doesn't check the laws. An instance that breaks them still compiles (exercise 7). Chapter 23 will put them to the test with random cases.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Doubling what's there | `fmap (* 2) (Just 3)` gives `Just 6` | There's no `fmap`: `x * 2 if x is not None else None` | `(· * 2) <$> some 3` gives `some 6` |
| In a list | `fmap (* 2) [1, 2, 3]` | `list(map(lambda x: x * 2, [1, 2, 3]))` | `(· * 2) <$> [1, 2, 3]` |
| With “nothing” | `fmap (* 2) Nothing` gives `Nothing` | `map(f, None)`: *TypeError* | `(· * 2) <$> none` gives `none` |
| Putting two together | `(+) <$> Just 3 <*> Just 4` gives `Just 7` | An `if` for each piece of data | `(· + ·) <$> some 3 <*> some 4` gives `some 7` |
| The class | `class Functor f` | It doesn't exist | `class Functor (f : Type u → Type v)` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `map` only knows how to go through things, and each container is handled by hand. In Lean, `Functor` and `Applicative` are almost the same as Haskell's, with the same operators.
:::

## Connections

- **History.** The word comes from mathematics. Samuel Eilenberg and Saunders Mac Lane defined categories and **functors** in *General theory of natural equivalences* (1945), the paper that gave rise to category theory. Mac Lane said that they had taken “category” from Aristotle and Kant, and “functor” from the philosopher Rudolf Carnap. It reached programming with Mark P. Jones's constructor classes (1993), which allowed classes of containers, like `Functor`. Haskell 1.3 included them. `Applicative` is much younger: Conor McBride and Ross Paterson presented it in *Applicative programming with effects* (Journal of Functional Programming, 2008), based on a pattern they kept running into. Since GHC 7.10, from 2015, it's been in the `Prelude`, and so has `<$>`.
- **Mathematics.** A functor takes each object in one world to another, and each arrow too, respecting two things: the arrow that does nothing and the composition of arrows. Those are the two laws in section 7. In Haskell, `Maybe` takes each type `a` to `Maybe a`, and `fmap` takes each function `a -> b` to a function `Maybe a -> Maybe b`.
- **Separating the what from the where.** `fmap` lets you write the transformation just once, without knowing which container it's going into: the same `(* 2)` works for a `Maybe`, a list, a tree, or what an action will give. The container decides how to get to what's inside.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/genericos","texto":"There, apply[T any] is the same apply for any type of data, but always over a slice. fmap generalizes the other side: the container."},
{"libro":"rust","ruta":"/capitulos/option","texto":"The closed package and the ?: as soon as a Result is an Err, the ? leaves with it. It's the same cutoff as Either's <*> at the first Left."},
{"libro":"julia","ruta":"/chapters/vectors","texto":"The dot reads “to each item”: sqrt.(grades) applies the function to each box and returns a vector of the same size."}
]}
```

## What is still missing

With `<*>`, each bag is prepared on its own: the age can't depend on the name. But in chapter 12, `phoneOf` looked for a nickname and, **with what it found**, looked for a phone number. The second step needed the result of the first.

With `fmap` you get something odd:

```text
fmap (\name -> lookup name contacts) (lookup nickname nicknames)
```

has type `Maybe (Maybe String)`: a bag inside another bag, which you'd have to open twice. How do you chain steps that can fail, when each one uses what the previous one gave?

## Exercises

1. **The reason goes through untouched.** What do `fmap (+ 1) (Right 5)` and `fmap (+ 1) (Left "no data")` give? Why is nothing added in the second one?

2. **Without `case`.** This function, in the style of chapter 12, doubles whatever there is. Write it in one line, with `fmap`.

   ```text
   doubleIfAny :: Maybe Int -> Maybe Int
   doubleIfAny m = case m of
     Nothing -> Nothing
     Just x  -> Just (x * 2)
   ```

3. **A bag you can't see.** Why doesn't `main = print ((+) <$> Just 3)` compile? Fix it so that it prints `Just 7`.

4. **Shouting what arrives.** Write a program that reads a line and prints it in capital letters, with `fmap` and without giving the original line a name.

5. **All the pairs.** Predict what `(,) <$> "ab" <*> [1, 2]` gives. How many items does it have?

6. **One more field.** Add an email address to the form in section 5, which must have an `@`: `email :: String -> Either String String`. With `Card <$> name "Ana" <*> age 30 <*> email "ana.example.com"`, what do you get?

::::{div}
:class: afondo
7. **A cheating instance.** Does this compile? Which law does it break? Try it with `fmap id (Pair 1 2)`.

   ```text
   data Pair a = Pair a a
     deriving Show

   instance Functor Pair where
     fmap f (Pair x y) = Pair (f y) (f x)
   ```

8. **A function is a container too.** `fmap (+ 1) (* 2)` is a function. What does it give with `5`? Which operation from chapter 9 is `fmap` the same as when the container is a function?
::::

## Answers

1. `Right 6` and `Left "no data"`. For `Either e`, the container is the `Right`: the `Left` carries the reason for a failure, and `fmap f (Left e) = Left e` lets it through without touching it. There's no number to add one to.

2. `doubleIfAny = fmap (* 2)`. You don't even need to name `m`: it's the partial application from chapter 9. With `Just 4` it gives `Just 8`, and with `Nothing`, `Nothing`.

3. `(+) <$> Just 3` is `Just (3 +)`, a bag with a function inside, and functions can't be printed. GHC says so: *No instance for ‘Show (a0 -> a0)’* (error GHC-39999), and adds that maybe an argument is missing. With `print ((+) <$> Just 3 <*> Just 4)`, it prints `Just 7`.

4. With `fmap` over the action:

   ```text
   import Data.Char (toUpper)

   main :: IO ()
   main = do
     line <- fmap (map toUpper) getLine
     putStrLn line
   ```

   With `hello`, it prints `HELLO`. `fmap (map toUpper) getLine >>= putStrLn` works too, but `>>=` belongs to chapter 21.

5. `[('a',1),('a',2),('b',1),('b',2)]`: four pairs, each letter with each number. A string is a list of characters, and `<*>` in lists gives every combination.

6. With a type that has three fields and another check:

   ```text
   data Card = Card String Int String
     deriving Show

   email :: String -> Either String String
   email s
     | '@' `elem` s = Right s
     | otherwise    = Left "email without @"
   ```

   You get `Left "email without @"`: the name and the age pass, and the email address fails. With `"ana@example.com"` it would be `Right (Card "Ana" 30 "ana@example.com")`.

::::{div}
:class: afondo
7. It compiles without any warning, and it breaks the first law: `fmap id (Pair 1 2)` gives `Pair 2 1`, and `id (Pair 1 2)` is `Pair 1 2`. `fmap` has to change only what's inside, and this instance also changes the order. GHC can't know that: the laws are a promise made by whoever writes the instance.

8. `11`: first `(* 2)` gives `10`, and then `(+ 1)` gives `11`. When the container is a function, “what's inside” is what it will give, and `fmap` applies another function to it afterward. It's composition: `fmap (+ 1) (* 2)` is `(+ 1) . (* 2)`.
::::
