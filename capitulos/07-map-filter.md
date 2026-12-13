---
title: "Funciones que reciben funciones: map y filter"
subtitle: La cinta y la herramienta
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En una fábrica, las botellas pasan por una cinta, una detrás de otra. Encima de la cinta hay un brazo mecánico. El brazo no sabe nada de botellas: hace lo que diga **la herramienta que lleva puesta**. Hoy le pones una que cierra tapones, y cierra el tapón de cada botella. Mañana le pones otra que pega etiquetas, y etiqueta cada una.

La cinta y el brazo son siempre los mismos. Lo único que cambia es la herramienta, y se cambia en un momento.

Más adelante hay una compuerta que aparta las botellas mal llenadas. Pasa lo mismo: la compuerta no cambia, pero la regla para apartar sí.

## La pregunta

Al final del capítulo anterior quedaron tres funciones que eran **la misma**, letra a letra: `dobla`, `masIva` y `grita`. Recorrían la lista de la misma forma, y solo cambiaba lo que se le hacía a cada vagón.

¿Se puede escribir el recorrido **una sola vez**, y pasarle como un dato más lo que hay que hacer con cada vagón?

## La idea

Sí. En Haskell, una función es un dato como cualquier otro: se le puede dar a otra función.

`map` es la cinta con el brazo: recorre la lista y aplica la herramienta a cada vagón. `filter` es la cinta con la compuerta: recorre la lista y se queda con los vagones que cumplen la regla.

:::{important} Dos funciones que lo hacen casi todo
`map f xs` aplica `f` a cada elemento de `xs`. `filter p xs` se queda con los elementos de `xs` que cumplen `p`. En las dos, el primer dato es **una función**.
:::

## Construcción

### 1 · Lo que cambia, como un dato

Esta es `dobla`, del capítulo anterior:

```text
dobla []       = []
dobla (x : xs) = 2 * x : dobla xs
```

Lo que cambia de una función a otra es `2 * x`. Así que se saca fuera: la función recibe un dato más, `f`, que dice qué hacer con cada vagón. Y donde ponía `2 * x`, ahora pone `f x`.

:::{tip} Predice
`aplica doble [12, 7, 30, 5]`. ¿Cuántas veces se usará `doble`? ¿Cuándo, al principio o poco a poco?
:::

```haskell
doble :: Int -> Int
doble x = 2 * x

aplica :: (Int -> Int) -> [Int] -> [Int]
aplica _ []       = []
aplica f (x : xs) = f x : aplica f xs

main :: IO ()
main = print (aplica doble [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-1.json","config":{"etiqueta":"aplica","idea":"En cada vuelta, f vale doble. Y doble se usa vagón a vagón, cuando le llega el turno.","titulo":"El brazo con la herramienta doble","entera":true}}
```

En la primera ecuación, `f` no hace falta: a una lista vacía no hay nada que hacerle. Por eso pone `_`.

Fíjate en una cosa que **no** pasa. `aplica` recibe la lista `[12, 7, 30, 5]` y no la cambia: fabrica otra. En Rust, darle una lista a una función obliga a decidir si se le **presta** o se le **entrega**. Aquí no hace falta, porque nadie puede cambiar la lista que recibe.

### 2 · Ya existe, y se llama `map`

`aplica` es tan útil que ya viene con Haskell, y se llama `map`. Pregúntale a GHCi su tipo:

```text
ghci> :type map
map :: (a -> b) -> [a] -> [b]
```

Léelo por partes:

- `(a -> b)` es **la herramienta**: una función que convierte cosas de tipo `a` en cosas de tipo `b`.
- `[a]` es la lista que entra.
- `[b]` es la lista que sale.

Los paréntesis son importantes. Dicen que el primer dato es **una función entera**, de `a` a `b`. Sin ellos, el tipo diría otra cosa (en el capítulo 9 verás exactamente qué).

Y `a` y `b` pueden ser distintos. Con la herramienta `toUpper`, que pasa una letra a mayúscula, las letras entran y salen. Está en el módulo `Data.Char`, así que hay que pedirla con `import`:

```haskell
import Data.Char (toUpper)

grita :: String -> String
grita texto = map toUpper texto

main :: IO ()
main = putStrLn (grita "hola")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-2.json","evaluador":{"tipos":"grita"},"config":{"etiqueta":"tipos","idea":"Sigue el tipo de map: cuando recibe toUpper, a y b pasan a ser Char.","titulo":"Los tipos de grita"}}
```

