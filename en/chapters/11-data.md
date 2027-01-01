---
title: "data: sums and products"
subtitle: The pizza order
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You call a pizzeria. After you order, the person on the phone asks: “Pickup or delivery?”

If you say “pickup”, there's only one thing missing: what time you'll come by. If you say “delivery”, two are missing: the address and a phone number. What they ask next **depends on what you answer**.

Notice the two words that organize the call. **Either** pickup **or** delivery: one of the two. And, for delivery, the address **and** the phone number: both things at once.

## The question

At the end of the previous chapter we were left with a piece of data that didn't fit in any type: a shape can be a circle, with its radius, or a rectangle, with its base and its height. A `Double` isn't enough, and a tuple doesn't say which shape it is.

How do you invent a new type, one that says “either this, or that”, and what data each one carries?

## The idea

With `data`. A `data` declaration lists **all the forms** that a value of the new type can take, separated by a vertical bar, `|`, which is read “or”. And each form has a name, capitalized, followed by **the data it carries**, which goes together: “and”.

```text
data Shape = Circle Double | Rectangle Double Double
```

:::{important} A new type, in one line
A `Shape` is **either** a `Circle` with one `Double`, **or** a `Rectangle` with two. `Circle` and `Rectangle` are called **constructors**: they're the labels that say which form each value has.
:::

## Building it

### 1 · A new type and its constructors

With the `data` declaration, you can already write shapes: `Circle 1`, `Rectangle 10 20`. A constructor is used like a function: it receives the data for its form and returns a `Shape`.

:::{tip} Predict
What type is `Rectangle`, without its two numbers? What about `Rectangle 10`?
:::

```haskell
data Shape = Circle Double | Rectangle Double Double

big :: Shape
big = Rectangle 10 20

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-1.json","evaluador":{"tipos":"big"},"config":{"etiqueta":"types","idea":"A constructor is a function: Rectangle receives two Doubles and returns a Shape. And you can apply it partially.","titulo":"The types in a rectangle"}}
```

`Rectangle :: Double -> Double -> Shape`. It's a function of two arguments, like the ones in chapter 9, and that's why `Rectangle 10` already has a type: `Double -> Shape`. The only special thing about a constructor is that it doesn't calculate anything. It just **wraps** its data with a label.

And here a promise from chapter 1 is kept. There you saw that `True` and `False` are capitalized, and the reason was left for later. They're constructors. Ask GHCi:

```text
ghci> :info Bool
type Bool :: *
data Bool = False | True
```

`Bool` is nothing special in the language: it's a `data` from the library, with two constructors that carry no data. In Haskell, capital letters mark constructors and types. Lowercase letters mark functions and names.

### 2 · Opening a shape with patterns

To calculate the area, you have to know which shape it is. And you ask that with patterns, as with lists: one pattern per constructor.

:::{tip} Predict
`area (Rectangle 3 4)`. Which equation is tried first? What happens with it?
:::

```haskell
data Shape = Circle Double | Rectangle Double Double

area :: Shape -> Double
area (Circle r)      = pi * r * r
area (Rectangle b h) = b * h

main :: IO ()
main = print (area (Rectangle 3 4))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-2.json","evaluador":{"decide":true},"config":{"etiqueta":"patterns","idea":"Look at the questions panel: a rectangle doesn't fit the circle's pattern. When it does fit, b and h receive the two numbers.","titulo":"The area of a rectangle"}}
```

The pattern `(Rectangle b h)` does two things at once. It asks: is it a rectangle? And, if it is, it **takes out** its two pieces of data and gives them names, `b` and `h`. It's the same thing `(x : xs)` did with lists: asking which form it has and opening it.

### 3 · A list of shapes

All shapes are of the same type, `Shape`, even if they have different forms. So they fit in the same list, and you can apply `map` to them.

```haskell
data Shape = Circle Double | Rectangle Double Double

area :: Shape -> Double
area (Circle r)      = pi * r * r
area (Rectangle b h) = b * h

main :: IO ()
main = print (map area [Circle 1, Rectangle 2 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-3.json","config":{"etiqueta":"in a list","idea":"Each car uses the equation for its form: the circle uses the first one, and the rectangle uses the second.","titulo":"The areas of two shapes","entera":true}}
```

