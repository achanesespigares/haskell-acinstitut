---
title: Names that don't change
subtitle: The scoreboard and the score sheet
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

A basketball game. At halftime, the home team has 40 points. There are two ways of keeping score.

On the wall is the **scoreboard**, with its lights. A shot goes in, the 40 goes off and the 42 comes on. The 40 no longer exists.

At the table, somebody fills in the **score sheet**. A shot goes in and they write down a new line: minute 21, 42 points. The line before it stays where it is.

Both of them tell the story of the same game. But if you ask at the end “what was the score at halftime?”, only the score sheet knows.

## The question

Can you keep track of something that changes without ever erasing anything?

## The idea

Almost all languages work like the scoreboard. A variable is a box: you erase what was there and write something else.

Haskell works like the score sheet. A name says **what** something **is**, and it says it forever:

```text
halftime = 40
```

There will never be another line saying that `halftime` is something else. What about when something changes? You don't erase the old value: you give **a new name to the new one**.

```text
minute21 = halftime + 2
```

:::{important} A name is not a box
In Haskell there are no boxes that get erased and filled in again. There are names, and each name belongs to just one thing. That's why you don't say “`x` stores a 5”, but “`x` **is** 5”.
:::

## Building it

### 1 · What if *x* is *x* + 1?

The previous chapter ended with a question. In many languages, `x = x + 1` is the most normal thing in the world: add 1 to the scoreboard. What does Haskell do?

:::{tip} Predict
Will it compile? And if it does, what will it print?
:::

```haskell
main :: IO ()
main = print x

x :: Int
x = x + 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-1.json","config":{"etiqueta":"<<loop>>","idea":"An equality that can't be true. GHC doesn't complain, but x still has to be calculated.","titulo":"x is x + 1"}}
```

It compiles, because it's correctly written: `x` is an integer, and so is `x + 1`. The problem comes when it has to be calculated. To know the value of `x` you have to add `x + 1`, and to add you need to know the value of `x`. It's a dog chasing its own tail. The program notices and stops: that's the *loop* in the message.

Notice what it **hasn't** done: add 1. To Haskell, that line doesn't say “add 1 to `x`”. It says “`x` is equal to `x` plus 1”, and no number satisfies that.

(If you try it in GHCi, it will sit there thinking without saying anything. You stop it with Ctrl + C.)

### 2 · Two lines for the same name

Another way of trying to change a name: defining it twice.

```haskell
main :: IO ()
main = print price

price :: Int
price = 5

price :: Int
price = 7
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-2.json","config":{"etiqueta":"doesn't compile","idea":"If the order doesn't matter, which of the two prices would count?","titulo":"One name, two values"}}
```

`Multiple declarations`, says GHC: it doesn't allow several definitions, and there's a logic to it. In chapter 1 you saw that the order of the lines doesn't matter. So there isn't a “first” one and a “last” one that overrules the other: there are two statements that contradict each other.

### 3 · Writing down instead of erasing

On to the game. A basket adds 2 points. It's a function: it receives the points there were and returns the points there are.

:::{tip} Predict
This program first prints the score at minute 22, and then the score at halftime. Which two numbers will you get?
:::

```haskell
basket :: Int -> Int
basket points = points + 2

halftime :: Int
halftime = 40

minute21 :: Int
minute21 = basket halftime

minute22 :: Int
minute22 = basket minute21

main :: IO ()
main = do
  print minute22
  print halftime
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-3.json","config":{"etiqueta":"the score sheet","idea":"The memory is the score sheet of the game: one line for each moment. None of them is erased.","titulo":"Two baskets"}}
```

You get 44 and 40. The game has moved on, and the 40 from halftime is still there, untouched.

`basket` doesn't change the points it receives. It couldn't even if it wanted to. With the number it's given, it **makes another one**. In Haskell, everything that in other languages is “changing something” is done like this: a function that receives the old and returns the new.

Here you also see a new word, `do`. It lets `main` do several things, one after another. Each one goes on its own line, and they all start in the same column.

### 4 · Names for internal use

Sometimes, to calculate something, it's handy to give an intermediate step a name. You buy three units of a product and get a tenth off:

```haskell
toPay :: Int -> Int
toPay price = total - discount
  where
    total = price * 3
    discount = total `div` 10

main :: IO ()
main = print (toPay 20)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-4.json","evaluador":{"nombres":true},"config":{"etiqueta":"where","idea":"total and discount only exist inside toPay. Watch the memory to see when they appear and when they go away.","titulo":"Three, with a discount"}}
```

You can read it straight through, `where` included, like a math problem: you have to pay the total minus the discount, **where** the total is the price times 3 and the discount is a tenth of the total.

The important part goes on top, and the details go below. The order, as you know, doesn't matter.

Two more things:

