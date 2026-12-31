---
title: "Type classes"
subtitle: The universal remote
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

At home there are three TVs of three different brands, and just one universal remote. It has the usual buttons: turn on, volume up, change the channel. Inside, each brand does those things in its own way, with its own signal.

The remote works with all three because somebody wrote down, for each brand, what signal each button sends. And with a brand that isn't on its list, it does nothing.

The interesting part is what you can do **on top of** the buttons. “Volume down, then off” is a trick that works for any TV the remote can handle, without knowing what brand it is.

## The question

The previous chapter ended with a search tree that only worked for `Int`. When we changed `Int` to `a`, GHC complained:

```text
error: [GHC-39999]
    • No instance for ‘Ord a’ arising from a use of ‘<’
```

`insert` compares with `<`, and not every type can be compared. How do you say “it works for any type… that can be compared”? And how do you teach a new type to compare?

## The idea

With a **type class**: a list of functions with names, like the buttons on the remote. Each type that knows how to do them has an **instance**, which says how that type does them.

```text
class Eq a where
  (==) :: a -> a -> Bool
  (/=) :: a -> a -> Bool
```

:::{important} A class, its instances, and a constraint
A **class** says what functions there are (`Eq`: `==` and `/=`). An **instance** says how a specific type does them. And in a signature, `Ord a =>` is a **constraint**: the function works for any `a` that has an instance of `Ord`.
:::

A type class has nothing to do with classes in Python or Java. It doesn't make objects: it's a list of abilities.

## Building it

### 1 · The constraint

All you have to do is write the constraint at the start of the signature, right after the `::`, with a double arrow: `Ord a =>`. Now `insert` works for numbers, for letters, for strings…

:::{tip} Predict
“Eva” goes into a tree that only has “Luis”. Which side does she go to?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

insert :: Ord a => a -> Tree a -> Tree a
insert x Empty = Node Empty x Empty
insert x (Node l y r)
  | x < y     = Node (insert x l) y r
  | x > y     = Node l y (insert x r)
  | otherwise = Node l y r

inOrder :: Tree a -> [a]
inOrder Empty        = []
inOrder (Node l x r) = inOrder l ++ [x] ++ inOrder r

