---
title: "Trees"
subtitle: The signs on the highway
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You set out on a trip along a highway that keeps splitting in two. At each fork there's a sign: some cities to the left, others to the right. You choose one side and forget about the other for good.

You don't go through every city in the country to get to yours: you go through a few interchanges. And when a new exit opens, nobody rebuilds the whole network. The new stretch gets built, and the signs change on the road that leads to it. Everything else stays the same.

## The question

The previous chapter ended with a problem. `lookup` looks through your contacts name by name: with a thousand names, looking for somebody who isn't there costs a thousand questions. You open a phone book in the middle, but you can only go through the train from the engine, car by car.

What shape does the data need to have for each question to throw away half of it?

## The idea

The highway's: at each node, one piece of data and **two** roads.

```text
data Tree a = Empty | Node (Tree a) a (Tree a)
```

:::{important} A train that forks
A `Tree` is **either** `Empty` **or** a `Node` with a tree on the left, a piece of data in the middle, and another tree on the right. It's the `List` from chapter 11, but each car has **two** tails instead of one.
:::

If, on top of that, the smaller values go to the left of every node and the larger ones go to the right, the tree is a **search tree**. Each node is a sign.

## Building it

### 1 · A car with two tails

This is how you draw the tree of a club's member numbers, with 40 at the top:

```text
              40
           /      \
         20        60
        /  \      /  \
      10    30  50    70
```

The node at the top is called the **root**. Below each node hang its left branch and its right branch, and each branch is another tree. Computer science trees grow downward.

:::{tip} Predict
`Node` is a constructor, like `Rectangle`. How many pieces of data does it ask for? What type is `Node Empty 7 Empty`?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

small :: Tree Int
small = Node Empty 7 Empty

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-1.json","evaluador":{"tipos":"small"},"config":{"etiqueta":"types","idea":"Node asks for three pieces of data: a tree, a number, and another tree. Each one it receives takes away an arrow.","titulo":"A tree with just one node"}}
```

`Node :: Tree a -> a -> Tree a -> Tree a`. The type `Tree a` appears **inside** its own definition, twice: a tree is made of smaller trees. It's the inductive definition from chapter 6, with two tails.

### 2 · Going through both branches

To count the nodes, you count the ones on the left, the ones on the right, and one more, the one in the middle. That's **two** recursive calls, not one.

:::{tip} Predict
Look at the call tree. What shape is it?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

size :: Tree a -> Int
size Empty        = 0
size (Node l _ r) = size l + 1 + size r

main :: IO ()
main = print (size (Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-2.json","evaluador":{"arbol":"size"},"config":{"etiqueta":"two branches","idea":"Each call opens two more: the call tree has the same shape as the data tree.","titulo":"Counting the nodes"}}
```

The call tree **is** the data tree. In chapter 5, `fib` also opened two calls, and that's why it repeated work. Here nothing is repeated: each call looks at a different branch.

### 3 · In order

If you write the left branch first, then the data, and then the right branch, what do you get?

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

inOrder :: Tree a -> [a]
inOrder Empty        = []
inOrder (Node l x r) = inOrder l ++ [x] ++ inOrder r

