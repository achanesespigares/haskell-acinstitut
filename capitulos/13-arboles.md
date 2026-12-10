---
title: "Árboles"
subtitle: Los carteles de la autopista
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Sales de viaje por una autopista que se va abriendo en dos. En cada bifurcación hay un cartel: a la izquierda, unas ciudades; a la derecha, otras. Eliges un lado y te olvidas del otro para siempre.

No pasas por todas las ciudades del país para llegar a la tuya: pasas por unos pocos cruces. Y cuando se abre una salida nueva, no se rehace la red entera. Se construye el tramo nuevo y se cambian los carteles del camino que lleva hasta él. Todo lo demás sigue igual.

## La pregunta

El capítulo anterior terminó con un problema. `lookup` mira la agenda nombre a nombre: con mil nombres, buscar a alguien que no está cuesta mil preguntas. Un listín se abre por la mitad, pero el tren de vagones solo se recorre desde la locomotora.

¿Qué forma tienen que tener los datos para que cada pregunta descarte la mitad?

## La idea

La de la autopista: en cada nodo, un dato y **dos** caminos.

```text
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
```

:::{important} Un tren que se bifurca
Un `Arbol` es **o** `Vacio`, **o** un `Nodo` con un árbol a la izquierda, un dato en medio y otro árbol a la derecha. Es la `Lista` del capítulo 11, pero cada vagón tiene **dos** colas en lugar de una.
:::

Si además, en cada nodo, los menores van a la izquierda y los mayores a la derecha, el árbol es un **árbol de búsqueda**. Cada nodo es un cartel.

## Construcción

### 1 · Un vagón con dos colas

Así se escribe el árbol de los números de socio de un club, con el 40 arriba:

```text
              40
           /      \
         20        60
        /  \      /  \
      10    30  50    70
```

Al nodo de arriba se le llama **raíz**. Debajo de cada nodo cuelgan su rama izquierda y su rama derecha, y cada rama es otro árbol. Los árboles de la informática crecen hacia abajo.

:::{tip} Predice
`Nodo` es un constructor, como `Rectangulo`. ¿Cuántos datos pide? ¿De qué tipo es `Nodo Vacio 7 Vacio`?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

pequeno :: Arbol Int
pequeno = Nodo Vacio 7 Vacio

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-1.json","evaluador":{"tipos":"pequeno"},"config":{"etiqueta":"tipos","idea":"Nodo pide tres datos: un árbol, un número y otro árbol. Cada dato que recibe quita una flecha.","titulo":"Un árbol de un solo nodo"}}
```

`Nodo :: Arbol a -> a -> Arbol a -> Arbol a`. El tipo `Arbol a` sale **dentro** de su propia definición, dos veces: un árbol está hecho de árboles más pequeños. Es la definición inductiva del capítulo 6, con dos colas.

### 2 · Recorrer las dos ramas

Para contar los nodos, se cuentan los de la izquierda, los de la derecha y uno más, el de en medio. Son **dos** llamadas recursivas, no una.

:::{tip} Predice
Mira el árbol de llamadas. ¿Qué forma tiene?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

tamano :: Arbol a -> Int
tamano Vacio        = 0
tamano (Nodo i _ d) = tamano i + 1 + tamano d

main :: IO ()
main = print (tamano (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-2.json","evaluador":{"arbol":"tamano"},"config":{"etiqueta":"dos ramas","idea":"Cada llamada abre dos más: el árbol de llamadas tiene la misma forma que el árbol de datos.","titulo":"Contar los nodos"}}
```

El árbol de llamadas **es** el árbol de datos. En el capítulo 5, `fib` también abría dos llamadas, y por eso repetía trabajo. Aquí no se repite nada: cada llamada mira una rama distinta.

### 3 · En orden

Si se escribe primero la rama izquierda, luego el dato y luego la derecha, ¿qué sale?

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

enOrden :: Arbol a -> [a]
enOrden Vacio        = []
enOrden (Nodo i x d) = enOrden i ++ [x] ++ enOrden d

