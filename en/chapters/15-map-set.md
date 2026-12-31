---
title: "Map and Set"
subtitle: The library's card catalog
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

In an old library, the catalog is a cabinet of drawers full of cards. Each card has a title and, below it, where the book is. The cards are in alphabetical order, and each drawer has a label: “A–C”, “D–F”…

To find a book you don't look at every card: you go to the drawer with the right label and, inside it, you jump forward or backward. To add a new book, its card goes in its place and the order takes care of itself.

And each title has **one** card. If somebody wanted to write down a title twice, the librarian wouldn't let them.

## The question

The previous chapter left us a search tree that worked for any type that can be ordered, and three unsolved problems: it gets lopsided if the data arrives in order, it only stores keys (a contact list needs a phone number with each name), and it doesn't know how to delete.

Has somebody already solved all this in Haskell's library, and solved it well?

## The idea

Yes. It's in two modules that come with GHC: `Data.Map`, for storing pairs of **key** and **value**, and `Data.Set`, for storing **keys alone**, with no repeats.

```text
import qualified Data.Map as Map
import qualified Data.Set as Set
```

:::{important} A card catalog that stays in order
A `Map k v` stores, for each key of type `k`, a value of type `v`, and never the same key twice. A `Set a` stores keys with no repeats. Both ask for `Ord` on the key, like the tree in chapter 13, and inside they **are** search trees, but ones that don't get lopsided.
:::

`qualified` makes you write the module's name in front: `Map.insert`, `Set.insert`. You need it, because the two modules have functions with the same names as the ones for lists: `filter`, `map`, `lookup`…

## Building it

### 1 · A map

You make a map with `Map.fromList`, from a list of pairs. It doesn't matter what order they come in: the map keeps them sorted by key.

:::{tip} Predict
The list starts with Luis. What order do the cards end up in? What do you get when you look for Eva?
:::

```haskell
import qualified Data.Map as Map

contacts :: Map.Map String String
contacts = Map.fromList [("Luis", "600 333 444"), ("Ana", "600 111 222")]

main :: IO ()
main = do
  print (Map.lookup "Ana" contacts)
  print (Map.lookup "Eva" contacts)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-1.json","config":{"etiqueta":"a map","idea":"fromList sorts the cards by key. lookup answers with a Maybe, as in chapter 12.","titulo":"Your contacts, in a map"}}
```

`Just "600 111 222"` and `Nothing`. These are the contacts from chapter 12, but now the search doesn't go through the list name by name: it goes down a tree.

You read the type like this: `Map.Map String String` is a map with keys of type `String` and values of type `String`. And when the map is printed, you get `fromList [("Ana","600 111 222"),("Luis","600 333 444")]`: the pairs, in order. You can't see the tree inside, and you don't need to.

### 2 · Adding without touching anything

`Map.insert` puts in a pair. If the key was already there, it changes its value. And, as in chapter 13, the map you had before doesn't change.

```haskell
import qualified Data.Map as Map

contacts :: Map.Map String String
contacts = Map.fromList [("Ana", "600 111 222"), ("Luis", "600 333 444")]

updated :: Map.Map String String
updated = Map.insert "Eva" "600 555 666" contacts

main :: IO ()
main = do
  print updated
  print (Map.size contacts, Map.size updated)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-2.json","config":{"etiqueta":"inserting","idea":"Eva goes in her place, between Ana and Luis. The old contacts still have two cards.","titulo":"Adding Eva"}}
```

`(2,3)`: `contacts` still has two cards and `updated` has three. Inside, the same thing happens as in chapter 13: the new map shares with the old one everything that isn't on the way to Eva.

The other functions read like plain English:

| Function | What it does | With the contacts |
|---|---|---|
| `Map.member "Ana"` | Is the key there? | `True` |
| `Map.delete "Luis"` | Removes the card | a map with just one card |
| `Map.findWithDefault "?" "Eva"` | Looks for it, and if it isn't there gives the fallback value | `"?"` |
| `Map.adjust f "Ana"` | Changes the value of a key with `f` | |
| `Map.toList` | The pairs, in order | `[("Ana",…),("Luis",…)]` |

### 3 · Counting

The most common thing to do with a map is **counting**: how many times each word appears in a text. `Map.insertWith` puts in a pair and, if the key was already there, combines the new value with the old one using a function, here `+`.

:::{tip} Predict
“the” appears twice. When is the calculation `1 + 1` done?
:::

```haskell
import qualified Data.Map as Map

count :: [String] -> Map.Map String Int
count []       = Map.empty
count (w : ws) = Map.insertWith (+) w 1 (count ws)

main :: IO ()
main = print (count ["the", "cat", "the", "tree"])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-3.json","config":{"etiqueta":"counting","idea":"The second time “the” arrives, insertWith doesn't add: it leaves 1 + 1 written down. The addition is done when printing.","titulo":"Counting words"}}
```