main :: IO ()
main = print (inOrder (Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-3.json","config":{"etiqueta":"in order","idea":"First everything on the left, which is smaller; then the 20; then what's on the right.","titulo":"From tree to list"}}
```

`[10,20,30]`: **sorted**. In a search tree, everything on the left is smaller and everything on the right is larger. Read it in that order and you get the sorted list, without having sorted anything.

### 4 · Searching by throwing away half

Now, the sign. To find out whether 50 is a member, you ask at the root: is it smaller or larger than 40? Larger: the whole left branch is ruled out, without looking at it.

:::{tip} Predict
Which nodes does the search for 50 go through? How many are never looked at?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

members :: Tree Int
members = Node (Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty))
               40
               (Node (Node Empty 50 Empty) 60 (Node Empty 70 Empty))

isIn :: Int -> Tree Int -> Bool
isIn _ Empty = False
isIn x (Node l y r)
  | x < y     = isIn x l
  | x > y     = isIn x r
  | otherwise = True

main :: IO ()
main = print (isIn 50 members)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-4.json","evaluador":{"decide":true},"config":{"etiqueta":"searching","idea":"Each guard is a sign: smaller, to the left; larger, to the right. Three nodes looked at out of seven.","titulo":"Is 50 a member?"}}
```

40, 60, and 50: three nodes out of seven. The other four aren't even touched. With a list of seven numbers, 50 would have been in the fifth car.

The difference grows fast. In a tree with all its levels full, each new level doubles the nodes and adds one more: 1, 3, 7, 15… With 20 levels there's room for more than a million numbers, and any search asks, at most, **20 questions**. In a list of a million, looking for one that isn't there takes a million.

### 5 · Inserting without touching anything

To put 25 into a tree, you look for where it would go and, when you reach an `Empty`, you put a new node there. But in Haskell nothing changes. So what happens to the tree you had before?

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)
  deriving Show

insert :: Int -> Tree Int -> Tree Int
insert x Empty = Node Empty x Empty
insert x (Node l y r)
  | x < y     = Node (insert x l) y r
  | x > y     = Node l y (insert x r)
  | otherwise = Node l y r

old :: Tree Int
old = Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)

new :: Tree Int
new = insert 25 old

main :: IO ()
main = do
  print new
  print old
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-5.json","evaluador":{"comparte":true},"config":{"etiqueta":"inserting","idea":"Look at the memory: new doesn't copy the branch with the 10, it shares it with old. Only the nodes on the way are made.","titulo":"Putting in the 25"}}
```

Read the line of the second guard: `Node l y (insert x r)`. It makes a new node, with the same `y` and **the same** `l`, without copying it. Only the nodes on the way to the 25 are remade, the 20 and the 30. The branch with the 10 is shared by both trees, like the cars of `12 : receipt` in chapter 6.

That's why `old` is still intact, and you can go on using it. It's the highway: the new exit only changes the signs on the way to it.

### 6 · The lopsided tree

What if the members arrive in order: 1, 2, 3, 4? The 1 goes at the top. The 2 is larger: to the right. The 3, larger than 1 and than 2: to the right of the right. Each one hangs from the one before.

:::{tip} Predict
Look for the 4 in this tree. How many questions?
:::

```haskell
data Tree a = Empty | Node (Tree a) a (Tree a)

lopsided :: Tree Int
lopsided = Node Empty 1 (Node Empty 2 (Node Empty 3 (Node Empty 4 Empty)))

isIn :: Int -> Tree Int -> Bool
isIn _ Empty = False
isIn x (Node l y r)
  | x < y     = isIn x l
  | x > y     = isIn x r
  | otherwise = True

main :: IO ()
main = print (isIn 4 lopsided)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-trees-6.json","evaluador":{"decide":true},"config":{"etiqueta":"lopsided","idea":"Always to the right: each question throws away an empty branch. It's a list under another name.","titulo":"Searching a lopsided tree"}}
```

Four questions for four numbers: the same as in a list. The tree is correct, but it's **lopsided**: all the left branches are empty, and each question throws away… nothing.

What counts is the **height**, the number of nodes on the longest path down from the root. A well-balanced tree with a million numbers has height 20; a lopsided one, a million. And data that arrives in order is very common: members who sign up one after another, dates, order numbers.

::::{div}
:class: afondo
### 7 · Balancing

If the data already comes sorted in a list, you can build the good tree on purpose: the root is the item in the middle, the tree of the first half goes on the left, and the tree of the second half goes on the right.

```text
balanced :: [a] -> Tree a
balanced [] = Empty
balanced xs = Node (balanced (take m xs)) (xs !! m) (balanced (drop (m + 1) xs))
  where
    m = length xs `div` 2