A list can't mix numbers and strings, as you saw in chapter 6. But a circle and a rectangle **are of the same type**. That's the advantage of inventing a type: what has to go together gets grouped, and the rest stays out.

`pi` is a name from the library, like any other: its value is 3.141592653589793.

### 4 · Printing and comparing: `deriving`

What happens if you try to print a shape with `print`? GHC doesn't know how:

```text
error: [GHC-39999]
    • No instance for ‘Show Shape’ arising from a use of ‘print’
```

A new type can't do anything you don't tell it how to do. But printing it, or comparing two values, is so common that Haskell can do it by itself, if you ask for it with `deriving`:

```haskell
data Point = Point Double Double
  deriving (Show, Eq)

move :: Double -> Point -> Point
move d (Point x y) = Point (x + d) y

main :: IO ()
main = do
  print (move 1 (Point 2 3))
  print (Point 1 2 == Point 2 1)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-4.json","config":{"etiqueta":"deriving","idea":"move doesn't change the point: it makes a new one. And == compares the data in order.","titulo":"Moving a point"}}
```

`Show` prints the value just as you'd write it in the program: `Point 3.0 3.0`. `Eq` compares two values: they're equal if they have the same constructor and the same data, in the same order. That's why `Point 1 2` and `Point 2 1` are different.

Notice that the type and its constructor have the same name, `Point`. That's allowed, because they live in different places: one is written in signatures and the other in expressions. When a type has just one form, it's the usual thing to do.

And `move` doesn't change the point it receives. Like everything in Haskell, it makes a new one.

### 5 · Just labels, and `case`

Some types have forms that carry no data: they're just labels, like `Bool`. A traffic light, for example:

```text
data TrafficLight = Red | Yellow | Green
```

To ask about the form of a value in the middle of an expression, without writing one equation per pattern, there's `case … of`. It's the same as the patterns of a function, written inside:

```haskell
data TrafficLight = Red | Yellow | Green

next :: TrafficLight -> TrafficLight
next s = case s of
  Red    -> Green
  Green  -> Yellow
  Yellow -> Red

name :: TrafficLight -> String
name Red    = "red"
name Yellow = "yellow"
name Green  = "green"

main :: IO ()
main = putStrLn (name (next Red))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-5.json","config":{"etiqueta":"case","idea":"case tries the forms from top to bottom, like the equations of name.","titulo":"After red"}}
```

It prints `green`. `next` and `name` look at the form in two different ways: `next` uses `case`, inside a single equation, and `name` has one equation per form. Choose whichever reads better.

### 6 · Sums and products

Why does this chapter have that title? Count how many different values there are of each type:

| Type | Values | How many |
|---|---|---|
| `Bool` | `False`, `True` | 2 |
| `TrafficLight` | `Red`, `Yellow`, `Green` | 3 |
| `(Bool, TrafficLight)` | `(False, Red)`, `(False, Yellow)`… | 2 × 3 = 6 |
| `data Lamp = Off \| On TrafficLight` | `Off`, `On Red`… | 1 + 3 = 4 |

A form with several pieces of data **multiplies**: for each value of the first one, all the values of the second. That's why it's called a **product**, like the Cartesian product. And the bar `|` **adds**: the values of one form, plus those of the other. That's why it's called a **sum**. Types made with `data` are called **algebraic data types**: they're built by adding and multiplying.

And here another promise is kept, the one from the Rust book. There an `enum` was a sum and a `struct` was a product, and they were two different things. In Haskell it's just one: `data`, which can be both at once.

Sums have another advantage. If tomorrow you add `Triangle Double Double` to `Shape`, and compile with `-Wall`, GHC warns you about **every** function that's been left without the new case:

```text
warning: [GHC-62161] [-Wincomplete-patterns]
    Pattern match(es) are non-exhaustive
    In an equation for ‘area’:
        Patterns of type ‘Shape’ not matched: Triangle _ _
```