`fromList [("cat",1),("the",2),("tree",1)]`. Look at step 11: inside the map there's `("the", 1 + 1)`, **not added up**. `insertWith` is in no hurry: it leaves the calculation written down, and it's done when `print` needs it. It's laziness again, the same as with `foldl` in chapter 8. With four words it doesn't matter; with all of *Don Quixote*, it does. It'll be back in Part IV.

With this you can already count the words in any text: it's the heart of the project in chapter 26.

### 4 · Sets

A `Set` is a map without values: only keys, sorted and with no repeats. It's the idea of a set in mathematics, and it has its operations: union, intersection, difference.

:::{tip} Predict
What different letters does “mississippi” have? And which ones does it share with “missouri”?
:::

```haskell
import qualified Data.Set as Set

a :: Set.Set Char
a = Set.fromList "mississippi"

b :: Set.Set Char
b = Set.fromList "missouri"

main :: IO ()
main = do
  print a
  print (Set.intersection a b, Set.member 'p' b)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-4.json","config":{"etiqueta":"sets","idea":"fromList removes the repeated letters and sorts the rest. The intersection keeps the letters that are in both words.","titulo":"The letters of two words"}}
```

`fromList "imps"`: eleven letters, but only four different ones, in order. The ones in common with “missouri” are `"ims"`, and the `p` isn't in “missouri”. A set of letters is printed as text, because that's how `Show` prints lists of letters.

To remove the repeated items from a list, this is the shortest way: `Set.toList (Set.fromList xs)`. What's more, the result is sorted.

### 5 · Why it doesn't get lopsided

Inside, `Map` and `Set` are search trees, like the ones in chapter 13, with one more piece of data at each node: **how many nodes there are from it down**, including that one. When you insert or delete, the library checks whether one branch has grown too much compared with the other, and if so it rotates a piece of the tree to straighten it out. The library's documentation says they're *size balanced binary trees*: trees balanced by the number of nodes.

That way, searching, inserting, and deleting always cost around log₂ *n* questions: about 20 with a million keys, whatever order they arrive in. Measured with GHC, with a million pairs:

| | Looking for one key |
|---|---|
| In the list, with `lookup` | About 6.6 milliseconds on average (it goes through the list pair by pair) |
| In the map, with `Map.lookup` | Around one microsecond |

Thousands of times faster. The exact numbers change from one computer to another; the difference doesn't.

::::{div}
:class: afondo
### 6 · Folding into a map

`count` is recursive, but it has the shape you saw in chapter 8: something for the empty list, and a way to combine each word with what the rest gives. It's a `foldr`:

```haskell
import qualified Data.Map as Map

letters :: String -> Map.Map Char Int
letters = foldr (\c m -> Map.insertWith (+) c 1 m) Map.empty

main :: IO ()
main = print (letters "data")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-5.json","config":{"etiqueta":"in depth","idea":"foldr starts from the right: the last letter is the first one to go into the map.","titulo":"The letters of “data”"}}
```

`fromList [('a',2),('d',1),('t',1)]`. The empty map plays the part of `0`, and `insertWith` plays the part of `+`.

There's a version of `Data.Map` that doesn't leave calculations written down: `Data.Map.Strict`. Its documentation says that it **evaluates each value before storing it**, and that this usually works better when you don't need laziness. For counting, it's the right one. The functions have the same names; only the `import` changes.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Key and value | `Map.Map String String` | `dict` | `Std.TreeMap`, `Std.HashMap` |
| Inside | A balanced tree: sorted keys | A hash table: keys in no order | `TreeMap`, a tree; `HashMap`, a hash table |
| Going through it | In key order: Ana, Luis | In **order of arrival**: Luis, Ana | `TreeMap`, in key order |
| Inserting | A new map; the old one is still there | It changes the dictionary | A new map |
| Sets | `Set.fromList "mississippi"` | `set("mississippi")` | `Std.TreeSet`, `Std.HashSet` |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. A hash table doesn't need to put keys in order, only to know whether they're equal and to work out a number from them. That's why a Python `dict` doesn't ask for an order, and that's why it doesn't have one.
:::

## Connections

