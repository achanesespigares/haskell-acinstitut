---
title: "Plegar: foldr y foldl"
subtitle: Cerrar la caja
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Al acabar el día, en una tienda hay que cerrar la caja: sumar todos los tiques. Se puede hacer de dos maneras.

La primera, con la calculadora en la mano. Empiezas en 0 y vas tecleando cada tique según lo coges: 12, y llevas 12; 7, y llevas 19; 30, y llevas 49. En cada momento sabes cuánto llevas.

La segunda, por escrito. Pones todos los tiques en fila con un signo `+` entre cada dos, y al final haces la cuenta.

Las dos dan lo mismo, porque en una suma da igual por dónde empieces. Pero eso no pasa con todas las cuentas. Y una de las dos maneras puede ocupar mucho más papel que la otra.

## La pregunta

Al final del capítulo anterior quedaron tres funciones que no sacaban una lista, sino **un solo valor**: `total`, `longitud` y `todas`. Y otra vez eran la misma, con dos cosas distintas: el valor para la lista vacía, y la forma de juntar un vagón con lo que da el resto.

¿Se pueden pasar esas dos cosas como datos, igual que con `map` y `filter`?

## La idea

Sí, y la función se llama `foldr`, «plegar por la derecha». `foldr f z` **cambia cada enganche `:` por `f`, y el `[]` del final por `z`**. Después, se hace la cuenta.

`foldl` pliega por la izquierda: es la calculadora, que empieza en `z` y va juntando cada vagón con lo que lleva.

:::{important} Dos formas de plegar
`foldr (+) 0 [12, 7, 30, 5]` es `12 + (7 + (30 + (5 + 0)))`. `foldl (+) 0 [12, 7, 30, 5]` es `(((0 + 12) + 7) + 30) + 5`. Con la suma dan lo mismo; con otras cuentas, no.
:::

## Construcción

### 1 · Las dos cosas que cambian

Esta es `total`, del capítulo 6:

```text
total []       = 0
total (x : xs) = x + total xs
```

Lo que cambia de una función a otra es el `0` y el `+`. Se sacan fuera, como en el capítulo anterior: el valor para la lista vacía se llamará `z`, y la forma de juntar, `f`.

:::{tip} Predice
Antes de sumar nada, ¿cómo quedará la pizarra? ¿Te recuerda a la lista?
:::

```haskell
junta :: (Int -> Int -> Int) -> Int -> [Int] -> Int
junta _ z []       = z
junta f z (x : xs) = f x (junta f z xs)

main :: IO ()
main = print (junta (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-1.json","config":{"etiqueta":"junta","idea":"Mira el paso 6: es la lista, pero con un + donde había un enganche y un 0 donde estaba el final.","titulo":"Juntar los tiques","entera":true}}
```

Es la montaña del capítulo 5. Fíjate en el paso 6, justo antes de empezar a sumar: `12 + (7 + (30 + (5 + 0)))`. Ponlo debajo de la lista escrita con sus enganches:

```text
12 : (7 : (30 : (5 : [])))
12 + (7 + (30 + (5 + 0 )))
```

Es la misma forma. `junta (+) 0` ha cambiado cada `:` por un `+`, y el `[]` por un `0`. Nada más.

### 2 · Ya existe: `foldr`

`junta` ya viene con Haskell, y se llama `foldr`. Con ella, las tres funciones de la grieta caben en una línea cada una:

| Función | Con `foldr` | Cambia `:` por | Cambia `[]` por |
|---|---|---|---|
| `total` | `foldr (+) 0` | `+` | `0` |
| `todas` | `foldr (&&) True` | `&&` | `True` |
| `longitud` | `foldr (\_ n -> 1 + n) 0` | «uno más» | `0` |

Mira cómo encajan los tipos en la de `todas`:

```haskell
todas :: [Bool] -> Bool
todas bs = foldr (&&) True bs

main :: IO ()
main = print (todas [True, False, True])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-2.json","evaluador":{"tipos":"todas"},"config":{"etiqueta":"tipos","idea":"La función que junta recibe dos cosas: un vagón y lo que da el resto.","titulo":"Los tipos de todas"}}
```

El primer trozo es el tipo de `foldr` cuando todo son `Bool`. En general:

```text
foldr :: (a -> b -> b) -> b -> [a] -> b
```

La función que junta, `(a -> b -> b)`, recibe un vagón, de tipo `a`, y **lo que da el resto**, de tipo `b`. Y devuelve otra cosa de tipo `b`. El `b` del medio es el valor para la lista vacía.