If you ignore it and ask for the area of a triangle, the program stops: *Non-exhaustive patterns in function area*. It's the bucket in the coin machine from chapter 4.

::::{div}
:class: afondo
### 7 · Your own list

A type can use itself. That's how you can write a list of integers from scratch:

```haskell
data List = Empty | Car Int List

len :: List -> Int
len Empty        = 0
len (Car _ rest) = 1 + len rest

main :: IO ()
main = print (len (Car 12 (Car 7 Empty)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-6.json","config":{"etiqueta":"in depth","idea":"The same mountain as in chapter 6, with Empty instead of [] and Car instead of :.","titulo":"A handmade list","entera":true}}
```

A `List` is **either** `Empty`, **or** a `Car` with a number and another `List`. It's the inductive definition from chapter 6, written as a `data`. Haskell's lists are exactly this, with two differences: the empty constructor is written `[]` and the other one is written `:`, between its two pieces of data. And they aren't just for integers: they work for any type of data. For that you need a type with a blank, `[a]`. You'll see it in chapter 12.

And since `List` is defined by cases, one that's empty and another with one more car, its functions are written by recursion and its properties are proved by induction, as in chapter 10.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The type | `data Shape = Circle Double \| Rectangle Double Double` | Two classes with `@dataclass`, and `Shape = Circle \| Rectangle` | `inductive Shape` with `circle` and `rectangle` |
| Opening a shape | Patterns or `case` | `match`, since Python 3.10 | Patterns |
| `area (Rectangle 3 4)` | 12.0 | 12 | 12.000000 |
| If a case is missing | A warning with `-Wall`; it stops when it runs | `area("hello")` returns `None`, without warning | It doesn't compile: *Missing cases* |
| Printing and comparing | `deriving (Show, Eq)` | `@dataclass` includes them | `deriving Repr, BEq` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, `Shape = Circle | Rectangle` is just a note for whoever reads it: nobody checks that a shape is one of the two.
:::

## Connections

- **History.** Algebraic data types and functions defined by patterns come from Hope, a language that Rod Burstall, David MacQueen and Don Sannella created at the University of Edinburgh and presented in 1980, in the paper [*HOPE: an experimental applicative language*](https://doi.org/10.1145/800087.802799). There they argued that people should be able to invent their own types instead of dressing data up as numbers. From Hope they made their way into ML, Miranda and Haskell.
- **Mathematics.** A product of types is the Cartesian product of sets, and a sum is the disjoint union: |A × B| = |A| · |B| and |A ⊔ B| = |A| + |B|. In chapter 9 you saw that functions are powers, so now you have all three operations of the “algebra of types”.
- **Forms.** “Check only one box”, and under some of the boxes, “if you've checked this one, fill in these fields”. A form like that is a `data`: the boxes that exclude each other are the sum, and the fields for each option are the product. Forms that don't get this right end up with fields that nobody knows whether to fill in.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/chapters/enums","texto":"The Post Office machine that reads the label on each package: there the sum is called an enum, and a forgotten case doesn't compile. Even the traffic light that's off appears there."},
{"libro":"c","ruta":"/chapters/struct","texto":"Each student's index card: there the product is called a struct, and the sum has to be made by hand."},
{"libro":"python","ruta":"/chapters/classes","texto":"The cookie cutter: there a new type is a class, with data and with functions inside."}
]}
```

## What is still missing

In chapter 6, `first []` stopped: there's no first car in an empty train. And look at this search, which goes through a list of contacts made of name and phone number pairs:

```text
phone :: String -> [(String, String)] -> String
phone _ [] = ???
phone n ((name, tel) : rest)
  | n == name = tel
  | otherwise = phone n rest