- **History.** The documentation of `Data.Map` cites several papers as its basis. Two of them are Stephen Adams's *Efficient sets: a balancing act* (Journal of Functional Programming, 1993), written for a functional language, and *Binary search trees of bounded balance*, by J. Nievergelt and E. M. Reingold (SIAM Journal on Computing, 1973), which came up with the idea of balancing by size. The AVL trees in chapter 13 balance by height; these balance by number of nodes.
- **Mathematics.** A `Map` is a **function with a finite domain**: each key has one value, and never two. That's why `Map.lookup` returns a `Maybe`: outside the domain, the function isn't defined (chapter 12). And a `Set` is a finite set, with its union and intersection.
- **Trees or tables.** For fast searching, there are two big families: trees, which ask for an order and keep it, and hash tables, which only ask for a way to turn the key into a number. Python chose tables for `dict`; Haskell's basic library chose trees. Both are good, and each can do something the other can't.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/mapas","texto":"The waiter's order pad, with a line for each dish: there you also count with a map, and its order changes each time you go through it."},
{"libro":"python","ruta":"/chapters/dictionaries","texto":"Your phone's contacts, where you look up Marta and her number appears: there the map is a dict."},
{"libro":"c","ruta":"/chapters/hash-tables","texto":"The theater's coat check, with its numbered tag: there you build a hash table by hand, the other family."},
{"libro":"cpp","ruta":"/chapters/associative","texto":"The reservation book and the list at the door: there std::map is a red-black tree that's changed in place, and std::unordered_map is a hash table."}
]}
```

## What is still missing

In section 3, the map stored `1 + 1` without adding it up, and the addition waited until the `print`. It isn't the first time. In chapter 1, ``broken = 7 `div` 0`` didn't stop anything as long as nobody used it. In chapter 7, `map` and `filter` gave the first result before looking at the rest. In chapter 8, `foldl` filled hundreds of megabytes with calculations that were written down but not done.

Haskell doesn't do a calculation until somebody needs it. Who decides when it's needed? And what do you gain, and what do you lose, by waiting?

## Exercises

1. **With a fallback.** With the contacts from section 2, write `phone :: String -> String`, which returns the phone number, or `"unknown"` if it isn't there. Use `Map.findWithDefault`.

2. **Deleting.** What do `Map.member "Luis" (Map.delete "Luis" contacts)` and `Map.member "Luis" contacts` give? Why don't they contradict each other?

3. **Counting letters.** With `letters`, or with `count` if you change `String` to `Char` in its type, what do you get when you count the letters of “abracadabra”?

4. **No repeats.** Write `distinct :: Ord a => [a] -> [a]` with a `Set`. What does `distinct [3, 1, 3, 2, 1]` give? Does it keep the order of the list?

5. **Words in common.** Write `common :: [String] -> [String] -> [String]`, the words that are in both lists, with no repeats.

6. **One key, twice.** What does `Map.fromList [("a", 1), ("a", 2)]` give? What about `Map.size` of that map?

::::{div}
:class: afondo
7. **The other way around.** Write `inverse :: Map.Map String String -> Map.Map String String`, which gives, for each phone number, the name. What happens if two people share a phone number?

8. **The most common one.** With the map from `count`, write `mostCommon :: Map.Map String Int -> Maybe String`. With `count ["the", "cat", "the", "tree"]` it gives `Just "the"`.
::::

## Answers

1. `findWithDefault` asks for the fallback, the key, and the map:

   ```text
   phone :: String -> String
   phone n = Map.findWithDefault "unknown" n contacts
   ```

2. `False` and `True`. `Map.delete` makes a new map without Luis; `contacts` still has him. They're two different maps.

3. `fromList [('a',5),('b',2),('c',1),('d',1),('r',2)]`.

4. You put everything into a set and take it out:

   ```text
   distinct :: Ord a => [a] -> [a]
   distinct xs = Set.toList (Set.fromList xs)
   ```

   `distinct [3, 1, 3, 2, 1]` gives `[1,2,3]`: it doesn't keep the order of the list. The result is sorted.

5. The intersection of two sets:

   ```text
   common :: [String] -> [String] -> [String]
   common xs ys = Set.toList (Set.intersection (Set.fromList xs) (Set.fromList ys))
   ```

6. `fromList [("a",2)]`, of size 1. With a repeated key, the **last** one wins: each `insert` changes the value of the one before.

::::{div}
:class: afondo
7. You turn the pairs around and make the map again:

   ```text
   inverse :: Map.Map String String -> Map.Map String String
   inverse m = Map.fromList [(tel, name) | (name, tel) <- Map.toList m]
   ```

   If two people share a phone number, that key appears just once in the new map, and the name that comes **later** in alphabetical order wins (the last one in `toList`). A map is a function: it can't give two values for the same key.

8. You go through the pairs, keeping the one with the highest count:

   ```text
   mostCommon :: Map.Map String Int -> Maybe String
   mostCommon m = fmap fst (foldr better Nothing (Map.toList m))
     where
       better p Nothing = Just p
       better p (Just q)
         | snd p > snd q = Just p
         | otherwise     = Just q
   ```

   `fmap fst` keeps only the word from the pair inside the `Just`, without opening the `Just` by hand: you'll see it in chapter 20.
::::