:::{note} Si se lo preguntas a GHCi
`:type foldr` contesta `Foldable t => (a -> b -> b) -> b -> t a -> b`. La `t a` quiere decir que `foldr` sirve para más cosas que las listas. De momento, léela como `[a]`. En el capítulo 14 verás qué es `Foldable`.
:::

Hasta `map` y `filter` son pliegues. `map f` cambia cada enganche por «aplicar `f` al vagón y engancharlo», y deja el `[]` como estaba:

```text
map f xs = foldr (\x r -> f x : r) [] xs
```

`filter` lo harás tú en el ejercicio 5.

### 3 · Por la izquierda: la calculadora

`foldl` hace lo que la calculadora: empieza en `z` y junta cada vagón con lo que lleva, de izquierda a derecha.

```text
foldl f z []       = z
foldl f z (x : xs) = foldl f (f z x) xs
```

Es el acumulador del capítulo 5: `f z x` es lo que se lleva, y se le pasa a la siguiente vuelta.

:::{tip} Predice
Recuerda `sumaCon`, del capítulo 5. ¿Irá sumando la calculadora en cada paso?
:::

```haskell
main :: IO ()
main = print (foldl (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-3.json","config":{"etiqueta":"foldl","idea":"Lo que lleva la calculadora no se suma: se va apuntando, cada vez más largo.","titulo":"La calculadora que no calcula","entera":true}}
```

Ahí está otra vez la pereza. Nadie pide cuánto vale lo que se lleva hasta el final, así que no se suma: se **apunta**. `0 + 12`, luego `0 + 12 + 7`… Al llegar a la lista vacía, hay una cuenta tan larga como la lista entera, y solo entonces se hace.

Es como un cajero que, en lugar de teclear en la calculadora, va escribiendo los tiques en un papel. Con cuatro tiques no pasa nada. Con diez millones, el papel es enorme.

### 4 · Cuando el orden importa

Con la suma, `foldr` y `foldl` dan lo mismo: da igual agrupar `12 + (7 + 30)` que `(12 + 7) + 30`. Con la resta no da igual.

:::{tip} Predice
¿Cuánto da cada uno? Escribe las cuentas con paréntesis antes de mirar.
:::

```haskell
main :: IO ()
main = print (foldr (-) 0 [1, 2, 3], foldl (-) 0 [1, 2, 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-4.json","config":{"etiqueta":"el orden","idea":"Mira dónde quedan los paréntesis en cada uno.","titulo":"Restar por la derecha y por la izquierda","entera":true}}
```

`foldr` hace `1 - (2 - (3 - 0))`, que es 2. `foldl` hace `((0 - 1) - 2) - 3`, que es −6. La resta no es **asociativa**: dónde van los paréntesis cambia el resultado. Y tampoco es lo mismo empezar por el 0 de la derecha que por el de la izquierda.

### 5 · La calculadora que sí calcula: `foldl'`

Para que la calculadora sume en cada paso, hay que obligarla. Eso hace `seq`: `seq a b` vale lo mismo que `b`, pero antes de seguir **obliga a calcular `a`**.

`foldl'` (con una comilla, que se lee «foldl prima») es `foldl` con un `seq`. Está en el módulo `Data.List`:

```text
foldl' f z []       = z
foldl' f z (x : xs) = let z' = f z x in seq z' (foldl' f z' xs)
```

:::{tip} Predice
¿Qué le pasará ahora al número que lleva la calculadora?
:::

```haskell
import Data.List (foldl')

main :: IO ()
main = print (foldl' (+) 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-5.json","config":{"etiqueta":"foldl'","idea":"Ahora lo que se lleva es siempre un número: 12, 19, 49, 54.","titulo":"La calculadora que suma de verdad","entera":true}}
```

Ahora, en cada vuelta, lo que se lleva es un número, y no una cuenta pendiente.

¿Se nota? Con diez millones de números, compilado sin optimizar, como todos los programas de este libro, `foldl (+) 0` llegó a ocupar unos 600 MB de memoria. `foldl' (+) 0` no pasó de 44 KB: más de diez mil veces menos. Con `ghc -O`, GHC se da cuenta y arregla `foldl` él solo. Pero es mejor no depender de eso: `foldl'` deja escrito lo que quieres.

### 6 · ¿Cuál uso?

