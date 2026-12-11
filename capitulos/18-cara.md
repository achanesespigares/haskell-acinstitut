---
title: "Cuando la pereza sale cara"
subtitle: Los platos del fregadero
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Después de comer quedan tres platos. «Ya los friego luego.» No pasa nada: caben en el fregadero, y lavarlos más tarde cuesta lo mismo que ahora.

El domingo vienen doce a comer. Tras el primer plato, el segundo, el postre y el café, el fregadero está lleno, la encimera también, y no queda sitio para preparar nada. Fregar al final cuesta lo mismo que fregar sobre la marcha, pero mientras tanto la cocina está ocupada.

Y hay una segunda forma de llenar la cocina: dejar la cazuela grande en la encimera, aunque ya esté limpia, «por si vuelve a hacer falta».

## La pregunta

El capítulo anterior terminó con `fibs` y `primos`, que guardan en la memoria todo lo que alguien ha pedido. Y el 16 dejó en el aire una columna entera de «lo que se pierde» con la pereza.

¿Cuándo sale cara? ¿Cómo se sabe dónde se está gastando la memoria? ¿Y cómo se arregla?

## La idea

:::{important} Una fuga de espacio
Un programa tiene una **fuga de espacio** (*space leak*) cuando ocupa mucha más memoria de la que haría falta. No es memoria perdida: el programa la suelta al final. Pero mientras tanto la ocupa. Con la pereza, pasa por dos razones:

- **platos sin fregar**: cuentas apuntadas que nadie abre a tiempo, cada vez más largas;
- **la cazuela en la encimera**: datos que ya se han usado, pero que alguien sigue sujetando porque los va a necesitar después.
:::

Las dos se miden igual. Todos los números de este capítulo salen de compilar con `-rtsopts` y ejecutar con `+RTS -s`, como en el capítulo 8: el programa, al terminar, dice la mayor cantidad de memoria que llegó a tener ocupada (`maximum residency`).

## Construcción

### 1 · Platos sin fregar

En el capítulo 5, el acumulador era la forma de no dejar trabajo pendiente para la vuelta. Y allí se avisó: en Haskell, la pereza lo estropea.

:::{tip} Predice
`acc` lleva la suma. ¿Qué número lleva después de dos vueltas?
:::

```haskell
suma :: Int -> [Int] -> Int
suma acc []       = acc
suma acc (x : xs) = suma (acc + x) xs

main :: IO ()
main = print (suma 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-cara-1.json","config":{"etiqueta":"sin fregar","idea":"Nadie mira acc hasta el final, así que la suma no se hace: se apunta.","titulo":"El acumulador que no acumula"}}
```

Ningún número. `acc` es `0 + 12`, luego `0 + 12 + 7`… Para elegir ecuación hay que mirar la lista, pero **nadie mira `acc`**, así que su caja no se abre nunca. Es el `foldl` del capítulo 8, escrito a mano.

Con diez millones de números, este programa llegó a ocupar **604 MB** y tardó 2,1 segundos.

### 2 · Un `!`

Basta con decir que `acc` se abra cada vez. Un `!` delante de un nombre, en un patrón, quiere decir: **antes de elegir esta ecuación, calcula esto por fuera**.

:::{tip} Predice
Solo cambian dos caracteres. ¿Qué lleva ahora `acc` en cada vuelta?
:::

```haskell
suma :: Int -> [Int] -> Int
suma !acc []       = acc
suma !acc (x : xs) = suma (acc + x) xs

main :: IO ()
main = print (suma 0 [12, 7, 30, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-cara-2.json","config":{"etiqueta":"con !","idea":"Antes de elegir ecuación, el ! obliga a hacer la suma que se trae.","titulo":"Fregar sobre la marcha","notas":{"3":"Es el <code>!</code> de <code>acc</code>: para elegir ecuación, primero hay que hacer la suma que se trae."}}}
```

Ahora `acc` es siempre un número: 12, 19, 49, 54. Con diez millones, **44 KB** y 0,13 segundos: catorce mil veces menos memoria y dieciséis veces más rápido.

El `!` es un `seq` escrito más corto. Esta versión hace lo mismo:

```text
suma acc (x : xs) = let acc' = acc + x in seq acc' (suma acc' xs)
```

Los patrones con `!` se llaman *bang patterns*. En GHC 9.14 funcionan sin más, porque vienen dentro de **GHC2021**, el conjunto de extensiones que GHC usa por defecto; en versiones antiguas había que pedirlos con `{-# LANGUAGE BangPatterns #-}` en la primera línea.