```

What do you put in `???` when the name isn't there? An empty string, `""`, looks like just another phone number. An `error` stops the program. What you need is a type that says: **either there's a phone number, or there's nothing**. You can write it with `data`. But how do you do it so that it works with phone numbers, with numbers and with anything else?

## Exercises

1. **Counting values.** How many values does `(Bool, Bool)` have? What about `(TrafficLight, TrafficLight)`? And `data Coin = Heads | Tails | Edge`? Write them all down in the first case.

2. **The perimeter.** Write `perimeter :: Shape -> Double`. With `Rectangle 2 3` it has to give 10.

3. **Is it a circle?** Write `isCircle :: Shape -> Bool` with two equations. The second one can use `_` instead of a constructor: why?

4. **The order.** Write a `data Order` for the pizzeria at the beginning: for pickup, with the time (an `Int`), or for delivery, with the address and the phone number (two `String`s). Write `fee :: Order -> Double`: 0 for pickup and 2.5 for delivery.

5. **The traffic light, backward.** Write `previous :: TrafficLight -> TrafficLight` with `case`. What does `previous (next s)` give with each `s`?

6. **Two points.** With the `Point` from section 4, write `distance :: Point -> Point -> Double`. With `Point 0 0` and `Point 3 4` it has to give 5. `sqrt` will come in handy.

::::{div}
:class: afondo
7. **Adding up your list.** With the `List` from section 7, write `sumList :: List -> Int` and `asList :: List -> [Int]`, which turns it into a Haskell list. What does `asList (Car 12 (Car 7 Empty))` give?

8. **Expressions.** Write a `data Expr` that is **either** a number (`Num Int`), **or** the sum of two expressions (`Add Expr Expr`), **or** their product (`Mul Expr Expr`). Write `value :: Expr -> Int`. What is the value of `Add (Num 2) (Mul (Num 3) (Num 4))`? This is how the differentiation machine in chapter 27 begins.
::::

## Answers

1. `(Bool, Bool)` has 2 × 2 = 4: `(False, False)`, `(False, True)`, `(True, False)` and `(True, True)`. `(TrafficLight, TrafficLight)` has 3 × 3 = 9. `Coin` has 1 + 1 + 1 = 3.

2. One equation per form:

   ```text
   perimeter :: Shape -> Double
   perimeter (Circle r)      = 2 * pi * r
   perimeter (Rectangle b h) = 2 * (b + h)
   ```

3. If it isn't a circle, it's something else, and it doesn't matter what it carries inside:

   ```text
   isCircle :: Shape -> Bool
   isCircle (Circle _) = True
   isCircle _          = False
   ```

   Careful: if tomorrow you add `Triangle`, this function won't complain. With `_`, GHC can no longer warn you that a case is missing.

4. Two forms, each with its data:

   ```text
   data Order = Pickup Int | Delivery String String

   fee :: Order -> Double
   fee (Pickup _)     = 0
   fee (Delivery _ _) = 2.5
   ```

5. The opposite of `next`:

   ```text
   previous :: TrafficLight -> TrafficLight
   previous s = case s of
     Red    -> Yellow
     Yellow -> Green
     Green  -> Red
   ```

   `previous (next s)` always gives `s`: one undoes what the other does.

6. The Pythagorean theorem:

   ```text
   distance :: Point -> Point -> Double
   distance (Point x1 y1) (Point x2 y2) = sqrt ((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
   ```

   With the two points, `sqrt (9 + 16)`, which is 5.0.

::::{div}
:class: afondo
7. Both of them, with the same shape as `len`:

   ```text
   sumList :: List -> Int
   sumList Empty        = 0
   sumList (Car x rest) = x + sumList rest

   asList :: List -> [Int]
   asList Empty        = []
   asList (Car x rest) = x : asList rest
   ```

   `asList (Car 12 (Car 7 Empty))` gives `[12,7]`: each `Car` is replaced with `:`, and `Empty` with `[]`. It's a fold, like the ones in chapter 8.

8. An expression is defined with smaller expressions:

   ```text
   data Expr = Num Int | Add Expr Expr | Mul Expr Expr

   value :: Expr -> Int
   value (Num n)   = n
   value (Add a b) = value a + value b
   value (Mul a b) = value a * value b
   ```

   `Add (Num 2) (Mul (Num 3) (Num 4))` is 2 + 3 · 4 = 14. Notice that you don't need parentheses or precedence rules: the shape of the data already says what goes inside what.
::::