main :: IO ()
main = print (inOrder (insert "Eva" (Node Empty "Luis" Empty)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-1.json","config":{"etiqueta":"the constraint","idea":"The same insert from chapter 13, now with strings: strings can be compared, like words in a dictionary.","titulo":"Putting Eva in"}}
```

`["Eva","Luis"]`. The function is the same as before; the only new thing is the signature. `inOrder` has no constraint: it doesn't compare anything.

Read the signature aloud: “`insert` receives an `a` and a tree of `a`, and gives a tree of `a`, **for any `a` that can be ordered**”. It's the remote: the trick works for any brand that has the buttons.

### 2 · What each class asks for

GHCi shows the list of buttons of each class:

```text
ghci> :info Eq
class Eq a where
  (==) :: a -> a -> Bool
  (/=) :: a -> a -> Bool
  {-# MINIMAL (==) | (/=) #-}
```

The `MINIMAL` line says what you have to write at the very least: `==` **or** `/=`. You get the other one for free, because each is the opposite of the other. `Ord` has seven functions (`compare`, `<`, `<=`, `>`, `>=`, `max`, `min`), and it's enough to write `compare` **or** `<=`. Also, its header is `class Eq a => Ord a`: to be able to order things, first you have to be able to say whether two of them are equal.

And here several promises are kept at the same time. Signatures with `=>` have been showing up in passing throughout the book, and now you can read them:

| Signature | Constraint | What it asks for |
|---|---|---|
| `(+) :: Num a => a -> a -> a` | `Num a` | That `a` be a number: adding, subtracting, multiplying (chapter 3) |
| `div :: Integral a => a -> a -> a` | `Integral a` | That it be an integer, one you can divide with a remainder (chapter 9) |
| `lookup :: Eq a => a -> [(a, b)] -> Maybe b` | `Eq a` | That the keys can be compared with `==` (chapter 12) |
| `sum :: (Foldable t, Num a) => t a -> a` | Two | That the container `t` can be gone through, and that what's inside can be added (chapter 8) |

`Foldable` is different: it isn't about a type, like `Int`, but about a **container** with a blank, like `[]`, `Maybe`, or the `Tree` from chapter 13. You'll see it in section 7.

### 3 · What `deriving` does

A fraction is two integers. With `deriving Eq`, GHC writes the instance by itself: two fractions are equal if they have the same constructor and the same numbers, in order.

:::{tip} Predict
Is 1/2 equal to 2/4?
:::

```haskell
data Fraction = Fraction Int Int
  deriving Eq

main :: IO ()
main = print (Fraction 1 2 == Fraction 2 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-2.json","config":{"etiqueta":"deriving","idea":"The equality that deriving writes compares number by number. It starts with 1 and 2, and that's enough: they aren't equal.","titulo":"1/2 and 2/4, with deriving"}}
```

`False`. For `deriving Eq`, 1/2 and 2/4 are different, because `1` isn't `2`. For a mathematician they're the same number. `deriving` writes equality **of form**, and what's needed here is equality of **value**.

### 4 · An instance by hand

When the instance that `deriving` writes won't do, you write your own. Two fractions are equal if their cross products are: a/b = c/d when a·d = b·c.

```haskell
data Fraction = Fraction Int Int

instance Eq Fraction where
  Fraction a b == Fraction c d = a * d == b * c

main :: IO ()
main = print (Fraction 1 2 == Fraction 2 4, Fraction 1 2 /= Fraction 2 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-3.json","config":{"etiqueta":"instance","idea":"The == of fractions is the one in the instance. We haven't written the /=: it comes from the ==.","titulo":"1/2 and 2/4, with an instance"}}
```

`(True,False)`. Notice two things:

- Inside the instance there are two different `==`s. The one on the left compares two fractions: it's the one being defined. The one on the right compares two `Int`s: it's the one integers already have. Each type has its own button.
- We haven't written `/=`. The `Eq` class provides it **by default**: `x /= y = not (x == y)`. That's why `MINIMAL` asked for only one of the two.

### 5 · Printing your way: `Show`

`deriving Show` prints `Fraction 3 4`. With an instance, the fraction is printed the way you'd write it on paper:

```haskell
data Fraction = Fraction Int Int

instance Show Fraction where
  show (Fraction a b) = show a ++ "/" ++ show b

main :: IO ()
main = print (Fraction 3 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-4.json","config":{"etiqueta":"Show","idea":"print doesn't know how to write fractions: it asks the instance for its show.","titulo":"Printing 3/4"}}
```

`3/4`. What you see in the first step sums it all up: `print x` means `putStrLn (show x)`. `print` knows nothing about fractions; it only knows that the type has the `show` button, and it presses it. That's what it's been doing since chapter 1, but now you're the one who wrote the button.

### 6 · A class of your own

You can also invent classes. This one has a button, `measure`, and a function with a **default definition**, `big`, which uses the button:

:::{tip} Predict
`big` is written just once. Which `measure` does it use with a rectangle? What about a segment?
:::

```haskell
data Shape = Circle Double | Rectangle Double Double

data Segment = Segment Double Double

class Measurable a where
  measure :: a -> Double
  big :: a -> Bool
  big x = measure x > 10

instance Measurable Shape where
  measure (Circle r)      = pi * r * r
  measure (Rectangle b h) = b * h

instance Measurable Segment where
  measure (Segment a b) = abs (b - a)

main :: IO ()
main = print (big (Rectangle 3 4), big (Segment 2 5))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-5.json","config":{"etiqueta":"your own class","idea":"big is the same for both; measure isn't. Each piece of data leads to the instance of its type.","titulo":"Is it big?"}}
```

`(True,False)`. The rectangle measures 12, and the segment measures 3. The two calls use the **same** `big`, the one in the class, and each one presses the `measure` button of its type. It's the remote's trick: “volume down, then off”, written once for all the brands.

Instances don't have to be written next to the type, or even in the same file. You can give a type written by somebody else an instance of `Measurable`.

::::{div}
:class: afondo
### 7 · Containers you can go through: `Foldable`

In chapter 13, the tree had its `size`, and to add it up you'd have needed another function, `sumTree`, with the same shape. With an instance of `Foldable`, it's enough to write **how it's folded**, `foldr`, and you get everything else for free: `sum`, `length`, `elem`, `maximum`…

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

instance Foldable Tree where
  foldr _ z Empty        = z
  foldr f z (Node l x r) = foldr f (f x (foldr f z r)) l

members :: Tree Int
members = Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)

main :: IO ()
main = print (sum members)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-classes-6.json","config":{"etiqueta":"in depth","idea":"sum knows nothing about trees: it asks the tree for its foldr. The result is the same as with the list: 10 + (20 + (30 + 0)).","titulo":"Adding up a tree"}}
```

`60`. The instance is for `Tree`, without the `a`: the class is about the container, not about what it carries. And `foldr` goes through the tree **in order**: what comes from the right branch goes after the data, and the two together go after the left branch. That's why you get the same as with the list `[10, 20, 30]`.

In the real library, `sum` is written in a different way, designed to go faster. What matters doesn't change: it uses your `foldr`, and GHCi's debugger confirms that the equations of your instance are used in the same order as here.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The list of functions | `class Eq a where …` | There isn't one: it's enough for the object to have the method | `class BEq (α : Type u) where …` |
| Teaching it to compare fractions | `instance Eq Fraction where …` | `def __eq__(self, other)` inside the class | `instance : BEq Fraction where …` |
| Without writing it | `deriving Eq`: 1/2 and 2/4 different | `==` checks whether they're **the same object**: `Plain(1, 2) == Plain(1, 2)` gives `False` | `deriving BEq`: `false` |
| Printing | `instance Show` | `def __str__(self)` | `instance : ToString` |
| Sorting without knowing how to compare | It doesn't compile: GHC-39999 | `sorted` fails when it runs: *'<' not supported* | It doesn't compile |
| The constraint | `Ord a =>` | You don't write it | `[Ord α]` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Lean, type classes are almost the same as Haskell's, with different spelling.
:::

## Connections

- **History.** Type classes were born with Haskell. Philip Wadler and Stephen Blott presented them in [*How to make ad-hoc polymorphism less ad hoc*](https://doi.org/10.1145/75277.75283) (POPL, 1989), while the language was being designed. The problem they solved was an old one: how to let `==` or `*` work with different types, doing different things in each, without losing type checking.
- **Mathematics.** A type class is like an algebraic structure. A group is a set with an operation that satisfies some **laws**: associative, with an identity, with inverses. `Eq` has laws too: `==` should be an equivalence relation (reflexive, symmetric, and transitive). But GHC doesn't check them. If your instance doesn't satisfy them, it still compiles. Exercise 6 shows this with an example, and chapter 23 will tackle it with random cases.
- **Certification.** A plug sold in Europe carries a mark saying that it meets certain standards. Whoever buys it doesn't have to open it up to know that it fits the wall socket. An instance is that mark, with one difference: here the manufacturer puts it on, and nobody checks the laws.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/traits","texto":"The ad that asks for a driver's license: there the list of functions is called a trait, and the constraint is written T: PartialOrd."},
{"libro":"python","ruta":"/chapters/classes-in-depth","texto":"There == compares identity until you define __eq__, and __str__ decides how the object is printed."},
{"libro":"c","ruta":"/chapters/qsort","texto":"qsort sorts anything if you pass it the comparator: C's Ord is a function you hand over yourself."},
{"libro":"cpp","ruta":"/chapters/concepts","texto":"The requirements of the casting call: there Ord a => is written template <std::totally_ordered T>, and the compiler checks that the operations are there, not that they satisfy the laws."}
]}
```

## What is still missing

Now there's a search tree for any type that can be ordered. But there are loose ends. The tree gets lopsided if the data arrives in order. It only stores keys, and a contact list needs to store a phone number with each name. And to delete somebody you'd have to write another function, by no means an easy one.

Sorting, searching fast, storing key–value pairs, not getting lopsided: that's what any program needs. Isn't it already done in the library, and done well?

## Exercises

1. **The traffic light in lowercase.** With `data TrafficLight = Red | Yellow | Green`, write an instance of `Show` so that `print Yellow` prints `yellow`.

2. **Angles.** With `data Angle = Degrees Int`, write an instance of `Eq` in which 370 degrees equals 10. `mod` will come in handy.

3. **Reading signatures.** What does `elem :: (Foldable t, Eq a) => a -> t a -> Bool` ask for? Why does it need `Eq`, and not `Ord`?

4. **The largest.** Write `largest :: Ord a => [a] -> Maybe a`. With `[3, 8, 2]` it gives `Just 8`; with `"hello"`, `Just 'o'`; with `[]`, `Nothing`.

5. **A box.** Add `data Box = Box Double Double Double` and its instance of `Measurable`, with the volume. What does `big (Box 1 2 3)` give? Did you have to write `big`?

6. **A broken law.** With the instance from section 4, what do `Fraction 1 2 == Fraction 0 0` and `Fraction 0 0 == Fraction 1 3` give? What about `Fraction 1 2 == Fraction 1 3`? Which law isn't satisfied?

::::{div}
:class: afondo
7. **Ordering fractions.** Write `instance Ord Fraction` with `compare`, assuming that the denominators are positive. What does `maximum [Fraction 1 2, Fraction 2 3, Fraction 3 5]` give?

8. **All for free.** With the instance of `Foldable` from section 7, what do `length members`, `maximum members`, `elem 25 members`, and `foldr (:) [] members` give? Did you write any of those functions?
::::

## Answers

1. One equation per constructor:

   ```text
   instance Show TrafficLight where
     show Red    = "red"
     show Yellow = "yellow"
     show Green  = "green"
   ```

   Careful: `print Yellow` prints `yellow` because `print` uses your `show`. And `print [Yellow]` prints `[yellow]`, without quotation marks: it's your `show`, not the one for strings.

2. You compare the remainders after dividing by 360:

   ```text
   instance Eq Angle where
     Degrees a == Degrees b = a `mod` 360 == b `mod` 360
   ```

   `Degrees 370 == Degrees 10` gives `True`, and so does `Degrees (-90) == Degrees 270`, because `mod` never gives a negative remainder when the divisor is positive.

3. `elem` works for any container that can be gone through (`Foldable t`) and whose contents can be compared with `==` (`Eq a`). To know whether something **is there**, all you have to ask is whether it's equal; you don't need to know which one goes first.

4. Recursion, comparing with the largest of the rest:

   ```text
   largest :: Ord a => [a] -> Maybe a
   largest []       = Nothing
   largest (x : xs) = case largest xs of
     Nothing -> Just x
     Just m  -> Just (max x m)
   ```

5. Only `measure`:

   ```text
   instance Measurable Box where
     measure (Box a b c) = a * b * c
   ```

   `big (Box 1 2 3)` gives `False`: the volume is 6. You don't have to write `big`: the class already has a default definition.

6. The first two give `True` (anything times 0 is 0), and the third gives `False`. If `==` were a true equality, it would follow from the first two that 1/2 = 1/3. The **transitive** law isn't satisfied. The culprit is the denominator 0: a number over 0 isn't a fraction. GHC compiles the instance without complaining: the laws are up to you.

::::{div}
:class: afondo
7. With positive denominators, a/b < c/d when a·d < b·c:

   ```text
   instance Ord Fraction where
     compare (Fraction a b) (Fraction c d) = compare (a * d) (b * c)
   ```

   `maximum [Fraction 1 2, Fraction 2 3, Fraction 3 5]` gives `2/3` (if you have the instance of `Show` from section 5). You also need the one for `Eq`, because `Ord` asks for it.

8. `length members` gives 3, `maximum members` gives 30, `elem 25 members` gives `False`, and `foldr (:) [] members` gives `[10,20,30]`, the same as `inOrder`. You haven't written any of them: they all come from the instance's `foldr`.
::::