- **`foldr`**, cuando el resultado es una lista, o cuando la función que junta puede **parar pronto**, como `&&` (lo verás en el apartado 7).
- **`foldl'`**, para acumular un número o un valor pequeño: la calculadora.
- **`foldl`**, casi nunca: hace lo mismo que `foldl'`, pero con el papel enorme.

Y muchas funciones de la biblioteca ya son pliegues: `sum`, `product`, `and`, `or`, `length`, `maximum`. Cuando escribas una recursión con un caso para `[]` y otro para `x : xs`, pregúntate si no será un pliegue.

::::{div}
:class: afondo
### 7 · Plegar un tren sin final

`foldr` empieza por la derecha… y una lista infinita no tiene derecha. ¿Puede plegarse?

```haskell
todas :: [Bool] -> Bool
todas bs = foldr (&&) True bs

main :: IO ()
main = print (todas (map (< 3) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/08-plegar-6.json","config":{"etiqueta":"a fondo","idea":"Fíjate en el paso en que aparece False &&: el resto del tren ya no se mira.","titulo":"Todos menores que 3"}}
```

Escribe `False` y termina. «Empezar por la derecha» solo describe cómo quedan los paréntesis. En realidad, `foldr` empieza por **la izquierda**: `1 < 3 && (lo que da el resto)`. Y `&&` mira primero lo de su izquierda. Si es `True`, necesita el resto; si es `False`, ya sabe la respuesta y el resto no se calcula nunca. Es el patrón `False && _ = False` del capítulo 4.

Con `foldl` esto no funcionaría: tiene que llegar al final de la lista para devolver algo, y esta lista no tiene final.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Por la derecha | `foldr (+) 0 tique` | No viene hecho | `tique.foldr (· + ·) 0` |
| Por la izquierda | `foldl' (+) 0 tique` | `reduce(lambda acc, x: acc + x, tique, 0)` | `tique.foldl (· + ·) 0` |
| La suma | `sum tique` | `sum(tique)` | `tique.sum` |
| Restas: `[1, 2, 3]` desde 0 | 2 por la derecha, −6 por la izquierda | −6 | 2 y −6 |
| Lo que se lleva | Se apunta, salvo con `foldl'` | Se calcula en cada vuelta | Se calcula en cada vuelta |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `reduce` está en el módulo `functools`, y pliega por la izquierda. Un bucle `for` con `total = total + x` es lo mismo escrito a mano.
:::

## Conexiones

- **Historia.** En 1962, Kenneth Iverson publicó *A Programming Language*, el libro del que salió el lenguaje APL. Allí ya aparecía la **reducción**: `+/x` es la suma de los elementos de `x`, `×/x` es su producto. Lo cuenta él mismo [en este ensayo](https://www.jsoftware.com/papers/APLPersonalView1.htm). Es el *reduce* de MapReduce, del capítulo anterior.
- **Matemáticas.** Los sumatorios Σ y los productorios Π son pliegues, con el 0 y el 1 de valor inicial. Cuando la operación es asociativa y el valor inicial es neutro, como en la suma con el 0, `foldr` y `foldl` dan lo mismo. Y el método de Horner, para pasar de cifras a número, es un `foldl'`: lo harás en el ejercicio 8.
- **Una cuenta del banco.** El saldo es un pliegue por la izquierda de los movimientos, empezando por el saldo inicial. Cada movimiento se junta con lo que había. El banco, claro, usa la calculadora que sí calcula.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/closures","texto":"«La madre de todas»: allí sum, count, max, any y all son casos de fold, que pliega por la izquierda y calcula en cada paso."},
{"libro":"python","ruta":"/capitulos/recorrer-listas","texto":"El acumulador total = total + nota de un bucle for es un foldl escrito a mano, con la tabla de traza a la vista."},
{"libro":"lean","ruta":"/capitulos/induccion","texto":"Una demostración por inducción tiene un caso base y un paso, como foldr: un valor para [] y una forma de juntar."}
]}
```

## La grieta

En este capítulo y en el anterior has escrito cosas como estas:

```text
todas bs = foldr (&&) True bs
grita texto = map toUpper texto
map (\x -> doble (x + 1)) tique
```

En las dos primeras, el último dato aparece a los dos lados del `=`, sin hacer nada. Y en el visualizador de tipos, `foldr (&&) True` ya tenía tipo, `[Bool] -> Bool`, antes de recibir la lista. ¿Hace falta escribir `bs`? ¿Se puede dar a una función **solo una parte** de sus datos?

Y la lambda de la tercera línea solo dice «primero suma uno, después dobla». ¿Se pueden enganchar dos funciones, una detrás de otra, como se enganchan los vagones?

## Ejercicios

1. **Predice.** ¿Qué dan `foldr (+) 0 [1, 2, 3]`, `foldr (*) 1 [1 .. 5]`, `foldr (:) [] "hola"` y `foldr max 0 [3, 9, 2]`? Escribe primero la cuenta con sus paréntesis.

2. **La longitud.** Escribe `longitud :: [a] -> Int` con `foldr` y una lambda. La lambda recibe un vagón y lo que da el resto. ¿Qué hace con el vagón?

3. **Alguna.** Escribe `alguna :: [Bool] -> Bool`, que diga si hay al menos un `True`, con `foldr`. ¿Qué tiene que dar con la lista vacía?

4. **`map` a mano.** Escribe tu propia `aplica :: (a -> b) -> [a] -> [b]` con `foldr`, sin mirar el apartado 2.

5. **`filter` a mano.** Escribe `quedan :: (a -> Bool) -> [a] -> [a]` con `foldr`. La lambda decide si engancha el vagón o no. Te puede servir `if … then … else`.

6. **Al revés.** Escribe `alReves :: [a] -> [a]` con `foldl`. Es el acumulador del ejercicio 7 del capítulo 6: cada vagón se engancha **delante** de lo que se lleva.

::::{div}
:class: afondo
7. **El primero.** ¿Qué da `foldr (\x _ -> x) 0 [1 ..]`? ¿Y `foldl (\_ x -> x) 0 [1 ..]`? Explica por qué uno termina y el otro no.

8. **De cifras a número.** Escribe `numero :: [Int] -> Int`, que convierta `[2, 0, 2, 6]` en `2026`, con `foldl'`. Lo que se lleva se multiplica por 10 y se le suma la cifra nueva. ¿Por qué tiene que ser por la izquierda?
::::