Escribe `HOLA`. Fíjate en el tercer trozo: `map toUpper`, todavía sin la lista, ya tiene tipo, `String -> String`. Es una función que espera el texto. También esto lo verás en el capítulo 9.

### 3 · Funciones sin nombre

Para poner el IVA a cada precio, haría falta una función que multiplique por 1.21. Se puede definir con su nombre, como `doble`. Pero si solo se usa una vez, es más cómodo escribirla en el sitio, **sin nombre**:

```text
\p -> p * 1.21
```

Se lee «a cada `p`, le corresponde `p * 1.21`». La barra `\` recuerda a la letra griega lambda, λ, y por eso estas funciones se llaman **lambdas**.

:::{tip} Predice
En la pizarra, ¿qué pasa con la lambda cuando le llega un precio?
:::

```haskell
masIva :: [Double] -> [Double]
masIva precios = map (\p -> p * 1.21) precios

main :: IO ()
main = print (masIva [10, 4])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-3.json","config":{"etiqueta":"lambda","idea":"Cuando la lambda recibe un precio, el precio ocupa el sitio de p. Es lo mismo que con doble, pero sin nombre.","titulo":"El IVA, con una lambda","entera":true}}
```

Hay una forma aún más corta para los operadores: las **secciones**. Se escribe el operador con uno de sus dos datos, entre paréntesis, y el hueco es el que falta:

| Sección | Es lo mismo que | Con 20 da |
|---|---|---|
| `(* 2)` | `\x -> x * 2` | 40 |
| `(> 10)` | `\x -> x > 10` | `True` |
| `(10 >)` | `\x -> 10 > x` | `False` |
| `(/= 0)` | `\x -> x /= 0` | `True` |

Así, `masIva` se puede escribir `map (* 1.21) precios`.

### 4 · Qué vagones se quedan: `filter`

En el capítulo 6 había funciones que no transformaban vagones, sino que **elegían**: `sinCeros` quitaba los ceros. Se hace igual que con `aplica`: lo que cambia es la regla, y se saca fuera. La regla es una función que contesta `True` o `False`.

```haskell
quedan :: (Int -> Bool) -> [Int] -> [Int]
quedan _ [] = []
quedan p (x : xs)
  | p x       = x : quedan p xs
  | otherwise = quedan p xs

main :: IO ()
main = print (quedan (/= 0) [3, 0, 5, 0])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-4.json","evaluador":{"decide":true},"config":{"etiqueta":"filter","idea":"Mira la caja de preguntas: a cada vagón se le pregunta p x. Si dice que sí, se engancha; si dice que no, se salta.","titulo":"La compuerta: quitar los ceros","entera":true}}
```

También existe ya, y se llama `filter`:

```text
ghci> :type filter
filter :: (a -> Bool) -> [a] -> [a]
```

La regla es `(a -> Bool)`. Y la lista sale con el **mismo tipo** con el que entró: `filter` no cambia ningún vagón, solo deja pasar unos y otros no.

### 5 · Encadenar, y la pereza

Las dos se pueden combinar. Los precios de más de 10 euros, con el IVA puesto:

:::{tip} Predice
Primero hay que filtrar y después multiplicar. ¿Se filtrará toda la lista antes de empezar a multiplicar?
:::

```haskell
precios :: [Double]
precios = [12, 7, 30, 5]

caros :: [Double]
caros = map (* 1.21) (filter (> 10) precios)

