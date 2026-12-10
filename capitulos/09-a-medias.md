---
title: Aplicar a medias y componer
subtitle: El impreso con huecos
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En la secretaría de un instituto hay un montón de impresos de matrícula. Cada uno tiene dos huecos: el nombre del alumno y el curso.

A principio de septiembre, la secretaria coge un taco de impresos y rellena en todos el mismo curso: «1.º de Bachillerato». Ya no son los impresos de antes. Son **otros impresos**, más cortos, que solo esperan un dato: el nombre. Se los da al tutor de primero, y él va poniendo un nombre en cada uno.

Rellenar un impreso a medias no es un error. Es una forma de preparar el trabajo para otro.

## La pregunta

Al final del capítulo anterior quedaron dos cosas raras. En `todas bs = foldr (&&) True bs`, la `bs` aparece a los dos lados del `=` sin hacer nada; y `foldr (&&) True`, sin la lista, ya tenía tipo. Y en `map (\x -> doble (x + 1)) tique`, la lambda solo dice «primero suma uno, después dobla».

¿Se le puede dar a una función **solo una parte** de sus datos? ¿Y se pueden enganchar dos funciones, una detrás de otra?

## La idea

En Haskell, **toda función recibe un solo dato**. Una función «de dos datos» es, en realidad, una función que recibe el primero y devuelve **otra función**, que espera el segundo. Es el impreso con huecos: cada dato que le das rellena un hueco, y lo que queda es otro impreso.

Y dos funciones se enganchan con un punto: `doble . (+ 1)` es «primero `(+ 1)`, después `doble`».

:::{important} Dos ideas para todo el capítulo
`suma :: Int -> Int -> Int` se lee `Int -> (Int -> Int)`: recibe un `Int` y devuelve una función de `Int` en `Int`. Por eso `suma 10` es una función. Y `(f . g) x` es `f (g x)`.
:::

## Construcción

### 1 · Una flecha por cada dato

En el capítulo 3 quedó una pregunta: ¿por qué el tipo de una función de dos datos tiene **dos flechas**, `Int -> Int -> Int`, y no algo como `(Int, Int) -> Int`? Ahora tiene respuesta.

Las flechas se agrupan por la derecha. `Int -> Int -> Int` quiere decir `Int -> (Int -> Int)`. La primera flecha dice: «dame un `Int` y te devuelvo una función». Y esa función es la que pide el segundo `Int`.

:::{tip} Predice
`masDiez = suma 10`. ¿De qué tipo es `masDiez`? ¿Qué le falta?
:::

```haskell
suma :: Int -> Int -> Int
suma x y = x + y

masDiez :: Int -> Int
masDiez = suma 10

main :: IO ()
main = print (masDiez 5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-1.json","evaluador":{"tipos":"masDiez"},"config":{"etiqueta":"tipos","idea":"Mira cómo desaparece la primera flecha cuando suma recibe el 10.","titulo":"El impreso con un hueco relleno"}}
```

`suma` es de tipo `Int -> Int -> Int`. Le das un `Int`, el 10, y se come la primera flecha: queda `Int -> Int`. Eso es `masDiez`: una función que espera **un** número. Escribe 15.

A esto se le llama **aplicar a medias**, o aplicación parcial. No hace falta escribir nada especial: si a una función le das menos datos de los que pide, lo que te devuelve es una función que espera el resto.

:::{note} Una función no se puede escribir
`print (suma 10)` no compila: GHC dice *No instance for ‘Show (Int -> Int)’* (GHC-39999). `print` sabe escribir números y textos, pero no funciones. Lo que sí se puede hacer con `suma 10` es dárselo a alguien que espere una función.
:::

### 2 · A medias, dentro de un `map`

¿Quién espera una función? `map`, por ejemplo. Así se le suma 10 a cada vagón, sin lambda:

```haskell
suma :: Int -> Int -> Int
suma x y = x + y

main :: IO ()
main = print (map (suma 10) [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-2.json","config":{"etiqueta":"en un map","idea":"suma 10 viaja entera hasta cada vagón. Allí recibe el dato que le faltaba.","titulo":"Sumar 10 a cada uno","entera":true}}
```

`map` va dándole un vagón cada vez a `suma 10`. Cuando `suma 10` recibe el 1, ya tiene sus dos datos, y se usa la ecuación: `10 + 1`.