- **Indentation counts.** What goes below `where` has to be farther to the right than `toPay`, and all its lines have to start in the same column. That's how Haskell knows what belongs to what.
- **Behind closed doors.** `total` and `discount` are known only inside `toPay`. If `main` asked for `discount`, GHC would say `Variable not in scope`: out there, nobody has defined it.

There's another way of saying the same thing, with `let … in`, which puts the names first:

```text
toPay price =
  let total = price * 3
      discount = total `div` 10
  in total - discount
```

Choose the one that reads better. In this book we'll almost always use `where`.

### 5 · The same name in two places

In section 2, two `price`s were an error. Here there are two as well.

:::{tip} Predict
Does it compile? And if it does, what does it print: 14 and 100, or 200 and 100?
:::

```haskell
price :: Int
price = 100

double :: Int -> Int
double price = price + price

main :: IO ()
main = do
  print (double 7)
  print price
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-5.json","config":{"etiqueta":"shadowing","idea":"There's one price for the whole program and another that only exists inside double.","titulo":"Two with the same name"}}
```

It compiles, and it prints 14 and 100. They don't contradict each other because they live in different places: one works for the whole program, and the other works only inside `double`. It's like having a classmate and a neighbor who are both called Ana: in class, “Ana” is your classmate.

Inside `double`, the inner name **shadows** the outer one. It doesn't change the outer one: it just covers it up. Once you're out, `price` is still 100.

### 6 · You can always substitute

It may look like a limitation that nothing changes. Actually, it's what makes the board work.

Look at this Python function. Each time you call it, it gives you the next number:

```text
count = 0

def bump():
    global count
    count = count + 1
    return count
```

`bump() + bump()` gives 3, because the first call gives 1 and the second gives 2. But if you start again with `count` at 0, `2 * bump()` gives 2. Anybody would say that adding something to itself is multiplying it by two, and here it isn't.

In Haskell it is, always. A function, given the same thing, **always gives the same thing**. That's why you can replace a name with its value, or `f 3 + f 3` with `2 * f 3`, without looking at anything else: not at what has happened before, nor at how many times `f` has been called. This is called **referential transparency**. The name is scary, but you already know it: it's what makes it possible for each line on the board to start with an =.

::::{div}
:class: afondo
### 7 · Chasing your own tail isn't always bad

`x = x + 1` doesn't work, because to know `x` you need `x`. What about this one? It talks about itself too.

```haskell
main :: IO ()
main = print (take 3 ones)

ones :: [Int]
ones = 1 : ones
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-names-6.json","config":{"etiqueta":"in depth","idea":"ones is a list: a 1 and, after it, ones. Look at how it ends up in memory.","titulo":"A list of ones"}}
```

The colon, `:`, puts an item at the front of a list. So `ones` is a 1 followed by… `ones`. That is, 1, 1, 1, 1… endlessly.

The difference from `x = x + 1` is subtle. To know what the **first** item of `ones` is, you don't need anything else: it's a 1, written right there. The rest can wait. With `x`, on the other hand, there's nothing you know to begin with. A definition that chases its own tail works if, before it gets back to itself, it **hands something over**.

And look at the memory: the infinite list takes up a single box, which leads back to itself.