main :: IO ()
main = print (enOrden (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-3.json","config":{"etiqueta":"en orden","idea":"Primero todo lo de la izquierda, que es menor; luego el 20; luego lo de la derecha.","titulo":"De árbol a lista"}}
```

`[10,20,30]`: **ordenada**. En un árbol de búsqueda, todo lo de la izquierda es menor y todo lo de la derecha es mayor. Si se lee en ese orden, sale la lista ordenada, sin haber ordenado nada.

### 4 · Buscar descartando la mitad

Ahora, el cartel. Para saber si el 50 es socio, se pregunta en la raíz: ¿es menor o mayor que 40? Mayor: toda la rama izquierda queda descartada, sin mirarla.

:::{tip} Predice
¿Por qué nodos pasa la búsqueda del 50? ¿Cuántos se quedan sin mirar?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

socios :: Arbol Int
socios = Nodo (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio))
              40
              (Nodo (Nodo Vacio 50 Vacio) 60 (Nodo Vacio 70 Vacio))

esta :: Int -> Arbol Int -> Bool
esta _ Vacio = False
esta x (Nodo i y d)
  | x < y     = esta x i
  | x > y     = esta x d
  | otherwise = True

main :: IO ()
main = print (esta 50 socios)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-4.json","evaluador":{"decide":true},"config":{"etiqueta":"buscar","idea":"Cada guarda es un cartel: menor, a la izquierda; mayor, a la derecha. Tres nodos mirados de siete.","titulo":"¿Es socio el 50?"}}
```

40, 60 y 50: tres nodos de siete. Los otros cuatro ni se tocan. Con una lista de siete números, el 50 habría estado en el quinto vagón.

La diferencia crece deprisa. Un árbol con todos sus niveles llenos dobla los nodos en cada nivel: 1, 3, 7, 15… Con 20 niveles caben más de un millón de números, y cualquier búsqueda hace, como mucho, **20 preguntas**. En una lista de un millón, buscar uno que no está son un millón.

### 5 · Insertar sin tocar nada

Para meter el 25 en un árbol, se busca dónde iría y, al llegar a un `Vacio`, se pone un nodo nuevo. Pero en Haskell nada cambia. ¿Qué pasa entonces con el árbol de antes?

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
  deriving Show

inserta :: Int -> Arbol Int -> Arbol Int
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

viejo :: Arbol Int
viejo = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

nuevo :: Arbol Int
nuevo = inserta 25 viejo

main :: IO ()
main = do
  print nuevo
  print viejo
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-5.json","evaluador":{"comparte":true},"config":{"etiqueta":"insertar","idea":"Mira la memoria: nuevo no copia la rama del 10, la comparte con viejo. Solo se fabrican los nodos del camino.","titulo":"Meter el 25"}}
```

Lee la ecuación de en medio: `Nodo (inserta x i) y d`. Fabrica un nodo nuevo, con la misma `y` y **la misma** `d`, sin copiarla. Solo se rehacen los nodos del camino que lleva al 25, el 20 y el 30. La rama del 10 la comparten los dos árboles, como los vagones de `12 : tique` en el capítulo 6.

Por eso `viejo` sigue intacto, y se puede seguir usando. Es la autopista: la salida nueva solo cambia los carteles de su camino.

### 6 · El árbol torcido

¿Y si los socios llegan en orden: 1, 2, 3, 4? El 1 va arriba. El 2 es mayor: a la derecha. El 3, mayor que 1 y que 2: a la derecha de la derecha. Cada uno cuelga del anterior.

:::{tip} Predice
Busca el 4 en este árbol. ¿Cuántas preguntas?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

torcido :: Arbol Int
torcido = Nodo Vacio 1 (Nodo Vacio 2 (Nodo Vacio 3 (Nodo Vacio 4 Vacio)))

esta :: Int -> Arbol Int -> Bool
esta _ Vacio = False
esta x (Nodo i y d)
  | x < y     = esta x i
  | x > y     = esta x d
  | otherwise = True

main :: IO ()
main = print (esta 4 torcido)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/13-arboles-6.json","evaluador":{"decide":true},"config":{"etiqueta":"torcido","idea":"Siempre a la derecha: cada pregunta descarta una rama vacía. Es una lista con otro nombre.","titulo":"Buscar en un árbol torcido"}}
```

Cuatro preguntas para cuatro números: lo mismo que en una lista. El árbol es correcto, pero está **torcido**: todas las ramas izquierdas están vacías, y cada pregunta descarta… nada.

Lo que cuenta es la **altura**, el número de nodos del camino más largo de la raíz hacia abajo. Un árbol bien repartido con un millón de números tiene altura 20; uno torcido, un millón. Y los datos que llegan ordenados son muy normales: socios que se apuntan por orden, fechas, números de pedido.

::::{div}
:class: afondo
### 7 · Equilibrar

Si los datos ya vienen ordenados en una lista, se puede construir el árbol bueno a propósito: la raíz, el de en medio; a la izquierda, el árbol de la primera mitad; a la derecha, el de la segunda.

```text
equilibrado :: [a] -> Arbol a
equilibrado [] = Vacio
equilibrado xs = Nodo (equilibrado (take m xs)) (xs !! m) (equilibrado (drop (m + 1) xs))
  where
    m = length xs `div` 2
```

Con `[1 .. 1000000]` sale un árbol de altura 20, medido con GHC. Metidos uno a uno con `inserta`, en orden, salen torcidos: con diez mil números, la altura es diez mil. Con un millón ni se puede medir con calma, porque cada `inserta` recorre el árbol entero.

Pero los datos casi nunca llegan todos de golpe: llegan de uno en uno, mientras el programa ya está buscando. Para eso hay árboles que **se reequilibran solos** al insertar: cuando una rama crece demasiado, giran unos pocos nodos del camino para enderezarla. Son los que usa la biblioteca de Haskell en `Map` y `Set`, en el capítulo 15.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| El tipo | `data Arbol a = Vacio \| Nodo (Arbol a) a (Arbol a)` | Una clase `Nodo` con `izq`, `valor` y `der`; el vacío es `None` | `inductive Arbol (α : Type)` con `vacio` y `nodo` |
| Insertar el 25 | Un árbol nuevo; `viejo` sigue igual | Lo más natural es cambiar el nodo: `nodo.der = …`, y `viejo` también lleva el 25 | Un árbol nuevo, como en Haskell |
| `enOrden` tras insertar | `[10,20,30]` el viejo, `[10,20,25,30]` el nuevo | `[10, 20, 25, 30]` los dos: son el mismo objeto | `[10, 20, 30]` y `[10, 20, 25, 30]` |
| Ya hecho, equilibrado | `Data.Map`, `Data.Set` (capítulo 15) | No hay árbol en la biblioteca: `bisect` sobre una lista ordenada | `Std.TreeMap` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python también se puede escribir el árbol sin cambiar nada, pero el lenguaje no lo pide; en Haskell y en Lean no hay otra forma.
:::

## Conexiones

- **Historia.** El árbol binario de búsqueda no tiene un solo inventor: hacia 1960 lo encontraron varias personas por separado, entre ellas P. F. Windley, Andrew D. Booth, Andrew Colin y Thomas N. Hibbard. El problema del árbol torcido se resolvió muy pronto: en 1962, Georgy Adelson-Velsky y Evgenii Landis publicaron los primeros árboles que se reequilibran solos, los **árboles AVL**.
- **Compartir.** Que el árbol viejo siga vivo tras insertar se llama **persistencia**. Chris Okasaki le dedicó un libro entero, [*Purely Functional Data Structures*](https://www.cambridge.org/core/product/identifier/9780511530104/type/book) (Cambridge University Press, 1998), con el código en Standard ML y en Haskell. Su segundo capítulo es justo este: copiar el camino y compartir lo demás, en listas y en árboles de búsqueda.
- **Matemáticas.** Un árbol con *n* niveles llenos tiene 2ⁿ − 1 nodos, así que bastan unos log₂ *N* niveles para *N* datos. Como 2¹⁰ = 1024, mil datos caben en 10 niveles, y un millón en 20. Es el mismo número que el de rondas de un torneo de eliminatorias: con 64 equipos, seis rondas.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"c","ruta":"/capitulos/arboles","texto":"El juego de adivinar un número del 1 al 100: allí el árbol se monta con punteros, y también se tuerce cuando los datos llegan en orden."},
{"libro":"sql","ruta":"/capitulos/indices","texto":"Las 20 000 notas de la academia: un índice de PostgreSQL es un árbol, el B-tree, que baja por él en lugar de mirar todas las filas."},
{"libro":"rust","ruta":"/capitulos/box","texto":"Un tipo que se contiene a sí mismo no sabe cuánto mide: allí va en una caja, Box, y un árbol ordenado es uno de los ejercicios."}
]}
```

## La grieta

Todas las funciones del árbol de búsqueda de este capítulo son para `Int`. Para una agenda ordenada por nombres harían falta las mismas, con `String`. Si se cambia `Int` por `a` en `inserta`, GHC protesta:

```text
error: [GHC-39999]
    • No instance for ‘Ord a’ arising from a use of ‘<’