```

With `[1 .. 1000000]` you get a tree of height 20, measured with GHC. If you put the numbers in one by one with `insert`, in order, the tree ends up lopsided: with ten thousand numbers, the height is ten thousand. With a million you can't even measure it in a reasonable time, because each `insert` goes through the whole tree.

But data almost never arrives all together: it arrives one item at a time, while the program is already searching. For that, there are trees that **rebalance themselves** when you insert: when one branch grows too much, they rotate a few nodes on the path to straighten it out. They're the ones Haskell's library uses in `Map` and `Set`, in chapter 15.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| The type | `data Tree a = Empty \| Node (Tree a) a (Tree a)` | A class `Node` with `left`, `value`, and `right`; the empty one is `None` | `inductive Tree (α : Type)` with `empty` and `node` |
| Inserting 25 | A new tree; `old` stays the same | The most natural thing is to change the node: `node.right = …`, and `old` has the 25 too | A new tree, as in Haskell |
| `inOrder` after inserting | `[10,20,30]` the old one, `[10,20,25,30]` the new one | `[10, 20, 25, 30]` both: they're the same object | `[10, 20, 30]` and `[10, 20, 25, 30]` |
| Ready-made, balanced | `Data.Map`, `Data.Set` (chapter 15) | There's no tree in the library: `bisect` on a sorted list | `Std.TreeMap` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. In Python you can write the tree without changing anything too, but the language doesn't ask you to; in Haskell and in Lean there's no other way.
:::

## Connections

- **History.** The binary search tree doesn't have a single inventor: around 1960, several people found it independently, among them P. F. Windley, Andrew D. Booth, Andrew Colin, and Thomas N. Hibbard. The problem of the lopsided tree was solved very soon: in 1962, Georgy Adelson-Velsky and Evgenii Landis published the first trees that rebalance themselves, **AVL trees**.
- **Sharing.** The fact that the old tree is still alive after an insertion is called **persistence**. Chris Okasaki devoted a whole book to it, [*Purely Functional Data Structures*](https://www.cambridge.org/core/product/identifier/9780511530104/type/book) (Cambridge University Press, 1998), with the code in Standard ML and in Haskell. Its second chapter is exactly this: copying the path and sharing the rest, in lists and in search trees.
- **Mathematics.** A tree with *n* full levels has 2ⁿ − 1 nodes, so about log₂ *N* levels are enough for *N* items. Since 2¹⁰ = 1024, a thousand items fit in 10 levels, and a million in 20. It's the same as the number of rounds in a single-elimination tournament: with 64 teams, there are six.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"c","ruta":"/chapters/trees","texto":"The game of guessing a number from 1 to 100: there the tree is built with pointers, and it also gets lopsided when the data arrives in order."},
{"libro":"sql","ruta":"/chapters/indexes","texto":"The academy's 20,000 grades: a PostgreSQL index is a tree, the B-tree, and the database goes down it instead of looking at every row."},
{"libro":"rust","ruta":"/capitulos/box","texto":"A type that contains itself doesn't know how big it is: there it goes in a box, Box, and a sorted tree is one of the exercises."}
]}
```

## What is still missing

All the search tree functions in this chapter are for `Int`. For contacts sorted by name you'd need the same ones, with `String`. If you change `Int` to `a` in `insert`, GHC complains:

```text
error: [GHC-39999]
    • No instance for ‘Ord a’ arising from a use of ‘<’
```

It's right: `insert` compares with `<`, and not every type can be compared. Functions can't be compared; the shapes from chapter 11 can't either, unless we say how.

That `Ord` belongs to the same family as the `Show` and the `Eq` in `deriving`, the `Num` from chapter 3, and the `Foldable` from chapter 8: we've been glimpsing them throughout the book. What are they, and how do you say which types know how to compare, print, or add?

## Exercises

1. **Adding up.** Write `sumTree :: Tree Int -> Int`. With `members` it has to give 280.

2. **The height.** Write `height :: Tree a -> Int`. With `members` it gives 3; with `lopsided`, 4. `max` will come in handy.

