---
title: Lists
subtitle: A train of cars
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

A freight train is a row of cars. Each car carries its load and is hooked to **the one behind it**. Nothing else.

Three things follow from that, and you'll see that the whole chapter grows out of them:

- To get to the fifth car, you have to go past the first four. There are no shortcuts.
- Hooking a car on **at the front** is very easy: you bring it up and hook it on. The rest of the train doesn't even notice.
- Hooking one on **at the end** is another story, if you can't touch the last one.

## The question

The shopping receipt says 12, 7, 30 and 5 euros. They're numbers in no particular order, so they have to be stored. How do you open a list, as if it were a nesting doll, to go through it with recursion?

## The idea

A list is **a first item and the rest of the list**. The rest, in turn, is an item and another rest. And so on until you get to the empty list, which is written `[]`.

It's a nesting doll: inside each list there's a smaller list. And the solid one is `[]`.

:::{important} Two ways of writing the same thing
`[12, 7, 30, 5]` is just a convenient way of writing `12 : 7 : 30 : 5 : []`. The colon, `:`, hooks an item onto the front of a list.
:::

## Building it

### 1 · Cars and hooks

Ask GHCi:

```text
ghci> 12 : 7 : 30 : 5 : []
[12,7,30,5]
ghci> :type [12, 7, 30, 5]
[12, 7, 30, 5] :: Num a => [a]
ghci> :type "hello"
"hello" :: String
```

The type of a list goes in square brackets: `[Int]` is a list of integers, and `[Bool]` is a list of trues and falses. All the cars carry **the same kind of load**. That's why this doesn't compile:

```text
ghci> [1, "two"]
error: [GHC-39999]
    • No instance for ‘Num String’ arising from the literal ‘1’
```

What about `String`? It's time to let you in on the secret: a string is **a list of characters**. `"hello"` is the same as `['h', 'e', 'l', 'l', 'o']`, which is the same as `'h' : 'e' : 'l' : 'l' : 'o' : []`. Everything you learn here works for strings too.

### 2 · Opening the list with a pattern

To add up the receipt, you do the same as with the dolls: the small case is the empty list, which adds up to 0. And if the list isn't empty, it opens into two pieces: the first item, `x`, and the rest, `xs`. You read them “ex” and “exes”, as if the second one were a plural: many x's.

:::{tip} Predict
What shape will the board take? Does it remind you of anything?
:::

```haskell
total :: [Int] -> Int
total []       = 0
total (x : xs) = x + total xs

main :: IO ()
main = print (total [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-1.json","evaluador":{"decide":true},"config":{"etiqueta":"opening","idea":"At each step a doll opens: the first car on one side, the rest of the train on the other.","titulo":"The total of the receipt","entera":true}}
```

It's the mountain from the previous chapter. The recursion is the same, but now the small doll isn't `n - 1`: it's **the rest of the list**.

The pattern `(x : xs)` is the exact shape of a list that isn't empty: something hooked onto the front of something. And `[]` is the shape of the empty one. There are no other shapes, so these two equations cover all the cases.

### 3 · Making another list

Now we want the price of two units of each thing. The original receipt must not be touched: you make **another one**. An empty list gives an empty list. If the list isn't empty, you double the first item and hook it onto the front of the rest, which is doubled too.

```haskell
doubleAll :: [Int] -> [Int]
doubleAll []       = []
doubleAll (x : xs) = 2 * x : doubleAll xs

receipt :: [Int]
receipt = [12, 7, 30]

doubled :: [Int]
doubled = doubleAll receipt

main :: IO ()
main = do
  print doubled
  print receipt
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-2.json","evaluador":{"comparte":true},"config":{"etiqueta":"making","idea":"Watch the memory: the cars of doubled come out one by one, and receipt doesn't change.","titulo":"Everything times two"}}
```

`receipt` is still `[12, 7, 30]` at the end. As in chapter 2, nothing is changed: something new is made.

Look at the order on the board too. The 24 is calculated before anybody has looked at the 7. The new list is built **car by car, from front to back**.

### 4 · Hooking on at the front, without copying

:::{tip} Predict
`new` is the receipt with one more car at the front. How many new cars will have to be made? What about `long`, which has one more at the back?
:::

```haskell
receipt :: [Int]
receipt = [7, 30]

new :: [Int]
new = 12 : receipt

long :: [Int]
long = receipt ++ [5]

main :: IO ()
main = do
  print new
  print long
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-3.json","evaluador":{"comparte":true},"config":{"etiqueta":"sharing","idea":"Watch the memory: new doesn't have its own cars for the 7 and the 30.","titulo":"At the front and at the back","notas":{"3":"Only <b>one car</b> has been made, the one for the 12. Look at the memory: the rest of <code>new</code> is the cars of <code>receipt</code>.","9":"Look at the memory: <code>long</code> has its own cars for the 7 and the 30. They're <b>copies</b>."}}}
```

