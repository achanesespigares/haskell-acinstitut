---
title: Proving with equalities
subtitle: The dominoes
---

```{anywidget} ../widgets/rutas.mjs
{}
```


## Starting point

You've set up a thousand dominoes in a row, standing on end, and you want to be sure that they'll all fall. You could push the first one and watch. But what if there were a million? What if the row never ended?

There's a way of knowing without looking at them one by one. Two things are enough:

- The first domino falls.
- Each domino, if it falls, knocks over the next one.

With that, they all fall. The first one knocks over the second, the second knocks over the third, and so on until the last one, however far away it is.

## The question

At the end of the previous chapter there were three ways of writing the same thing: `map double (map (+ 1) receipt)`, a lambda and `map (double . (+ 1)) receipt`. With the receipt, all three give the same list, `[26,16,62,12]`. But the receipt is just one list.

Can you be **sure** that they give the same result with **all** lists and all functions, without trying them one by one?

## The idea

Yes: you **prove** it. And in Haskell, proving is a lot like what the board already does: replacing one expression with another that is equal, using the program's equations. The difference is that, instead of numbers, there are **letters**.

For lists, you use the dominoes. You prove that the equality holds for the empty list, `[]`. And you prove that, if it holds for a list `xs`, it also holds for the one with one more car, `x : xs`. This is called **induction**.

:::{important} Two tools
**Substituting**: an expression can be replaced with another one that is equal, anywhere. **Induction on lists**: the case `[]`, and the case `x : xs` supposing that it already holds for `xs`.
:::

## Building it

### 1 · The board, with letters

In chapter 9, the board calculated `(double . (+ 1)) 5` and got 12. Do the same thing, but without saying which number it is: with an `x`.

:::{tip} Predict
Which equations will be used, and in which order? Will you need to know the value of `x` at any point?
:::

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-proving-1.json","config":{"etiqueta":"with letters","idea":"The same steps as the board in chapter 9, but without knowing which number x is. Next to each line, the reason."}}
```

Look at the column on the right: each line says **why** it's equal to the one before. That's how you write a proof. And since the value of `x` hasn't been used at any point, the equality holds for any `x`.

This works because in Haskell **you can always substitute**. It's what you saw in chapter 2: a name always has the same value, and a function with the same arguments always gives the same thing. In a language where a function can print on the screen or change a variable, replacing `double 5` with `10` can change what the program does. Here, never.

### 2 · Examples aren't enough

Wouldn't it be enough to try lots of examples? Here's a famous one, from Leonhard Euler: the formula n² + n + 41 gives a prime number with n = 0, 1, 2… up to 39. Forty primes in a row. But with n = 40 it gives 1681, which is 41 · 41.

It's the same with programs. Somebody might think that reversing two trains hooked together is the same as reversing each one and hooking them together. With `xs = [1]` and `ys = []` it works. With `[1, 2]` and `[3]`:

```haskell
rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

