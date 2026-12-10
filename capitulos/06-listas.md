---
title: Listas
subtitle: Un tren de vagones
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Un tren de mercancías es una fila de vagones. Cada vagón lleva su carga y está enganchado **al de detrás**. Nada más.

Hay tres cosas que se deducen de ahí, y verás que todo el capítulo sale de ellas:

- Para llegar al quinto vagón, hay que pasar por los cuatro primeros. No hay atajos.
- Enganchar un vagón **delante** es facilísimo: se acerca y se engancha. El resto del tren ni se entera.
- Enganchar uno **al final** es otra historia, si no se puede tocar el último.

## La pregunta

El tique de la compra dice 12, 7, 30 y 5 euros. Son números sin ningún orden, así que hay que guardarlos. ¿Cómo se abre una lista, como si fuera una muñeca rusa, para recorrerla con recursión?

## La idea

Una lista es **un primer elemento y el resto de la lista**. El resto, a su vez, es un elemento y otro resto. Y así hasta llegar a la lista vacía, que se escribe `[]`.

Es una muñeca rusa: dentro de cada lista hay una lista más pequeña. Y la maciza es `[]`.

:::{important} Dos formas de escribir lo mismo
`[12, 7, 30, 5]` es solo una forma cómoda de escribir `12 : 7 : 30 : 5 : []`. Los dos puntos, `:`, enganchan un elemento delante de una lista.
:::

## Construcción

### 1 · Vagones y enganches

Pregúntale a GHCi:

```text
ghci> 12 : 7 : 30 : 5 : []
[12,7,30,5]
ghci> :type [12, 7, 30, 5]
[12, 7, 30, 5] :: Num a => [a]
ghci> :type "hola"
"hola" :: String
```

El tipo de una lista va entre corchetes: `[Int]` es una lista de enteros, y `[Bool]`, una de verdaderos y falsos. Todos los vagones llevan **la misma clase de carga**. Por eso esto no compila:

```text
ghci> [1, "dos"]
error: [GHC-39999]
    • No instance for ‘Num String’ arising from the literal ‘1’
```

¿Y `String`? Ahora se puede contar el secreto: un texto es **una lista de letras**. `"hola"` es lo mismo que `['h', 'o', 'l', 'a']`, que es lo mismo que `'h' : 'o' : 'l' : 'a' : []`. Todo lo que aprendas aquí sirve también para los textos.

### 2 · Abrir la lista con un patrón

Para sumar el tique, se hace como con las muñecas: el caso pequeño es la lista vacía, que suma 0. Y si no está vacía, se abre en dos trozos: el primer elemento, `x`, y el resto, `xs`. Se lee «equis» y «equis-es», como si fuera un plural: muchas equis.

:::{tip} Predice
¿Qué forma tendrá la pizarra? ¿Te recuerda a algo?
:::

```haskell
total :: [Int] -> Int
total []       = 0
total (x : xs) = x + total xs

main :: IO ()
main = print (total [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-1.json","evaluador":{"decide":true},"config":{"etiqueta":"abrir","idea":"En cada paso se abre una muñeca: el primer vagón por un lado, el resto del tren por otro.","titulo":"El total del tique","entera":true}}
```

La montaña del capítulo anterior. Es la misma recursión, pero ahora la muñeca pequeña no es `n - 1`: es **el resto de la lista**.

El patrón `(x : xs)` es la forma exacta de una lista no vacía: algo enganchado delante de algo. Y `[]` es la forma de la vacía. No hay más formas, así que con estas dos ecuaciones están todos los casos.

### 3 · Fabricar otra lista

Ahora queremos el precio de dos unidades de cada cosa. El tique original no hay que tocarlo: se fabrica **otro**. Una lista vacía da una lista vacía; y si no, se dobla el primero y se engancha delante del resto, también doblado.

```haskell
dobla :: [Int] -> [Int]
dobla []       = []
dobla (x : xs) = 2 * x : dobla xs

tique :: [Int]
tique = [12, 7, 30]

doble :: [Int]
doble = dobla tique

main :: IO ()
main = do
  print doble
  print tique
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-2.json","evaluador":{"comparte":true},"config":{"etiqueta":"fabricar","idea":"Mira la memoria: los vagones de doble van saliendo uno a uno, y tique no cambia.","titulo":"Todo por dos"}}
```