For `new`, **just one car** is made, the 12, and it's hooked onto the front of `receipt`'s train. The cars with the 7 and the 30 are the same ones for both names: they're **shared**.

In other languages, this would be dangerous. If somebody changed the 7 in `receipt`, the one in `new` would change too, without warning. That's why in Rust each piece of data has an owner, and in Python you have to be careful. In Haskell nothing ever changes, so sharing is completely safe. Nobody has to own anything.

With `long` it's the other way around. `++` joins two lists, and to hook something on **at the end** of `receipt` you'd have to change its last car, which now ends in `[]`. Since that's impossible, the cars with the 7 and the 30 are **copied**, and the copy is hooked to the 5. That's why `++` takes as many steps as there are cars in the list on its left.

### 5 · What it costs to get there

You ask for the third car of a train with `!!`, and you count from zero:

```haskell
main :: IO ()
main = print ([12, 7, 30, 5] !! 2)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-4.json","config":{"etiqueta":"going through","idea":"To get to the third car you have to go past the first two.","titulo":"The third car"}}
```

In short, with a list of a thousand items:

| What | How much it costs |
|---|---|
| Looking at the first one, or hooking one on at the front | One step, the same as with a list of two |
| Going to the last one, or counting with `length` | A thousand steps: you have to go through all of it |
| Joining another list at the back, with `++` | A thousand steps: the one on the left is copied |

That's why, in Haskell, **you go through lists from beginning to end**, with recursion, and almost never ask for an item by its position. If you find yourself writing a lot of `!!`s, you probably need a different tool. There are some, and they come in chapter 15.

### 6 · Strings, letter by letter

Since a string is a list of characters, it opens with the same pattern. How many a's does a word have? Take *saga*, for example.

```haskell
countA :: String -> Int
countA [] = 0
countA (letter : rest)
  | letter == 'a' = 1 + countA rest
  | otherwise     = countA rest

main :: IO ()
main = print (countA "saga")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-5.json","config":{"etiqueta":"strings","idea":"The string gets shorter from the front, one letter at each step.","titulo":"The a's in “saga”","entera":true}}
```

The names in the pattern don't have to be `x` and `xs`. `(letter : rest)` is just as easy to understand, or easier.

Look at the last guard. When the letter isn't an a, nothing is added: you go on counting in the rest. Not every car has to contribute something.

::::{div}
:class: afondo
### 7 · The train with no cars

What is the first item of an empty list? There isn't one. A function that only knows how to open trains with cars stops when an empty one comes along:

```haskell
first :: [Int] -> Int
first (x : _) = x

main :: IO ()
main = do
  print (first [4, 5])
  print (first [])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-lists-6.json","evaluador":{"decide":true},"config":{"etiqueta":"in depth","idea":"A single equation, for trains with at least one car.","titulo":"The first of nothing"}}
```

This function exists in the Haskell library, and it's called `head`. But GHC 9.14 warns you every time you use it, even if you don't ask for warnings:

```text
warning: [GHC-63394] [-Wx-partial]
    In the use of ‘head’
    "This is a partial function, it throws an error on empty lists."
```

A **partial** function is one that has no answer for some data. It's like the bucketless `weather` in chapter 4. What GHC recommends is using patterns, as in this chapter, so that you never forget the case of the empty train. In chapter 12 you'll learn to give an answer even when there isn't one.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| What a list is | A train: an item and the rest | A row of boxes, one next to another | A train, as in Haskell |
| Hooking on at the front | `12 : receipt` | `[12] + receipt` copies everything | `12 :: receipt` |
| Going to box 1000 | A thousand steps | One step | A thousand steps |
| Adding at the end | `receipt ++ [5]` makes a copy | `receipt.append(5)` changes the list | `receipt ++ [5]` makes a copy |
| Two names, one list | Safe: nothing changes | If you change one, the other changes | Safe: nothing changes |
| Mixed types | It doesn't compile | `[1, "two"]` is fine | It doesn't compile |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python, after `new = receipt` and `new.append(5)`, `receipt` ends up with the 5 too. They're two names for the same row of boxes, which **does** change.
:::

## Connections

- **History.** Lists made of cars date from the 1950s. John McCarthy started developing Lisp in 1958, at MIT, and published it in 1960. The piece for hooking things together was called `cons`, and it's our `:`. He explained [in his recollections](https://www-formal.stanford.edu/jmc/history/lisp/node3.html) that the operations for reading a list didn't copy the cars, so lists ended up sharing pieces. That's what we saw in section 4.
- **Mathematics.** A list is defined **by induction**: the empty one is a list, and if `xs` is a list, so is `x : xs`. And since it's defined by induction, you go through it by recursion. The definition of the natural numbers has the same shape: 0, and the successor of a natural number.
- **Biology.** A gene is read just like a list. Once the cell's machinery starts, it goes through the DNA one base after another, in one direction, without skipping.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/propiedad","texto":"There each piece of data has a single owner, because data can change. Here, since it doesn't, it's shared without fear."},
{"libro":"c","ruta":"/chapters/linked-lists","texto":"The same train, with the hooks in plain sight: pointers, `malloc` and the obligation to unhook everything at the end."},
{"libro":"python","ruta":"/chapters/going-through-lists","texto":"There a list is a row of boxes: you get to any of them in one jump, and it can be changed."}
]}
```

## What is still missing

Look at these three functions:

```text
doubleAll []       = []
doubleAll (x : xs) = 2 * x : doubleAll xs