### 3 · La pareja, otra vez

El ejercicio 7 del capítulo 16 dejó una media con `foldl'` que llegaba a 840 MB. `foldl'` abre lo que lleva la calculadora, pero solo **por fuera**: ve una pareja y para.

:::{tip} Predice
`foldl'` hace `seq` en cada vuelta. ¿Se suman los números de dentro de la pareja?
:::

```haskell
import Data.List (foldl')

paso :: (Double, Double) -> Double -> (Double, Double)
paso (s, n) x = (s + x, n + 1)

dividir :: (Double, Double) -> Double
dividir (s, n) = s / n

media :: [Double] -> Double
media xs = dividir (foldl' paso (0, 0) xs)

main :: IO ()
main = print (media [4, 6, 8])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-cara-3.json","config":{"etiqueta":"pareja","idea":"seq abre la pareja, y dentro las cuentas siguen creciendo.","titulo":"Una pareja de platos sin fregar"}}
```

No. `seq` ve `(0 + 4, 0 + 1)`, que por fuera ya es una pareja, y da por bueno. Dentro, `0 + 4 + 6 + 8` y `0 + 1 + 1 + 1` crecen como antes.

Con un `!` en cada mitad del patrón, `paso` abre lo que trae antes de añadir nada:

```haskell
import Data.List (foldl')

paso :: (Double, Double) -> Double -> (Double, Double)
paso (!s, !n) x = (s + x, n + 1)

dividir :: (Double, Double) -> Double
dividir (s, n) = s / n

media :: [Double] -> Double
media xs = dividir (foldl' paso (0, 0) xs)

main :: IO ()
main = print (media [4, 6, 8])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/18-cara-4.json","config":{"etiqueta":"pareja con !","idea":"Cada vez que entra en paso, la pareja que trae se friega: nunca hay más de una cuenta pendiente.","titulo":"La pareja, fregada","notas":{"7":"Los <code>!</code> de <code>paso</code>: antes de añadir el 6, se hace la suma que traía la pareja."}}}
```

Nunca hay más de una cuenta pendiente en cada mitad. Con diez millones de números, **44 KB**.

### 4 · La cazuela en la encimera

Esta media parece la más natural:

```text
media :: [Double] -> Double
media xs = sum xs / fromIntegral (length xs)
```

No tiene acumuladores ni parejas, y aun así, con `[1 .. 1e7]`, llega a ocupar **257 MB**. ¿Dónde se van?

`sum` recorre la lista y la va fabricando, vagón a vagón. Normalmente, cada vagón que ya se ha sumado se podría tirar: nadie más lo necesita. Pero aquí sí: `length` va a recorrer **la misma lista** después. Así que la lista entera, diez millones de vagones, se queda en la memoria hasta que `length` termina. Es la cazuela limpia en la encimera, por si acaso.

El visualizador no puede enseñar esto: guarda siempre todo lo que se calcula, porque está para mirarlo. La medida sí lo enseña. Y el arreglo es recorrer la lista **una vez**, con la pareja fregada del apartado 3: **44 KB**.

### 5 · Contar con `Data.Map.Strict`

En el capítulo 15, al contar palabras, el mapa guardaba `("la", 1 + 1)` sin sumar. Con cuatro palabras, nada. Con un millón de palabras de diez distintas, cada clave acaba guardando una suma de cien mil unos apuntados: **44 MB**.

`Data.Map.Strict` tiene las mismas funciones, pero calcula cada valor (por fuera) antes de guardarlo. Solo cambia el `import`:

```text
import qualified Data.Map.Strict as Map
```

Con el mismo millón de palabras, **44 KB**. Para contar, es siempre la buena.

### 6 · ¿Y `-O`?

Todos los programas del libro se compilan sin optimizar. Con `ghc -O`, GHC hace un **análisis de estrictez**: busca las cuentas que se van a abrir seguro y las hace en el momento, sin apuntarlas. Medido, con diez millones de números o un millón de palabras:

| Programa | Sin `-O` | Con `-O` |
|---|---|---|
| `suma` sin `!` (apartado 1) | 604 MB | 44 KB |
| `suma` con `!` (apartado 2) | 44 KB | 44 KB |
| `sum xs / length xs` (apartado 4) | 257 MB | 235 MB |
| Una pasada con `!` | 44 KB | 44 KB |
| Contar con `Data.Map` | 44 MB | 25 MB |
| Contar con `Data.Map.Strict` | 44 KB | 44 KB |