Las secciones del capítulo 7 eran justo esto. Un operador es una función de dos datos, y `(* 2)` es el operador `*` con un hueco relleno. Si escribes el operador entre paréntesis, `(*)`, lo usas como una función cualquiera: `(*) 3 4` es 12, y `(*) 3` es la función que multiplica por 3.

### 3 · Sin repetir el último dato

Si `foldr (&&) True` ya es una función de `[Bool]` en `Bool`, ¿para qué escribir la lista a los dos lados?

```haskell
todas :: [Bool] -> Bool
todas = foldr (&&) True

main :: IO ()
main = print (todas [True, False])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-3.json","config":{"etiqueta":"sin el dato","idea":"todas es un nombre para foldr (&&) True. Se cambia el nombre por lo que es, y la lista llega después.","titulo":"todas, sin bs"}}
```

`todas` ya no es una ecuación con un dato. Es un nombre, como `precio = 12` en el capítulo 2, y lo que nombra es una función. Igual que en matemáticas: puedes escribir f(x) = sen(x), o decir que f = sen, sin hablar de ninguna x.

Esta forma de escribir se llama **sin puntos**. Los «puntos» son los datos, como los puntos de una gráfica, no el `.` que verás enseguida. Con una función corta queda muy limpia. Con una larga, es fácil que nadie entienda qué recibe: úsala con moderación.

### 4 · Los paréntesis del tipo de `map`

En el capítulo 7 quedó otra pregunta: ¿qué diría el tipo de `map` sin sus paréntesis?

```text
map :: (a -> b) -> [a] -> [b]     -- con paréntesis
       a -> b -> [a] -> [b]       -- sin ellos
```

Sin paréntesis serían **tres** datos: una cosa de tipo `a`, otra de tipo `b` y una lista. Con ellos son dos: **una función** y una lista. Los paréntesis agrupan las dos primeras piezas en una sola: la herramienta.

Y como las flechas se agrupan por la derecha, el tipo de `map` también se puede leer así:

```text
map :: (a -> b) -> ([a] -> [b])
```

`map` recibe una función de vagones y devuelve **una función de trenes**. Por eso `map toUpper` ya tenía tipo en el capítulo 7: es la función `String -> String` que pasa a mayúsculas un texto entero.

### 5 · Enganchar funciones: el punto

Para «primero suma uno, después dobla», hacía falta una lambda: `\x -> doble (x + 1)`. Haskell tiene una función para enganchar dos funciones, que se escribe con un punto:

```text
(f . g) x = f (g x)
```

Se lee «`f` después de `g`». Es la composición de las matemáticas, g ∘ f, con la misma trampa: **se aplica primero la de la derecha**.

:::{tip} Predice
`(doble . (+ 1)) 5`. ¿Da 12 o 11?
:::

```haskell
doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print ((doble . (+ 1)) 5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-4.json","config":{"etiqueta":"componer","idea":"El punto desaparece en un paso: queda doble ((+ 1) 5). Primero se calcula lo de dentro.","titulo":"Primero sumar, después doblar","entera":true}}
```

Da 12: primero `5 + 1`, que es 6, y después el doble. El tipo del punto dice exactamente cuándo se pueden enganchar dos funciones:

```text
(.) :: (b -> c) -> (a -> b) -> a -> c
```

`g` va de `a` a `b`, y `f` va de `b` a `c`. Lo que sale de `g` tiene que ser lo que entra en `f`, el mismo `b`. Como dos mangueras: solo se empalman si los extremos encajan.

### 6 · Componer dentro de un `map`

La función compuesta es una función como cualquier otra. Se le puede dar a `map`:

```haskell
doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print (map (doble . (+ 1)) [12, 7])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-5.json","config":{"etiqueta":"en un map","idea":"Un solo tren: cada vagón pasa por las dos funciones antes de que se mire el siguiente.","titulo":"Sumar y doblar, de una pasada","entera":true}}
```

Es el ejercicio 7 del capítulo 7. `map doble (map (+ 1) tique)` fabricaba dos trenes; `map (doble . (+ 1)) tique` fabrica uno. Que los dos dan siempre lo mismo se puede **demostrar**, y lo harás en el capítulo que viene.

### 7 · Dos herramientas más: `$` y `flip`

**`$`** no hace nada: `f $ x` es `f x`. Pero tiene la prioridad más baja de todas, y sirve para quitar paréntesis. Todo lo que hay a su derecha se calcula antes:

```text
print (map (doble . (+ 1)) [12, 7])
print $ map (doble . (+ 1)) [12, 7]
```