withVat []       = []
withVat (x : xs) = x * 1.21 : withVat xs

shout []       = []
shout (x : xs) = toUpper x : shout xs
```

They're **the same function**, letter for letter. Only one thing changes: what's done to each car. Writing the same thing three times is boring, and it's the best way to make mistakes. Could you write it just once, and tell it what to do with each car?

## Exercises

1. **Cars.** Write the lists `[5, 10]` and `"hi"` with `:`. What does `'l' : "ove"` give? What about `[] : []`?

2. **The length.** Write your own `len :: [Int] -> Int`, without using `length`. With `[12, 7, 30, 5]` it has to give 4.

3. **Is it in there?** Write `isIn :: Int -> [Int] -> Bool`, which says whether a number appears in the list. With 30 and the receipt, `True`; with 8, `False`.

4. **No zeros.** Write `noZeros :: [Int] -> [Int]`, which removes the zeros from a list. With `[3, 0, 0, 5, 0]` it has to give `[3, 5]`.

5. **The most expensive one.** Write `largest :: [Int] -> Int` for lists that have at least one item. The small case is a list with **just one** item, which is written `[x]`. You'll need `max`, which gives the larger of two numbers.

6. **In reverse.** Write `rev :: [Int] -> [Int]`, which turns a list around: with `[1, 2, 3]`, `[3, 2, 1]`. A hint: the first one has to end up last, behind the rest, which has already been turned around. What do you have to use to put it at the back? How much does it cost?

::::{div}
:class: afondo
7. **In reverse, fast.** The `rev` in exercise 6 takes about 500,000 steps with a list of a thousand items. Write it with an accumulator, as in chapter 5: a second list where you hook each item you take out onto the front. How many steps does it take now?

8. **The last one.** Write `lastOne :: [Int] -> Int` for lists that aren't empty. Why does it have to go through the whole list, while `first` doesn't?
::::

## Answers

1. `5 : 10 : []` and `'h' : 'i' : []`. `'l' : "ove"` is `"love"`: a string is a list of characters, and one is hooked onto the front. `[] : []` is `[[]]`: a list with one car, which has an empty list inside.

2. Each car counts as one, and it doesn't matter what it carries:

   ```text
   len :: [Int] -> Int
   len []       = 0
   len (_ : xs) = 1 + len xs
   ```

3. If it's the first one, that's it. If not, you look in the rest:

   ```text
   isIn :: Int -> [Int] -> Bool
   isIn _ []       = False
   isIn n (x : xs)
     | n == x    = True
     | otherwise = isIn n xs
   ```

   Notice that, if it finds the number early, it doesn't look at the rest.

4. Like `countA`: if it's a zero, it isn't hooked on.

   ```text
   noZeros :: [Int] -> [Int]
   noZeros []       = []
   noZeros (x : xs)
     | x == 0    = noZeros xs
     | otherwise = x : noZeros xs
   ```

5. The pattern `[x]` is a list with just one item: `x : []`.

   ```text
   largest :: [Int] -> Int
   largest [x]      = x
   largest (x : xs) = max x (largest xs)
   ```

   With `-Wall`, GHC warns you that the case `[]` is missing. And it's right: an empty list has no largest item.

6. With `++`, the only way of putting something at the back:

   ```text
   rev :: [Int] -> [Int]
   rev []       = []
   rev (x : xs) = rev xs ++ [x]
   ```

   Each `++` copies everything turned around so far. With a thousand items, 999 + 998 + … + 1 cars are copied: about 500,000.

::::{div}
:class: afondo
7. The accumulator starts out empty, and each item is hooked onto the front, which costs just one step:

   ```text
   rev :: [Int] -> [Int]
   rev xs = go [] xs

   go :: [Int] -> [Int] -> [Int]
   go done []       = done
   go done (x : xs) = go (x : done) xs
   ```

   With a thousand items, a thousand steps. The first one to leave is the first one to go onto the pile, and it ends up last: like stacking plates.

8. You have to get to the car that has nothing behind it:

   ```text
   lastOne :: [Int] -> Int
   lastOne [x]      = x
   lastOne (_ : xs) = lastOne xs
   ```

   `first` only looks at the car in front of it. `lastOne` doesn't know which one is the last until it gets there, because each car only knows the one behind it.
::::