`-O` arregla el primero: ve que la suma se va a necesitar al final y la hace en cada vuelta. Los otros dos, no. La lista del apartado 4 **hace falta** dos veces, y un análisis no puede cambiar eso. Y un mapa perezoso puede guardar cuentas que quizá nadie abra: GHC no puede saber que tú sí las vas a escribir.

Por eso es mejor dejarlo escrito: un `!`, una pasada, `Data.Map.Strict`. Así no depende de que el compilador lo adivine.

### 7 · Abrir del todo: `deepseq`

`seq` y `!` abren por fuera. A veces hace falta abrir **todo**: todos los vagones de una lista y todo lo que lleva cada uno. Para eso está el módulo `Control.DeepSeq`, que viene con GHC:

| | Abre | `[roto]` |
|---|---|---|
| `seq x y` | `x` por fuera | `seq [roto] 5` da `5` |
| `force x` | `x` entero | ``force [roto] `seq` 5`` se para |
| `f $!! x` | `x` entero, antes de pasárselo a `f` | |

Se usa poco, y con cuidado: abrir del todo una lista de diez millones obliga a tenerla entera en la memoria. Sirve, sobre todo, cuando hay que estar seguro de que algo está calculado **ahora**, y no cuando a alguien se le ocurra mirarlo: antes de medir cuánto tarda, o antes de cerrar un fichero del que se ha leído (capítulo 19).

::::{div}
:class: afondo
### 8 · Ver dónde se va la memoria

`+RTS -s` dice **cuánta** memoria. Para saber **en qué**, se puede pedir un perfil: `+RTS -hT` apunta, cada poco tiempo, cuánta memoria ocupa cada tipo de cosa, en un fichero `programa.hp`. No hace falta compilar de ninguna forma especial, solo con `-rtsopts`:

```text
ghc -rtsopts programa.hs
./programa +RTS -hT -i0.02
```

En el momento de más memoria, esto es lo que había:

| Programa | Lo que más ocupa |
|---|---|
| `sum xs / length xs` | `:` (60 %) y `D#` (40 %) |
| Contar con `Data.Map` | `THUNK` (más del 95 %) |

En el primero, la memoria son **vagones** (`:`) y **números con decimales** (`D#`): la lista entera, la cazuela. En el segundo, son **cajas cerradas** (`THUNK` es el nombre que usa GHC por dentro): los platos sin fregar. Cada fuga deja su huella, y el perfil la enseña. `hp2ps`, que viene con GHC, convierte el fichero en un dibujo.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Un acumulador que se apunta la suma | Pasa, si nadie lo abre | No pasa: cada suma se hace al momento | No pasa: cada suma se hace al momento |
| La media con la lista entera | 257 MB | 329 MB con una lista de diez millones | |
| La media en una pasada | 44 KB con `!` | Casi nada, con un bucle | |
| Recorrer dos veces | La lista se queda en la memoria | Un generador se gasta: `len(list(g))` después de `sum(g)` da 0 | |

Comprobado con GHC 9.14.2 y Python 3.13 (con `tracemalloc`). En Lean y en Python, los datos de una función se calculan antes de llamarla (capítulo 16), así que no se apuntan cuentas; pero una lista entera ocupa lo que ocupa en cualquier lenguaje.
:::

## Conexiones