`tique` sigue siendo `[12, 7, 30]` al final. Como en el capítulo 2, nada se cambia: se fabrica algo nuevo.

Fíjate también en el orden de la pizarra. El 24 está calculado antes de que se haya mirado el 7. La nueva lista se va construyendo **vagón a vagón, de delante atrás**.

### 4 · Enganchar delante, sin copiar

:::{tip} Predice
`nuevo` es el tique con un vagón más delante. ¿Cuántos vagones nuevos habrá que fabricar? ¿Y para `largo`, que lleva uno más detrás?
:::

```haskell
tique :: [Int]
tique = [7, 30]

nuevo :: [Int]
nuevo = 12 : tique

largo :: [Int]
largo = tique ++ [5]

main :: IO ()
main = do
  print nuevo
  print largo
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-3.json","evaluador":{"comparte":true},"config":{"etiqueta":"compartir","idea":"Fíjate en la memoria: nuevo no tiene sus propios vagones del 7 y del 30.","titulo":"Delante y detrás","notas":{"3":"Solo se ha fabricado <b>un vagón</b>, el del 12. Mira la memoria: el resto de <code>nuevo</code> son los vagones de <code>tique</code>.","9":"Mira la memoria: <code>largo</code> tiene sus propios vagones del 7 y del 30. Son <b>copias</b>."}}}
```

Para `nuevo` se fabrica **un solo vagón**, el 12, y se engancha delante del tren de `tique`. Los vagones del 7 y del 30 son los mismos para los dos nombres: están **compartidos**.

En otros lenguajes, esto sería peligroso. Si alguien cambiara el 7 de `tique`, también cambiaría, sin avisar, el de `nuevo`. Por eso en Rust cada dato tiene un dueño, y en Python hay que andar con cuidado. En Haskell nada cambia nunca, así que compartir es completamente seguro. Nadie tiene que ser el dueño de nada.

Con `largo` es al revés. `++` junta dos listas, y para enganchar algo **al final** de `tique` habría que cambiar su último vagón, que ahora termina en `[]`. Como no se puede, se **copian** los vagones del 7 y del 30, y la copia se engancha al 5. Por eso `++` cuesta tantos pasos como vagones tiene la lista de la izquierda.

### 5 · Lo que cuesta llegar

El tercer vagón de un tren se pide con `!!`, y se cuenta desde cero:

```haskell
main :: IO ()
main = print ([12, 7, 30, 5] !! 2)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-4.json","config":{"etiqueta":"recorrer","idea":"Para llegar al tercer vagón hay que pasar por los dos primeros.","titulo":"El tercer vagón"}}
```

En resumen, con una lista de mil elementos:

| Qué | Cuánto cuesta |
|---|---|
| Ver el primero, o enganchar uno delante | Un paso, como si tuviera dos |
| Ir al último, o contar con `length` | Mil pasos: hay que recorrerla entera |
| Juntar otra detrás, con `++` | Mil pasos: se copia la de la izquierda |

Por eso, en Haskell, las listas **se recorren de principio a fin**, con recursión, y casi nunca se pide un elemento por su posición. Si te ves escribiendo muchos `!!`, seguramente te conviene otra cosa. Las hay, y llegan en el capítulo 15.

### 6 · Los textos, letra a letra

Como un texto es una lista de letras, se abre con el mismo patrón. ¿Cuántas aes tiene una palabra?

```haskell
cuentaA :: String -> Int
cuentaA [] = 0
cuentaA (letra : resto)
  | letra == 'a' = 1 + cuentaA resto
  | otherwise    = cuentaA resto

main :: IO ()
main = print (cuentaA "casa")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-5.json","config":{"etiqueta":"textos","idea":"El texto se va acortando por delante, una letra en cada paso.","titulo":"Las aes de «casa»","entera":true}}
```

Los nombres del patrón no tienen por qué ser `x` y `xs`. `(letra : resto)` se entiende igual de bien, o mejor.

Fíjate en la última guarda. Cuando la letra no es una a, no se suma nada: se sigue contando en el resto. No todos los vagones tienen que aportar algo.

::::{div}
:class: afondo
### 7 · El tren sin vagones