Las dos líneas son iguales. El `$` se lee como «de todo lo que viene».

**`flip`** da la vuelta a los dos datos de una función: `flip f x y = f y x`. Con él, `flip (-) 1` es «restar 1», el arreglo del ejercicio 5 del capítulo 7. Y `flip (:)` engancha un vagón **detrás** de los datos que lleva, que es justo lo que necesita `foldl`. Lo verás en el apartado 8.

::::{div}
:class: afondo
### 8 · Girar una lista sin escribir ningún dato

En el ejercicio 6 del capítulo 8 giraste una lista con `foldl` y una lambda, `\hecho x -> x : hecho`. Esa lambda es `(:)` con los datos al revés. Es decir, `flip (:)`:

```haskell
alReves :: [Int] -> [Int]
alReves = foldl (flip (:)) []

main :: IO ()
main = print (alReves [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/09-a-medias-6.json","config":{"etiqueta":"a fondo","idea":"La calculadora del capítulo 8 vuelve a apuntar sin hacer: los flip (:) se van anidando, y solo al final se enganchan los vagones.","titulo":"alReves, sin datos","entera":true}}
```

`alReves` no menciona ningún dato. Y sin embargo hace lo mismo que la versión con lambda, con la misma pereza de `foldl`: va apuntando `flip (:)` dentro de `flip (:)`, y solo al llegar al final de la lista engancha el 3, el 2 y el 1.

Las lambdas tampoco reciben dos datos. `\x y -> x + y` es una forma corta de escribir `\x -> \y -> x + y`: una lambda que devuelve otra lambda.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Aplicar a medias | `suma 10` | `partial(suma, 10)` | `suma 10` |
| Si faltan datos | Es una función | `suma(10)` da un error | Es una función |
| El tipo de `suma 10` | `Int -> Int` | No se dice | `Nat → Nat` |
| Componer | `doble . (+ 1)` | No viene hecho | `doble ∘ (· + 1)` |
| `(doble . (+ 1)) 5` | 12 | `doble(5 + 1)`, 12 | 12 |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `partial` está en el módulo `functools`, y `suma(10)` da *TypeError: suma() missing 1 required positional argument: 'y'*. Lean hace como Haskell: toda función recibe un dato cada vez.
:::

## Conexiones