3. **The smallest.** In a search tree, where's the smallest number? Write `smallest :: Tree Int -> Maybe Int`. With `members` it gives `Just 10`, and with `Empty`, `Nothing`.

4. **The mirror.** Write `mirror :: Tree a -> Tree a`, which swaps each left branch with the right one. What does `inOrder (mirror members)` give?

5. **Sorting with a tree.** Write `fromList :: [Int] -> Tree Int` with `foldr` and `insert`. What does `inOrder (fromList [30, 10, 50, 20, 10])` do? What about the repeated ones?

6. **Counting questions.** In `members`, how many nodes does `isIn` look at to find 70? What about 35, which isn't there? And what about 1000 in `fromList [1 .. 1000]`?

::::{div}
:class: afondo
7. **Your contacts in a tree.** With a `Tree (String, String)` sorted by name, write `findPhone :: String -> Tree (String, String) -> Maybe String`. That fixes what was still missing in chapter 12.

8. **`map` for trees.** Write `mapTree :: (a -> b) -> Tree a -> Tree b`, which applies a function to each piece of data without changing the shape of the tree. Is `mapTree negate members` still a search tree?
::::

## Answers

1. The shape of `size`, adding the number in the node instead of 1:

   ```text
   sumTree :: Tree Int -> Int
   sumTree Empty        = 0
   sumTree (Node l x r) = sumTree l + x + sumTree r
   ```

2. One node more than the taller of its two branches:

   ```text
   height :: Tree a -> Int
   height Empty        = 0
   height (Node l _ r) = 1 + max (height l) (height r)
   ```

3. The smallest is the one farthest to the left. If a node has nothing on its left, the smallest is that node:

   ```text
   smallest :: Tree Int -> Maybe Int
   smallest Empty            = Nothing
   smallest (Node Empty x _) = Just x
   smallest (Node l _ _)     = smallest l
   ```

4. You swap the branches, and mirror each one:

   ```text
   mirror :: Tree a -> Tree a
   mirror Empty        = Empty
   mirror (Node l x r) = Node (mirror r) x (mirror l)
   ```

   `inOrder (mirror members)` gives `[70,60,50,40,30,20,10]`: the list in reverse.

5. `foldr` puts the numbers in from right to left, starting with the empty tree:

   ```text
   fromList :: [Int] -> Tree Int
   fromList = foldr insert Empty
   ```

   `inOrder (fromList [30, 10, 50, 20, 10])` gives `[10,20,30,50]`: it **sorts**, and removes the repeated ones, because `insert` doesn't put in a number that's already there (the third guard). It's a real sorting algorithm, tree sort.

6. For 70, it looks at three nodes: 40, 60, and 70. For 35, it looks at three too: 40, 20, and 30, where it reaches an `Empty` on the right. In `fromList [1 .. 1000]`, `foldr` puts in 1000 first, then 999… and each one hangs to the left of the one before: the tree is lopsided, and 1000 is at the root, so **one** question is enough. Looking for 1 would cost a thousand.

::::{div}
:class: afondo
7. Only the name is compared, and the phone number is returned:

   ```text
   findPhone :: String -> Tree (String, String) -> Maybe String
   findPhone _ Empty = Nothing
   findPhone n (Node l (name, tel) r)
     | n < name  = findPhone n l
     | n > name  = findPhone n r
     | otherwise = Just tel
   ```

   Strings are compared the way a dictionary orders words: `"Ana" < "Luis"` is `True`.

8. The same shape, with the function applied at each node:

   ```text
   mapTree :: (a -> b) -> Tree a -> Tree b
   mapTree _ Empty        = Empty
   mapTree f (Node l x r) = Node (mapTree f l) (f x) (mapTree f r)
   ```

   `mapTree negate members` is no longer a search tree: to the left of −40 is −20, which is larger. `mapTree` keeps the shape, not the order. It's no coincidence that `map` and `mapTree` look so much alike: you'll see why in chapter 20.
::::