¿Cuál es el primer elemento de una lista vacía? No hay ninguno. Una función que solo sabe abrir trenes con vagones se para cuando le llega uno vacío:

```haskell
primero :: [Int] -> Int
primero (x : _) = x

main :: IO ()
main = do
  print (primero [4, 5])
  print (primero [])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/06-listas-6.json","evaluador":{"decide":true},"config":{"etiqueta":"a fondo","idea":"Una sola ecuación, para trenes con al menos un vagón.","titulo":"El primero de nada"}}
```

En la biblioteca de Haskell, esta función existe, y se llama `head`. Pero GHC 9.14 avisa cada vez que la usas, aunque no le pidas avisos:

```text
warning: [GHC-63394] [-Wx-partial]
    In the use of ‘head’
    "This is a partial function, it throws an error on empty lists."
```

Una función **parcial** es la que no tiene respuesta para algunos datos. Es como el `clima` sin cubo del capítulo 4. Lo que recomienda GHC es usar patrones, como en este capítulo, para que no se te olvide nunca el caso del tren vacío. En el capítulo 12 aprenderás a dar una respuesta incluso cuando no la hay.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Qué es una lista | Un tren: un elemento y el resto | Una fila de casillas, una al lado de otra | Un tren, como en Haskell |
| Enganchar delante | `12 : tique` | `[12] + tique` copia todo | `12 :: tique` |
| Ir a la casilla 1000 | Mil pasos | Un paso | Mil pasos |
| Añadir al final | `tique ++ [5]`, copia | `tique.append(5)`, cambia la lista | `tique ++ [5]`, copia |
| Dos nombres, una lista | Seguro: nada cambia | Si cambias una, cambia la otra | Seguro: nada cambia |
| Tipos mezclados | No compila | `[1, "dos"]` vale | No compila |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, tras `nuevo = tique` y `nuevo.append(5)`, también `tique` acaba con el 5. Son dos nombres para la misma fila de casillas, que **sí** cambia.
:::

## Conexiones

- **Historia.** Las listas hechas de vagones son de los años 50. John McCarthy empezó a desarrollar Lisp en 1958, en el MIT, y lo publicó en 1960. La pieza para enganchar se llamaba `cons`, y es nuestro `:`. Contaba [en sus recuerdos](https://www-formal.stanford.edu/jmc/history/lisp/node3.html) que las operaciones para leer una lista no copiaban los vagones, así que las listas acababan compartiendo trozos. Es lo que hemos visto en el apartado 4.
- **Matemáticas.** Una lista se define **por inducción**: la vacía es una lista, y si `xs` es una lista, `x : xs` también lo es. Y como se define por inducción, se recorre por recursión. La definición de los números naturales tiene la misma forma: el 0, y el siguiente de un natural.
- **Biología.** El ADN se lee igual que una lista: una base detrás de otra, desde un extremo, sin saltar. Para llegar a un gen, la maquinaria de la célula recorre la cadena.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/propiedad","texto":"Allí cada dato tiene un solo dueño, porque los datos pueden cambiar. Aquí, como no cambian, se comparten sin miedo."},
{"libro":"c","ruta":"/capitulos/listas","texto":"El mismo tren, con los enganches a la vista: punteros, `malloc` y la obligación de desengancharlo todo al terminar."},
{"libro":"python","ruta":"/capitulos/recorrer-listas","texto":"Allí una lista es una fila de casillas: se llega a cualquiera de un salto, y se puede cambiar."}
]}
```

## La grieta

Mira estas tres funciones:

```text
dobla []       = []
dobla (x : xs) = 2 * x : dobla xs

masIva []       = []
masIva (x : xs) = x * 1.21 : masIva xs