main :: IO ()
main = print caros
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-5.json","evaluador":{"nombres":true},"config":{"etiqueta":"encadenar","idea":"Fíjate en cuándo se mira el 7. Ya se ha calculado el primer precio con IVA.","titulo":"Los caros, con IVA","entera":true,"notas":{"9":"El primer precio con IVA, 14.52, ya está hecho. Y el 7 aún no se había mirado.","10":"<code>7 > 10</code> es falso: el 7 no pasa la compuerta, y <code>filter</code> sigue buscando en el resto."}}}
```

No se filtra la lista entera primero. `map` pide **un** vagón a `filter`. `filter` busca el primero que cumpla la regla, el 12, y se lo da. `map` le pone el IVA. Y solo entonces se pide el siguiente.

Es la cinta de la fábrica: no se cierran todos los tapones y luego se ponen todas las etiquetas. Cada botella pasa por las dos máquinas, una detrás de otra.

### 6 · Por qué es mejor

Con `map` y `filter`, el programa dice **qué** se hace, y no **cómo** se recorre la lista:

- `map` promete que sale **un vagón por cada uno** que entra. No se pierde ninguno.
- `filter` promete que los vagones que salen son **algunos de los que entran**, sin tocar.

Quien lee `map` ya sabe todo eso sin mirar dentro. Y como el recorrido está escrito una sola vez, no hay sitio para equivocarse con el caso de la lista vacía.

::::{div}
:class: afondo
### 7 · Un tren sin final

¿Qué pasa si a `map` se le da una lista que no acaba nunca, como `[1 ..]`?

```haskell
main :: IO ()
main = print (take 2 (map (* 10) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/07-map-filter-6.json","config":{"etiqueta":"a fondo","idea":"map solo trabaja cuando take le pide un vagón. Con dos, se acabó.","titulo":"Dos vagones de un tren infinito","entera":true}}
```

Escribe `[10,20]` y termina. `map` no intenta recorrer el tren entero: cada vez que `take` pide un vagón, `map` fabrica **uno**. Cuando `take` ya tiene dos, no pide más, y el resto del tren no se fabrica nunca.

Con `filter` hay que tener más cuidado. `filter (< 5) [1 ..]` escribe `[1,2,3,4` y se queda ahí para siempre: no sabe que después del 4 no vendrá ningún número menor que 5, y sigue buscando. Lo verás en el ejercicio 8. Las listas sin final tienen su propio capítulo, el 17.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| A cada uno | `map doble tique` | `map(doble, tique)` | `tique.map doble` |
| Quedarse con algunos | `filter (> 10) tique` | `filter(lambda x: x > 10, tique)` | `tique.filter (· > 10)` |
| Función sin nombre | `\x -> 2 * x` | `lambda x: 2 * x` | `fun x => 2 * x` |
| Sección | `(* 2)` | No hay | `(· * 2)` |
| Qué da `map` | Una lista, que se fabrica a medida que se pide | Un iterador, que se gasta al recorrerlo | Una lista |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `m = map(doble, tique)` no es una lista: `list(m)` da `[24, 14, 60, 10]` la primera vez, y `[]` la segunda. Python también puede escribirlo todo junto, `[2 * x for x in tique if x > 10]`. Y Haskell igual: `[2 * x | x <- tique, x > 10]`. Las dos dan `[24, 60]`.
:::

## Conexiones

- **Historia.** En 2004, dos ingenieros de Google, Jeffrey Dean y Sanjay Ghemawat, publicaron [MapReduce](https://research.google/pubs/pub62/), una forma de repartir un cálculo enorme entre miles de ordenadores. Contaban que se habían inspirado en el `map` y el `reduce` de Lisp. Como cada vagón se transforma sin mirar a los demás, cada ordenador puede encargarse de un trozo del tren. El `reduce` es el capítulo que viene.
- **Matemáticas.** La imagen de un conjunto, f(A) = { f(x) : x ∈ A }, es un `map`. Y un conjunto definido por una propiedad, { x ∈ A : x > 10 }, es un `filter`. La forma `[2 * x | x <- tique, x > 10]` copia esa notación casi letra a letra.
- **Hojas de cálculo.** Escribir una fórmula en una casilla y arrastrarla hacia abajo es hacer un `map`: la misma cuenta para cada fila. Y el botón de filtrar de la hoja es un `filter`.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/closures","texto":"El vigilante de la feria, al que se le da la norma. Allí, además, hay que decir si la función toma prestado lo que usa o se lo queda."},
{"libro":"python","ruta":"/capitulos/funciones-valores","texto":"Dar un criterio para ordenar unas fichas: allí también una función viaja como un dato más."},
{"libro":"lean","ruta":"/capitulos/funciones","texto":"fun n => n * n es una lambda, como las nuestras. Allí, además de calcular con ella, se demuestran cosas sobre ella."},
{"libro":"cpp","ruta":"/capitulos/lambdas","texto":"La nota a lápiz en el margen del guion: allí una lambda tiene que decir qué se lleva de fuera, una copia o la variable misma."}
]}
```

## La grieta

`map` y `filter` devuelven listas. Pero mira estas funciones del capítulo 6:

```text
total []       = 0
total (x : xs) = x + total xs

longitud []       = 0
longitud (_ : xs) = 1 + longitud xs

todas []       = True
todas (x : xs) = x && todas xs
```

No sacan una lista: juntan todos los vagones en **un solo valor**. No son `map` ni `filter`. Y, sin embargo, otra vez son la misma función: algo para la lista vacía, y una forma de juntar un vagón con lo que da el resto. ¿Se podrían pasar esas dos cosas como datos?

## Ejercicios

1. **Predice.** ¿Qué dan `map (+ 1) [1, 2, 3]`, `filter even [1 .. 10]`, `map length ["sol", "luna"]` y `filter (/= ' ') "a b c"`? Compruébalo en GHCi.

2. **Con sección.** Escribe `masIva` con una sección, sin lambda.

3. **Sin ceros, en una línea.** Escribe `sinCeros :: [Int] -> [Int]` con `filter`. Con `[3, 0, 0, 5, 0]` tiene que dar `[3, 5]`.

4. **Las aes, otra vez.** Escribe `cuentaA :: String -> Int` con `filter` y `length`. Con `"casa"` tiene que dar 2.

5. **Restar uno.** `map (- 1) [1, 2, 3]` no compila. ¿Qué es `(- 1)`? Arréglalo de dos maneras: con una lambda, y con la función `subtract`.

6. **Los que no.** Escribe `quitan :: (a -> Bool) -> [a] -> [a]`, que se quede justo con los que **no** cumplen la regla. Usa `filter`, una lambda y `not`. Con `even` y `[1 .. 6]`, `[1, 3, 5]`.

::::{div}
:class: afondo
7. **Una pasada o dos.** ¿Dan lo mismo `map doble (map (+ 1) tique)` y `map (\x -> doble (x + 1)) tique`? ¿Cuántos vagones se fabrican en cada caso?

8. **Hasta que no.** Escribe `mientras :: (a -> Bool) -> [a] -> [a]`, que se quede con los primeros elementos mientras cumplan la regla, y pare en el primero que no la cumpla. Prueba `mientras (< 5) [1 ..]` y `filter (< 5) [1 ..]`. ¿Por qué una termina y la otra no?
::::

## Solucionario

1. `[2,3,4]`, `[2,4,6,8,10]`, `[3,4]` y `"abc"`. El tercero cambia de tipo: entran textos y salen números. El cuarto quita los espacios: un texto es una lista de letras.

2. La sección `(* 1.21)` es la lambda `\p -> p * 1.21`:

   ```text
   masIva :: [Double] -> [Double]
   masIva precios = map (* 1.21) precios
   ```

3. Se quedan los que son distintos de cero:

   ```text
   sinCeros :: [Int] -> [Int]
   sinCeros xs = filter (/= 0) xs
   ```

4. Primero se apartan las aes, y luego se cuentan:

   ```text
   cuentaA :: String -> Int
   cuentaA texto = length (filter (== 'a') texto)
   ```

5. `(- 1)` no es una sección: es el número −1. Haskell no puede tratar un número como una función, y GHC lo dice con un error largo. Las dos maneras:

   ```text
   map (\x -> x - 1) [1, 2, 3]
   map (subtract 1) [1, 2, 3]
   ```

   Las dos dan `[0,1,2]`. Es el único operador con esta trampa, porque `-` también sirve para escribir números negativos.

6. La lambda le da la vuelta a la respuesta de `p`:

   ```text
   quitan :: (a -> Bool) -> [a] -> [a]
   quitan p xs = filter (\x -> not (p x)) xs
   ```

::::{div}
:class: afondo
7. Dan lo mismo: `[26,16,62,12]`. Pero el primero fabrica dos trenes, uno con `x + 1` y otro con el doble: ocho vagones. El segundo hace las dos cosas en cada vagón y fabrica solo cuatro. Que `map f (map g xs)` y `map (\x -> f (g x)) xs` son iguales siempre se puede **demostrar**. Lo harás en el capítulo 10.

8. Como `quedan`, pero cuando un vagón no cumple la regla, se acaba:

   ```text
   mientras :: (a -> Bool) -> [a] -> [a]
   mientras _ [] = []
   mientras p (x : xs)
     | p x       = x : mientras p xs
     | otherwise = []
   ```

   `mientras (< 5) [1 ..]` da `[1,2,3,4]`, porque al llegar al 5 deja de mirar. `filter (< 5) [1 ..]` escribe `[1,2,3,4` y sigue buscando para siempre: no sabe que los números van creciendo. En la biblioteca, `mientras` se llama `takeWhile`.
::::