Does Haskell always notice that a calculation is never going to end? No. The [GHC documentation](https://hackage.haskell.org/package/base/docs/Control-Exception.html#t:NonTermination) warns that it doesn't guarantee it. With `f n = f (n + 1)`, for example, the program goes around forever without saying anything. It isn't carelessness: in 1936, Alan Turing proved that no program can decide, for all the others, whether they end or not.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| `x = x + 1` | It compiles, and it stops when it's calculated: `<<loop>>` | Adds 1 to `x` | It doesn't compile: it doesn't see how to prove that the calculation ends |
| Defining `price` twice | It doesn't compile | The last one counts | It doesn't compile |
| Names that belong to a single function | `where` or `let` | The ones assigned inside it | `where` or `let` |
| A function, given the same thing | Always gives the same | Can give different things | Always gives the same |

Checked with GHC 9.14.2, Python 3.13 and Lean 4.36. Lean takes Haskell's idea one step further: it won't even let you define something if it doesn't know that it ends.
:::

## Connections

- **Mathematics.** When a proof starts with “let *n* be a prime number”, that *n* doesn't change halfway down the page. If another number is needed, it gets another name. Haskell does the same.
- **Accounting.** The score sheet isn't just a basketball thing. Spain's [Commercial Code](https://www.boe.es/buscar/act.php?id=BOE-A-1885-6627), in Article 29, requires account books to be kept in date order, with nothing crossed out or scraped off. What's written down stays written down.
- **Computing.** Programs that store versions of a piece of work, such as Git, are score sheets too: each version is new, and the earlier ones are still there in case you have to go back.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/variables","texto":"There a name doesn't change either, unless you ask for it with `mut`. The middle ground between the scoreboard and the score sheet."},
{"libro":"python","ruta":"/chapters/variables-assignment","texto":"The scoreboard: the same name keeps changing its value, and you have to keep track of it."},
{"libro":"go","ruta":"/capitulos/variables","texto":"Another scoreboard, with two signs: `:=` for a brand-new name and `=` for changing it."},
{"libro":"cpp","ruta":"/chapters/variables","texto":"The statue in the cast: there a name only stays still if it has const, and the book adds it whenever it can."}
]}
```

## What is still missing

In GHCi, two to the power of one hundred is a number with 31 digits. Now ask for the same calculation saying that the result is an `Int`:

```text
ghci> 2 ^ 100
1267650600228229401496703205376
ghci> 2 ^ 100 :: Int
0
```

**Zero.** We've just said that, in Haskell, the same thing always gives the same. How can one calculation have two results?

## Exercises

1. **Inside and outside.** Without running it, say what this program prints.

   ```text
   x :: Int
   x = 3

   add :: Int -> Int
   add x = x + 10

   main :: IO ()
   main = do
     print (add 1)
     print x
   ```

2. **Free throw.** Add two things to the game: a function `freeThrow`, which adds 1 point, and a line of the score sheet, `minute23`, in which a free throw goes in after minute 22. Make the program print only the result at minute 23.

3. **What fails?** Say what happens with each one and why. In (b), think first about whether any number satisfies the equation.

   ```text
   (a)  grade = 7
        grade = 9
        main  = print grade

   (b)  x = 2 * x
        main = print x

   (c)  main = print vat
        finalPrice p = p + vat
          where vat = p * 0.21
   ```

4. **The hypotenuse.** Write `hypotenuse :: Double -> Double -> Double`, which receives the two legs. Use `where` to give names to the squares. With 3 and 4 it has to give 5.0.

5. **Only once.** With `total = 8 * 5`, write the lines of the board for `total + total`. How many multiplications does Haskell do?

6. **From scoreboard to score sheet.** This Python program keeps the balance of an account. Write it in Haskell.

   ```text
   balance = 100
   balance = balance - 30
   balance = balance + 50
   print(balance)
   ```

::::{div}
:class: afondo
7. **The blinker.** Define an infinite list, `blinker`, which is `True`, `False`, `True`, `False`… and talks about itself, like `ones`. Print its first five items.

8. **The next one.** Why can't you write a Haskell function like Python's `bump`, which gives a different number each time it's called? What would it have to receive to be able to do something similar?
::::

## Answers

1. 11 and 3. Inside `add`, `x` is what it's given, a 1, and it shadows the outer `x`. Outside, `x` is still 3.

2. You add a function and a line of the score sheet, and `main` asks for it:

   ```text
   freeThrow :: Int -> Int
   freeThrow points = points + 1

   minute23 :: Int
   minute23 = freeThrow minute22

   main :: IO ()
   main = print minute23
   ```

   It prints 45.

3. (a) It doesn't compile: `grade` is defined twice. (b) It compiles, and when it runs it stops with `<<loop>>`. There is a number that satisfies the equation, 0, but Haskell doesn't solve equations: it just replaces `x` with `2 * x`, and runs into `x` again. (c) It doesn't compile: `vat` is a name inside `finalPrice`, and `main` is outside. (VAT is a sales tax; in Spain it's usually 21%.)

4. For example:

   ```text
   hypotenuse :: Double -> Double -> Double
   hypotenuse a b = sqrt (a2 + b2)
     where
       a2 = a * a
       b2 = b * b
   ```

5. Just one:

   ```text
     total + total
   = 8 * 5 + 8 * 5
   = 40 + 40
   = 80
   ```

   The two `8 * 5`s are the same calculation, the one for `total`, and that's why they change at the same time.

6. One name for each moment:

   ```text
   initial :: Int
   initial = 100

   afterPayment :: Int
   afterPayment = initial - 30

   afterDeposit :: Int
   afterDeposit = afterPayment + 50

   main :: IO ()
   main = print afterDeposit
   ```

   It prints 120. The names can be different, but there have to be three of them.

::::{div}
:class: afondo
7. The list starts with a `True` and a `False`, and then starts over:

   ```text
   blinker :: [Bool]
   blinker = True : False : blinker

   main :: IO ()
   main = print (take 5 blinker)
   ```

   It prints `[True,False,True,False,True]`.

8. Because a Haskell function, given the same thing, always gives the same thing, and `bump` isn't given anything: it could only ever give the same number. The one in Python can because it keeps the count on a scoreboard, `count`, which changes in secret. In Haskell, what changes has to be visible: the function receives the count and returns the next one.

   ```text
   bump :: Int -> Int
   bump count = count + 1
   ```
::::