- **Historia.** El lenguaje se llama así por Haskell Curry, un lógico estadounidense, y la idea de este capítulo también lleva su nombre: en inglés, *currying*. Pero no fue el primero. Moses Schönfinkel publicó la idea en 1924, y Curry encontró su trabajo en 1927, según cuenta [esta biografía de la Universidad de St Andrews](https://mathshistory.st-andrews.ac.uk/SH/curry_sh.pdf). Hay quien dice, medio en broma, que debería llamarse *schönfinkeling*.
- **Matemáticas.** Una función de dos variables, de A × B en C, es lo mismo que una función de A en «las funciones de B en C». Si cuentas cuántas hay de cada clase con conjuntos finitos, sale la ley de los exponentes: C^(A·B) = (C^B)^A. Y la composición g ∘ f exige lo mismo que el tipo de `.`: la imagen de f tiene que caber en el dominio de g.
- **Unix.** En la terminal, `ls | sort | head` engancha tres programas: lo que escribe uno es lo que lee el siguiente. Son las tuberías, que Doug McIlroy propuso en los Laboratorios Bell y que [aparecieron en el manual de Unix en 1973](https://dspinellis.github.io/oral-history-of-unix/frs122/unixhist/tools.htm). Es el punto de Haskell, pero leído de izquierda a derecha.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/funciones","texto":"suma3 1 es una función que espera las otras dos: la misma aplicación parcial, en un lenguaje donde además se demuestra."},
{"libro":"python","ruta":"/capitulos/funciones-valores","texto":"«Funciones que fabrican funciones»: allí multiplicador(2) devuelve un doble escribiendo un cierre a mano. Aquí suma 10 lo hace sola."},
{"libro":"rust","ruta":"/capitulos/closures","texto":"Allí compone(f, g) se escribe con una closure, y se comprueba que componer no es conmutativo. Aquí ya viene hecho: el punto."}
]}
```

## La grieta

Ya tienes muchas formas de escribir lo mismo:

```text
map doble (map (+ 1) tique)
map (\x -> doble (x + 1)) tique
map (doble . (+ 1)) tique
```

Las tres dan `[26,16,62,12]` con el tique. Pero eso es con **un** tique. ¿Darán lo mismo con todas las listas posibles, y con todas las funciones? Probar ejemplos no basta: siempre puede haber uno que falle. ¿Se puede estar **seguro**, como se está seguro de que (a + b)² = a² + 2ab + b²?

## Ejercicios

1. **Predice.** ¿De qué tipo es cada expresión? `suma 3`, `map (suma 3)`, `(+) 1`, `filter even`, `doble . doble`. Compruébalo con `:type` en GHCi.

2. **Sin puntos.** Reescribe estas tres sin su último dato: `grita texto = map toUpper texto`, `total xs = foldr (+) 0 xs` y `sinCeros xs = filter (/= 0) xs`.

3. **Cuatro veces.** Escribe `cuadruple` con `.` y `doble`, sin escribir ningún dato. ¿Cuánto da con 5?

4. **El orden importa.** ¿Cuánto da `(doble . (+ 1)) 5`? ¿Y `((+ 1) . doble) 5`? ¿Es conmutativa la composición?

5. **Sin paréntesis.** Reescribe `print (length (filter even [1 .. 10]))` con `$`, sin ningún paréntesis.

6. **La pareja.** Escribe `primeroYSegundo :: Int -> Int -> (Int, Int)`, que meta sus dos datos en un par. ¿Qué da `map (primeroYSegundo 0) [1, 2]`? ¿Y `map (flip primeroYSegundo 0) [1, 2]`?

::::{div}
:class: afondo
7. **Tuplas o flechas.** Haskell trae dos funciones para pasar de un estilo a otro: `curry` y `uncurry`. Pregúntale a GHCi su tipo. ¿Qué da `uncurry (+) (3, 4)`? ¿Y `curry fst 1 2`?

8. **El tipo del punto.** Sin GHCi, ¿de qué tipo es `length . filter even`? ¿Y `show . length`? ¿Se puede escribir `length . show`? ¿Y `toUpper . length`? Comprueba tus respuestas con GHCi.
::::

## Solucionario

1. `suma 3 :: Int -> Int`. `map (suma 3) :: [Int] -> [Int]`. `(+) 1` es «sumar uno»; GHCi dice `Num a => a -> a`. `filter even` va de una lista de enteros a otra; GHCi dice `Integral a => [a] -> [a]`. `doble . doble :: Int -> Int`. En el capítulo 14 verás qué quieren decir `Num a =>` e `Integral a =>`.

2. Se quita el dato de los dos lados:

   ```text
   grita = map toUpper
   total = foldr (+) 0
   sinCeros = filter (/= 0)
   ```

   Las firmas no cambian: `grita` sigue siendo `String -> String`.

3. Dos veces el doble:

   ```text
   cuadruple :: Int -> Int
   cuadruple = doble . doble
   ```

   Con 5 da 20.

4. `(doble . (+ 1)) 5` es `doble 6`, 12. `((+ 1) . doble) 5` es `10 + 1`, 11. No es conmutativa: el orden en que enganchas las funciones cambia el resultado.

5. Cada `$` sustituye a un paréntesis que llegaba hasta el final:

   ```text
   print $ length $ filter even [1 .. 10]
   ```

   Escribe 5.

6. La función mete sus datos en un par:

   ```text
   primeroYSegundo :: Int -> Int -> (Int, Int)
   primeroYSegundo x y = (x, y)
   ```

   `map (primeroYSegundo 0) [1, 2]` da `[(0,1),(0,2)]`: el 0 rellena el primer hueco. `map (flip primeroYSegundo 0) [1, 2]` da `[(1,0),(2,0)]`: con `flip`, el 0 rellena el segundo.

::::{div}
:class: afondo
7. GHCi dice `curry :: ((a, b) -> c) -> a -> b -> c` y `uncurry :: (a -> b -> c) -> (a, b) -> c`. `uncurry (+) (3, 4)` es 7: `uncurry` convierte una función de dos datos en una que recibe un par. `curry fst 1 2` es 1: `fst` recibe un par, y `curry` la convierte en una función de dos datos.

8. `length . filter even` va de una lista de enteros a un `Int`: primero se filtra y después se cuenta. `show . length` va de una lista a un `String`. `length . show` también se puede: cuenta las cifras de un número, y con 2026 da 4. `toUpper . length` no compila: `length` da un `Int`, y `toUpper` espera un `Char`. Las mangueras no encajan, y GHC lo dice: *Couldn't match type ‘Int’ with ‘Char’*.
::::