- **Historia.** El nombre *space leak* ya está en el título de un artículo de Philip Wadler de 1987, *Fixing some space leaks with a garbage collector* (*Software: Practice and Experience*), que proponía arreglar algunas desde el recolector de basura. Neil Mitchell las explica con ejemplos parecidos a los de este capítulo, una suma y una media, en *Leaking Space* (*ACM Queue*, 2013), y las distingue de las fugas de memoria: allí la memoria no se suelta nunca; aquí se suelta, pero tarde.
- **El análisis de estrictez.** Lo que hace `-O` en el apartado 6 tiene una larga historia en GHC. El artículo de Simon Peyton Jones, Peter Sestoft y John Hughes sobre el analizador de GHC empieza diciendo que cualquier compilador decente de un lenguaje perezoso tiene que llevar uno.
- **El precio de la pereza.** En la Conexión del capítulo 16, la pereza era el pegamento de Hughes. Este capítulo es la factura: el pegamento sale gratis casi siempre, y cuando no, se ve con una medida y se arregla con un carácter.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/medir","texto":"«Normalmente, unos veinte minutos»: medir muchas veces antes de opinar. Y allí el compilador se salta el trabajo que nadie mira: una pereza que no pide nadie."},
{"libro":"julia","ruta":"/capitulos/rendimiento","texto":"@time dice cuánto tarda y cuánta memoria pide. Y la memoización guarda resultados para no recalcularlos, como fibs: a cambio de memoria."},
{"libro":"sql","ruta":"/capitulos/rendimiento","texto":"Con poca memoria (work_mem), PostgreSQL tiene que cambiar de plan: en una consulta, la memoria también cuenta."}
]}
```

## La grieta

Hasta aquí, todo lo que ha hecho el libro ha sido calcular: dar valores, abrir cajas cuando hacía falta, y al final, `print`. Pero `print` no es como las demás funciones. No da un valor: **hace algo**, escribe en la terminal. Y escribir tiene un orden que importa: no da igual qué línea sale primero.

Si Haskell abre las cajas cuando quiere, ¿cómo se asegura de que lo que se escribe, se lee o se guarda pasa en el orden que toca?

## Ejercicios

1. **Contar con prisa.** Escribe `cuenta :: Int -> [a] -> Int`, la longitud de una lista con un acumulador que no apunte cuentas. ¿Qué da `cuenta 0 "hola"`?

2. **¿Dónde va el `!`?** ¿Arregla la fuga del apartado 1 poner el `!` en el vagón, `suma acc (!x : xs) = suma (acc + x) xs`?

3. **Sin `!`.** Escribe la `suma` del apartado 2 con `seq` en lugar de `!`.

4. **Una pasada.** Escribe `minMax :: [Int] -> (Int, Int)`, el menor y el mayor de una lista que no está vacía, en una sola pasada y sin apuntar cuentas. ¿Qué da con `[3, 1, 4, 1, 5, 9, 2, 6]`?

5. **Perezoso o estricto.** ¿Qué da `Map.size (Map.fromList [("a", roto)])` con `Data.Map`? ¿Y con `Data.Map.Strict`?

6. **Hasta dónde abren.** ¿Cuáles se paran: `seq (Just roto) 5`, ``force (Just roto) `seq` 5``, ``force (3, [1, 2]) `seq` 5``?

::::{div}
:class: afondo
7. **La huella.** Si el perfil de un programa sale casi todo `THUNK`, ¿qué tipo de fuga es: platos sin fregar o la cazuela en la encimera? ¿Y si sale casi todo `:`?

8. **Lo que `-O` no arregla.** ¿Por qué `-O` arregla la `suma` del apartado 1 y no la media del apartado 4?
::::

## Solucionario

1. Con un `!` en el acumulador:

   ```text
   cuenta :: Int -> [a] -> Int
   cuenta !n []       = n
   cuenta !n (_ : xs) = cuenta (n + 1) xs
   ```

   `cuenta 0 "hola"` da `4`.

2. No. Los vagones ya están hechos, y lo que se apunta es `acc`. Medido con diez millones: los mismos 604 MB. El `!` tiene que ir donde se apunta la cuenta.

3. Con un `let` y un `seq`:

   ```text
   suma :: Int -> [Int] -> Int
   suma acc []       = acc
   suma acc (x : xs) = let acc' = acc + x in seq acc' (suma acc' xs)
   ```

4. Con `foldl'` y una pareja fregada:

   ```text
   minMax :: [Int] -> (Int, Int)
   minMax (x : xs) = foldl' paso (x, x) xs
     where
       paso (!a, !b) y = (min a y, max b y)
   ```

   Da `(1,9)`.

5. Con `Data.Map`, `1`: para contar las claves no hace falta abrir los valores. Con `Data.Map.Strict`, se para: `fromList` abre cada valor antes de guardarlo, y abre `roto`.

6. Solo la segunda. `seq (Just roto) 5` da `5`, porque solo mira el `Just`. ``force (Just roto)`` abre también lo de dentro, y se para. ``force (3, [1, 2])`` lo abre todo, pero todo se puede calcular: da `5`.

::::{div}
:class: afondo
7. `THUNK` son cajas cerradas: platos sin fregar, cuentas apuntadas (como el mapa perezoso). Casi todo `:` son vagones que alguien sujeta: la cazuela en la encimera (como la media en dos pasadas).

8. En la `suma`, el resultado necesita `acc` seguro, así que hacer la suma en cada vuelta da lo mismo y ocupa menos: GHC lo ve y lo hace. En la media, la lista hace falta dos veces, para `sum` y para `length`. Ningún análisis puede tirar lo que todavía se va a usar. Hay que cambiar el programa: una pasada.
::::