```

Tiene razón: `inserta` compara con `<`, y no todos los tipos se pueden comparar. Las funciones no se pueden comparar; las figuras del capítulo 11, tampoco, salvo que digamos cómo.

Ese `Ord` es de la misma familia que el `Show` y el `Eq` de `deriving`, el `Num` del capítulo 3 y el `Foldable` del 8: llevamos todo el libro viéndolos de pasada. ¿Qué son, y cómo se dice qué tipos saben comparar, escribir o sumar?

## Ejercicios

1. **Sumar.** Escribe `sumaArbol :: Arbol Int -> Int`. Con `socios` tiene que dar 280.

2. **La altura.** Escribe `altura :: Arbol a -> Int`. Con `socios` da 3; con `torcido`, 4. Te servirá `max`.

3. **El menor.** En un árbol de búsqueda, ¿dónde está el menor? Escribe `minimo :: Arbol Int -> Maybe Int`. Con `socios` da `Just 10`, y con `Vacio`, `Nothing`.

4. **El espejo.** Escribe `espejo :: Arbol a -> Arbol a`, que cambie cada rama izquierda por la derecha. ¿Qué da `enOrden (espejo socios)`?

5. **Ordenar con un árbol.** Escribe `desdeLista :: [Int] -> Arbol Int` con `foldr` e `inserta`. ¿Qué hace `enOrden (desdeLista [30, 10, 50, 20, 10])`? ¿Y con los repetidos?

6. **Contar preguntas.** En `socios`, ¿cuántos nodos mira `esta` para buscar el 70? ¿Y el 35, que no está? ¿Y para buscar el 1000 en `desdeLista [1 .. 1000]`?

::::{div}
:class: afondo
7. **La agenda en un árbol.** Con un `Arbol (String, String)` ordenado por nombre, escribe `buscaTel :: String -> Arbol (String, String) -> Maybe String`. Así se cierra la grieta del capítulo 12.

8. **`map` para árboles.** Escribe `mapArbol :: (a -> b) -> Arbol a -> Arbol b`, que aplique una función a cada dato sin cambiar la forma del árbol. ¿Sigue siendo un árbol de búsqueda `mapArbol negate socios`?
::::

## Solucionario

1. La forma de `tamano`, sumando el dato en lugar de 1:

   ```text
   sumaArbol :: Arbol Int -> Int
   sumaArbol Vacio        = 0
   sumaArbol (Nodo i x d) = sumaArbol i + x + sumaArbol d
   ```

2. Un nodo más que la más alta de sus dos ramas:

   ```text
   altura :: Arbol a -> Int
   altura Vacio        = 0
   altura (Nodo i _ d) = 1 + max (altura i) (altura d)
   ```

3. El menor es el de más a la izquierda. Si un nodo no tiene nada a su izquierda, el menor es él:

   ```text
   minimo :: Arbol Int -> Maybe Int
   minimo Vacio            = Nothing
   minimo (Nodo Vacio x _) = Just x
   minimo (Nodo i _ _)     = minimo i
   ```

4. Se cambian las ramas, y se hace el espejo de cada una:

   ```text
   espejo :: Arbol a -> Arbol a
   espejo Vacio        = Vacio
   espejo (Nodo i x d) = Nodo (espejo d) x (espejo i)
   ```

   `enOrden (espejo socios)` da `[70,60,50,40,30,20,10]`: la lista al revés.

5. `foldr` mete los números de derecha a izquierda, empezando por el árbol vacío:

   ```text
   desdeLista :: [Int] -> Arbol Int
   desdeLista = foldr inserta Vacio
   ```

   `enOrden (desdeLista [30, 10, 50, 20, 10])` da `[10,20,30,50]`: **ordena**, y quita los repetidos, porque `inserta` no mete un número que ya está (la tercera guarda). Es un algoritmo de ordenación de verdad, el de ordenar con un árbol.

6. El 70: 40, 60 y 70, tres nodos. El 35: 40, 20, 30 y llega a un `Vacio` a la derecha del 30, tres nodos. En `desdeLista [1 .. 1000]`, `foldr` mete primero el 1000, luego el 999… y cada uno cuelga a la izquierda del anterior: el árbol está torcido, y el 1000 está en la raíz, así que basta **una** pregunta. Buscar el 1 costaría mil.

::::{div}
:class: afondo
7. Se compara solo el nombre, y se devuelve el teléfono:

   ```text
   buscaTel :: String -> Arbol (String, String) -> Maybe String
   buscaTel _ Vacio = Nothing
   buscaTel n (Nodo i (nombre, tel) d)
     | n < nombre = buscaTel n i
     | n > nombre = buscaTel n d
     | otherwise  = Just tel
   ```

   Los textos se comparan como en el diccionario: `"Ana" < "Luis"` es `True`.

8. La misma forma, con la función aplicada en cada nodo:

   ```text
   mapArbol :: (a -> b) -> Arbol a -> Arbol b
   mapArbol _ Vacio        = Vacio
   mapArbol f (Nodo i x d) = Nodo (mapArbol f i) (f x) (mapArbol f d)
   ```

   `mapArbol negate socios` ya no es un árbol de búsqueda: a la izquierda del −40 queda el −20, que es mayor. `mapArbol` conserva la forma, no el orden. Que `map` y `mapArbol` se parezcan tanto no es casualidad: lo verás en el capítulo 20.
::::