main :: IO ()
main = print (rev ([1, 2] ++ [3]), rev [1, 2] ++ rev [3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-proving-1.json","config":{"etiqueta":"a counterexample","idea":"Look at both sides at the end. They're the same cars, but in a different order.","titulo":"Reversing and hooking, or hooking and reversing","entera":true}}
```

`[3,2,1]` and `[2,1,3]`. A single example that fails is enough to know that something is **false**. But no number of examples that work is enough to know that it's **true**. For that you need a proof.

### 3 · Before proving, an example

Before proving something with letters, it's a good idea to look at a case with numbers, to see which equations are used. You're going to prove that the length of two trains hooked together is the sum of their lengths. These are the equations of `++` and `length`, as they are in the library:

```text
[] ++ ys       = ys                    -- equation 1 of ++
(x : xs) ++ ys = x : (xs ++ ys)        -- equation 2 of ++

length []       = 0                    -- equation 1 of length
length (_ : xs) = 1 + length xs        -- equation 2 of length
```

:::{tip} Predict
On the left-hand side, is the whole train hooked together first and then counted? Or is it counted while it's being hooked together?
:::

```haskell
main :: IO ()
main = print (length ([1, 2] ++ [3]), length [1, 2] + length [3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-proving-2.json","config":{"etiqueta":"an example","idea":"On the left-hand side, ++ and length take turns: ++ hands over a car, length counts it.","titulo":"Three cars, in two ways","entera":true}}
```

On the left-hand side, `++` and `length` take turns: equation 2 of `++`, equation 2 of `length`, and then the same again… You're going to see that same back-and-forth in the proof.

### 4 · Induction: the dominoes

Now, for any `xs` and any `ys`. The two dominoes:

- **The case `[]`**: the equality holds when `xs` is the empty list.
- **The case `x : xs`**: if it holds for `xs`, it holds for `x : xs`. What you suppose, that it holds for `xs`, is called the **induction hypothesis**.

:::{tip} Predict
In the case `x : xs`, at what point will the hypothesis be used?
:::

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-proving-2.json","config":{"etiqueta":"induction","idea":"Two boards. The second one can use the hypothesis, the green box: it already holds for the rest of the train.","notas":{"8":"It's the only line that comes neither from an equation of the program nor from algebra."}}}
```

The hypothesis isn't cheating. It's the second domino: “if one falls, it knocks over the next one”. With the case `[]` and the case `x : xs`, the equality holds for `[]`, so it holds for a list with one car, so it holds for one with two… and so on, for any finite list.

Notice that the proof has the same shape as the function: one case for `[]` and another for `x : xs`. It's no coincidence. `length` and `++` are defined that way, **by recursion**, and that's why they're proved that way, **by induction**. They're the same idea seen from two sides: chapter 5 with the dolls, and this one with the dominoes.

### 5 · The promise from chapter 7

Chapter 7 left a question open: `map double (map (+ 1) receipt)` makes two trains, and `map (double . (+ 1)) receipt` makes one. Do they always give the same result?

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-proving-3.json","config":{"etiqueta":"map and map","idea":"Now f and g are letters too: it holds for any function, not just for double and (+ 1)."}}
```

Now it's settled: for any `f`, any `g` and any finite list. And with this, you've filled in what was still missing in chapter 9: the three ways of writing it are always equal.

### 6 · GHC takes your word for it

This equality isn't just a curiosity. If you compile with `ghc -O`, GHC looks in the program for the places where it says `map f (map g xs)` and replaces them with `map (f . g) xs`, which makes one train instead of two. It does it with a **rewrite rule**, which is written like this:

```text
{-# RULES
"map/map" forall f g xs. map f (map g xs) = map (f . g) xs
  #-}
```

It's the first example in the GHC guide. And anybody can write their own rules in their program. But GHC **doesn't check** whether a rule is true: it uses it and that's that. If somebody wrote the false rule from section 2, `rev (xs ++ ys) = rev xs ++ rev ys`, GHC would apply it without saying that it's false, and the program would give wrong results. That's why you have to prove rules before writing them.

::::{div}
:class: afondo
### 7 · What about lists that never end?

Induction reaches all **finite** lists: from `[]` you can get to any of them by hooking on cars, one by one. But you never get to `[1 ..]` that way. Do the equalities still hold?

Some of them do. With `map` and `map`, both sides give the same cars, even if the list never ends:

```haskell
double :: Int -> Int
double x = 2 * x

main :: IO ()
main = print (take 2 (map double (map (+ 1) [1 ..])), take 2 (map (double . (+ 1)) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-proving-3.json","config":{"etiqueta":"in depth","idea":"Both sides make the same cars, as take asks for them.","titulo":"The law, on an infinite train"}}
```

Others don't. `rev (rev xs) = xs` is true for any finite list: reversing twice leaves the train as it was. But `take 3 (rev (rev [1 ..]))` doesn't print anything, ever: to reverse a list you have to get to the end, and this one doesn't have one. With a limit of 500 MB, it ran out of memory in less than five seconds, without having printed even the square bracket. The right-hand side, `take 3 [1 ..]`, gives `[1,2,3]` right away.

That's why the proofs in this chapter say “for any **finite** list”. You can prove things about infinite lists too, but with other tools, which this book doesn't cover.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Replacing a call with its result | You always can | Only if the function doesn't do anything else | You always can |
| Who checks a proof | You, on paper | You, on paper | Lean, at compile time |
| `map f (map g xs) = map (f . g) xs` | A GHC rule, which GHC doesn't check | Python doesn't rewrite programs | The theorem `List.map_map`, from the library |
| What is proved about lists | The finite ones, by induction | — | All of them: in Lean, a `List` is always finite |

Checked with GHC 9.14.2 and Lean 4.36. Each line of the proofs in this chapter, and the answers to the exercises, have been checked by Lean, with the same equations written in Lean. In Lean, the library already has `List.length_append` and `List.reverse_append`, which are section 4 and exercise 8.
:::

## Connections

- **History.** The `map/map` rule appears in the paper in which Simon Peyton Jones, Andrew Tolmach and Tony Hoare presented GHC's rewrite rules, in 2001: [*Playing by the rules*](https://www.microsoft.com/en-us/research/publication/playing-by-the-rules-rewriting-as-a-practical-optimisation-technique-in-ghc/). Tony Hoare is the same person who invented the sorting algorithm *quicksort*.
- **Mathematics.** Induction on lists is the induction of the natural numbers, with cars instead of units: the base case is `[]` instead of 0, and the step is “one more car” instead of “one more”. And as in mathematics, an equality can be used in both directions: you've seen it in the lines marked “backward”.
- **Engineering.** You do the math for a bridge before you build it, and then you test it with trucks. Both things matter: the calculation says that it can take any load up to a limit, and the test finds what the calculation didn't take into account. It's the same with programs: proving and testing don't compete. You'll see how to test with thousands of cases generated at random in chapter 23.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/reescribir","texto":"Replacing one thing with another that is equal, with rw. There each step is checked by Lean; here you've done it on paper, and Lean has gone over it behind the scenes."},
{"libro":"python","ruta":"/chapters/testing-and-debugging","texto":"The bridge and the trucks: testing a program with specific cases, the other half of being sure."},
{"libro":"rust","ruta":"/capitulos/pruebas","texto":"“Check your division”, like in school: there you write tests that run every time you change the program."}
]}
```

## What is still missing

So far, all the data in this book has been numbers, letters, strings, lists and tuples. But look at this piece of data:

> A shape can be a circle, with its radius, or a rectangle, with its base and its height.

What type would you give it? A `Double` isn't enough: the rectangle needs two numbers. A tuple `(Double, Double)` won't do either: how would anybody know whether it's a rectangle, or a circle with a number left over? You need to be able to **invent a new type**, one that says “either this, or that”.

## Exercises

Prove each equality with a chain of lines, and write the reason next to each line. For the ones with lists, use induction.

1. **Four times.** `double (double x) = 4 * x`, for any number `x`.

2. **Doing nothing.** `map id xs = xs`. The function `id` leaves things as they are: `id x = x`.

3. **The same length.** `length (map f xs) = length xs`. Why does it make sense, looking at what `map` promises in chapter 7?

4. **Doubling the sum.** `sum (map double xs) = double (sum xs)`, with `sum [] = 0` and `sum (x : xs) = x + sum xs`. At the end you'll need a bit of algebra.

5. **Hooking on nothing.** `xs ++ [] = xs`. Careful: equation 1 of `++` says `[] ++ ys = ys`, with the empty list on the **left**. Here it's on the right.

6. **The parentheses.** `(xs ++ ys) ++ zs = xs ++ (ys ++ zs)`, by induction on `xs`.

::::{div}
:class: afondo
7. **Reversing doesn't change the length.** `length (rev xs) = length xs`. What's proved in section 4 will help you.

8. **The right rule.** `rev (xs ++ ys) = rev ys ++ rev xs`. You'll need exercises 5 and 6.
::::

## Answers

All these proofs have been checked by Lean, line by line.

1. Without induction, just with equations and algebra:

   ```text
     double (double x)
   = 2 * double x          { equation of double }
   = 2 * (2 * x)           { equation of double }
   = 4 * x                 { algebra }
   ```

2. Case `[]`: `map id [] = []`, by equation 1 of `map`. Case `x : xs`, with the hypothesis `map id xs = xs`:

   ```text
     map id (x : xs)
   = id x : map id xs     { equation 2 of map }
   = x : map id xs        { equation of id }
   = x : xs               { induction hypothesis }
   ```

3. Case `[]`: both sides give 0. Case `x : xs`, with the hypothesis `length (map f xs) = length xs`:

   ```text
     length (map f (x : xs))
   = length (f x : map f xs)      { equation 2 of map }
   = 1 + length (map f xs)        { equation 2 of length }
   = 1 + length xs                { induction hypothesis }
   = length (x : xs)              { equation 2 of length, backward }
   ```

   It makes sense: `map` promises one car for each car. And `length` doesn't look at what each one carries.

4. Case `[]`: `sum (map double [])` is `sum []`, which is 0; and `double (sum [])` is `double 0`, which is also 0. Case `x : xs`:

   ```text
     sum (map double (x : xs))
   = sum (double x : map double xs)     { equation 2 of map }
   = double x + sum (map double xs)     { equation 2 of sum }
   = double x + double (sum xs)         { induction hypothesis }
   = 2 * x + 2 * sum xs                 { equation of double, twice }
   = 2 * (x + sum xs)                   { algebra: distributive property }
   = double (sum (x : xs))              { equations of double and sum, backward }
   ```

5. You have to do it by induction, because no equation talks about `[]` on the right. Case `[]`: `[] ++ []` is `[]`, by equation 1. Case `x : xs`:

   ```text
     (x : xs) ++ []
   = x : (xs ++ [])        { equation 2 of ++ }
   = x : xs                { induction hypothesis }
   ```

6. Case `[]`: both sides are `ys ++ zs`, by equation 1 of `++`. Case `x : xs`:

   ```text
     ((x : xs) ++ ys) ++ zs
   = (x : (xs ++ ys)) ++ zs        { equation 2 of ++ }
   = x : ((xs ++ ys) ++ zs)        { equation 2 of ++ }
   = x : (xs ++ (ys ++ zs))        { induction hypothesis }
   = (x : xs) ++ (ys ++ zs)        { equation 2 of ++, backward }
   ```

   That's why Haskell lets you write `xs ++ ys ++ zs` without parentheses: it makes no difference where they go.

::::{div}
:class: afondo
7. Case `[]`: both sides are 0. Case `x : xs`:

   ```text
     length (rev (x : xs))
   = length (rev xs ++ [x])             { equation 2 of rev }
   = length (rev xs) + length [x]       { section 4 }
   = length xs + 1                      { induction hypothesis, and length [x] = 1 }
   = 1 + length xs                      { algebra }
   = length (x : xs)                    { equation 2 of length, backward }
   ```

8. Case `[]`:

   ```text
     rev ([] ++ ys)
   = rev ys                 { equation 1 of ++ }
   = rev ys ++ []           { exercise 5, backward }
   = rev ys ++ rev []       { equation 1 of rev, backward }
   ```

   Case `x : xs`:

   ```text
     rev ((x : xs) ++ ys)
   = rev (x : (xs ++ ys))               { equation 2 of ++ }
   = rev (xs ++ ys) ++ [x]              { equation 2 of rev }
   = (rev ys ++ rev xs) ++ [x]          { induction hypothesis }
   = rev ys ++ (rev xs ++ [x])          { exercise 6 }
   = rev ys ++ rev (x : xs)             { equation 2 of rev, backward }
   ```

   First in, last out: it's what the trace in section 2 showed.
::::