grita []       = []
grita (x : xs) = toUpper x : grita xs
```

Son **la misma función**, letra a letra. Solo cambia una cosa: lo que se le hace a cada vagón. Escribir tres veces lo mismo es aburrido y es la mejor manera de equivocarse. ¿Se podría escribir una sola vez, y decirle qué hay que hacer con cada vagón?

## Ejercicios

1. **Vagones.** Escribe con `:` las listas `[5, 10]` y `"sí"`. ¿Qué da `'a' : "mor"`? ¿Y `[] : []`?

2. **La longitud.** Escribe tu propia `longitud :: [Int] -> Int`, sin usar `length`. Con `[12, 7, 30, 5]` tiene que dar 4.

3. **¿Está dentro?** Escribe `esta :: Int -> [Int] -> Bool`, que diga si un número aparece en la lista. Con 30 y el tique, `True`; con 8, `False`.

4. **Sin ceros.** Escribe `sinCeros :: [Int] -> [Int]`, que quite los ceros de una lista. Con `[3, 0, 0, 5, 0]` tiene que dar `[3, 5]`.

5. **El más caro.** Escribe `maximo :: [Int] -> Int` para listas que tengan al menos un elemento. El caso pequeño es una lista de **un solo** elemento, que se escribe `[x]`. Te servirá `max`, que da el mayor de dos números.

6. **Al revés.** Escribe `alReves :: [Int] -> [Int]`, que dé la vuelta a una lista: con `[1, 2, 3]`, `[3, 2, 1]`. Una pista: el primero tiene que acabar el último, detrás del resto ya girado. ¿Qué tienes que usar para ponerlo detrás? ¿Cuánto cuesta?

::::{div}
:class: afondo
7. **Al revés, deprisa.** El `alReves` del ejercicio 6 hace unos 500 000 pasos con una lista de mil elementos. Escríbelo con un acumulador, como en el capítulo 5: una segunda lista en la que vas enganchando delante cada elemento que sacas. ¿Cuántos pasos hace ahora?

8. **El último.** Escribe `ultimo :: [Int] -> Int` para listas no vacías. ¿Por qué tiene que recorrer la lista entera, y `primero` no?
::::

## Solucionario

1. `5 : 10 : []` y `'s' : 'í' : []`. `'a' : "mor"` es `"amor"`: un texto es una lista de letras, y se le engancha una delante. `[] : []` es `[[]]`: una lista con un vagón, que lleva dentro una lista vacía.

2. Cada vagón cuenta uno, y lo que lleva da igual:

   ```text
   longitud :: [Int] -> Int
   longitud []       = 0
   longitud (_ : xs) = 1 + longitud xs
   ```

3. Si es el primero, ya está. Si no, se mira en el resto:

   ```text
   esta :: Int -> [Int] -> Bool
   esta _ []       = False
   esta n (x : xs)
     | n == x    = True
     | otherwise = esta n xs
   ```

   Fíjate en que, si lo encuentra pronto, ya no mira lo de detrás.

4. Como `cuentaA`: si es un cero, no se engancha.

   ```text
   sinCeros :: [Int] -> [Int]
   sinCeros []       = []
   sinCeros (x : xs)
     | x == 0    = sinCeros xs
     | otherwise = x : sinCeros xs
   ```

5. El patrón `[x]` es una lista de un solo elemento: `x : []`.

   ```text
   maximo :: [Int] -> Int
   maximo [x]      = x
   maximo (x : xs) = max x (maximo xs)
   ```

   GHC avisa con `-Wall` de que falta el caso `[]`. Y tiene razón: no hay máximo de una lista vacía.

6. Con `++`, el único modo de poner algo detrás:

   ```text
   alReves :: [Int] -> [Int]
   alReves []       = []
   alReves (x : xs) = alReves xs ++ [x]
   ```

   Cada `++` copia todo lo girado hasta entonces. Con mil elementos se copian 999 + 998 + … + 1 vagones: unos 500 000.

::::{div}
:class: afondo
7. El acumulador empieza vacío, y cada elemento se engancha delante, que solo cuesta un paso:

   ```text
   alReves :: [Int] -> [Int]
   alReves xs = gira [] xs

   gira :: [Int] -> [Int] -> [Int]
   gira hecho []       = hecho
   gira hecho (x : xs) = gira (x : hecho) xs
   ```

   Con mil elementos, mil pasos. El primero que sale es el primero que entra en la pila, y acaba el último: como al apilar platos.

8. Hay que llegar hasta el vagón que no tiene nada detrás:

   ```text
   ultimo :: [Int] -> Int
   ultimo [x]      = x
   ultimo (_ : xs) = ultimo xs
   ```

   `primero` solo mira el vagón que tiene delante. `ultimo` no sabe cuál es el último hasta llegar a él, porque cada vagón solo conoce el de detrás.
::::