## Solucionario

1. `1 + (2 + (3 + 0))` es 6. `1 * (2 * (3 * (4 * (5 * 1))))` es 120. `'h' : ('o' : ('l' : ('a' : [])))` es `"hola"`: cambiar cada enganche por otro enganche deja la lista igual. `max 3 (max 9 (max 2 0))` es 9.

2. El vagón no importa: cada uno suma uno.

   ```text
   longitud :: [a] -> Int
   longitud xs = foldr (\_ n -> 1 + n) 0 xs
   ```

3. Con la lista vacía, `False`: no hay ningún `True`.

   ```text
   alguna :: [Bool] -> Bool
   alguna bs = foldr (||) False bs
   ```

4. Cada enganche se cambia por «aplicar `f` y enganchar»:

   ```text
   aplica :: (a -> b) -> [a] -> [b]
   aplica f xs = foldr (\x r -> f x : r) [] xs
   ```

5. Si el vagón cumple la regla, se engancha. Si no, se deja solo lo que da el resto:

   ```text
   quedan :: (a -> Bool) -> [a] -> [a]
   quedan p xs = foldr (\x r -> if p x then x : r else r) [] xs
   ```

6. Lo que se lleva es la lista ya girada:

   ```text
   alReves :: [a] -> [a]
   alReves xs = foldl (\hecho x -> x : hecho) [] xs
   ```

   Con `[1, 2, 3]` da `[3,2,1]`. Fíjate en el orden de la lambda: en `foldl`, primero va lo que se lleva y después el vagón. En `foldr`, al revés.

::::{div}
:class: afondo
7. `foldr (\x _ -> x) 0 [1 ..]` da 1: la lambda no usa lo que da el resto, así que el resto no se calcula nunca. `foldl (\_ x -> x) 0 [1 ..]` no termina: `foldl` solo devuelve algo al llegar al final de la lista, y esta no tiene final. Mientras tanto, va apuntando lo que lleva: con un tope de 500 MB, se quedó sin memoria en menos de cinco segundos.

8. Es el método de Horner:

   ```text
   numero :: [Int] -> Int
   numero cs = foldl' (\n c -> 10 * n + c) 0 cs
   ```

   `((((0 * 10 + 2) * 10 + 0) * 10 + 2) * 10 + 6)` es 2026. Tiene que ser por la izquierda porque la primera cifra es la que más veces se multiplica por 10. Por la derecha, la que más se multiplicaría sería la última.
::::
