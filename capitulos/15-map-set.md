---
title: "Map y Set"
subtitle: El fichero de la biblioteca
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En una biblioteca antigua, el catálogo es un mueble de cajones llenos de fichas. Cada ficha lleva un título y, debajo, dónde está el libro. Las fichas van por orden alfabético, y cada cajón tiene un rótulo: «A–C», «D–F»…

Para encontrar un libro no se miran todas las fichas: se va al cajón del rótulo bueno y, dentro, se salta hacia delante o hacia atrás. Para dar de alta un libro nuevo, su ficha se mete en su sitio y el orden se mantiene solo.

Y cada título tiene **una** ficha. Si alguien quisiera apuntar un título dos veces, el bibliotecario no le dejaría.

## La pregunta

El capítulo anterior dejó un árbol de búsqueda que valía para cualquier tipo ordenable, y tres problemas sin resolver: se tuerce si los datos llegan en orden, solo guarda claves (una agenda necesita, con cada nombre, su teléfono) y no sabe borrar.

¿Está ya hecho en la biblioteca de Haskell, y bien hecho?

## La idea

Sí. Está en dos módulos que vienen con GHC: `Data.Map`, para guardar parejas de **clave** y **valor**, y `Data.Set`, para guardar **claves solas**, sin repetir.

```text
import qualified Data.Map as Map
import qualified Data.Set as Set
```

:::{important} Un fichero que se mantiene ordenado
Un `Map k v` guarda, para cada clave de tipo `k`, un valor de tipo `v`, y nunca dos veces la misma clave. Un `Set a` guarda claves sin repetir. Los dos piden `Ord` a la clave, como el árbol del capítulo 13, y por dentro **son** árboles de búsqueda, pero que no se tuercen.
:::

El `qualified` obliga a escribir el nombre del módulo delante: `Map.insert`, `Set.insert`. Hace falta, porque los dos módulos tienen funciones que se llaman igual que las de las listas: `filter`, `map`, `lookup`…

## Construcción

### 1 · Un mapa

Un mapa se fabrica con `Map.fromList`, a partir de una lista de parejas. Da igual en qué orden vengan: el mapa las guarda ordenadas por la clave.

:::{tip} Predice
La lista empieza por Luis. ¿En qué orden quedan las fichas? ¿Qué da buscar a Eva?
:::

```haskell
import qualified Data.Map as Map

agenda :: Map.Map String String
agenda = Map.fromList [("Luis", "600 333 444"), ("Ana", "600 111 222")]

main :: IO ()
main = do
  print (Map.lookup "Ana" agenda)
  print (Map.lookup "Eva" agenda)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-1.json","config":{"etiqueta":"un mapa","idea":"fromList ordena las fichas por la clave. lookup contesta con un Maybe, como en el capítulo 12.","titulo":"La agenda, en un mapa"}}
```

`Just "600 111 222"` y `Nothing`. Es la agenda del capítulo 12, pero ahora la búsqueda no recorre la lista nombre a nombre: baja por un árbol.

El tipo se lee así: `Map.Map String String` es un mapa de claves `String` y valores `String`. Y cuando el mapa se escribe, sale `fromList [("Ana","600 111 222"),("Luis","600 333 444")]`: las parejas, en orden. No se ve el árbol de dentro, y tampoco hace falta.

### 2 · Dar de alta sin tocar nada

`Map.insert` mete una pareja. Si la clave ya estaba, cambia su valor. Y, como en el capítulo 13, el mapa de antes no cambia.

```haskell
import qualified Data.Map as Map

agenda :: Map.Map String String
agenda = Map.fromList [("Ana", "600 111 222"), ("Luis", "600 333 444")]

nueva :: Map.Map String String
nueva = Map.insert "Eva" "600 555 666" agenda

main :: IO ()
main = do
  print nueva
  print (Map.size agenda, Map.size nueva)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-2.json","config":{"etiqueta":"insertar","idea":"Eva entra en su sitio, entre Ana y Luis. La agenda vieja sigue teniendo dos fichas.","titulo":"Dar de alta a Eva"}}
```

`(2,3)`: `agenda` sigue con dos fichas y `nueva` tiene tres. Por dentro pasa lo del capítulo 13: el mapa nuevo comparte con el viejo todo lo que no está en el camino de Eva.

Las demás funciones se leen solas:

| Función | Qué hace | Con la agenda |
|---|---|---|
| `Map.member "Ana"` | ¿Está la clave? | `True` |
| `Map.delete "Luis"` | Quita la ficha | un mapa con una sola ficha |
| `Map.findWithDefault "?" "Eva"` | Busca, y si no está da el valor de repuesto | `"?"` |
| `Map.adjust f "Ana"` | Cambia el valor de una clave con `f` | |
| `Map.toList` | Las parejas, en orden | `[("Ana",…),("Luis",…)]` |

### 3 · Contar

Lo que más se hace con un mapa es **contar**: cuántas veces sale cada palabra en un texto. `Map.insertWith` mete una pareja y, si la clave ya estaba, junta el valor nuevo con el viejo usando una función, aquí `+`.

:::{tip} Predice
«la» sale dos veces. ¿Cuándo se hace la cuenta `1 + 1`?
:::

```haskell
import qualified Data.Map as Map

cuenta :: [String] -> Map.Map String Int
cuenta []       = Map.empty
cuenta (p : ps) = Map.insertWith (+) p 1 (cuenta ps)

main :: IO ()
main = print (cuenta ["la", "casa", "la", "luz"])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-3.json","config":{"etiqueta":"contar","idea":"La segunda vez que llega «la», insertWith no suma: deja apuntado 1 + 1. La suma se hace al escribir.","titulo":"Contar palabras"}}
```

`fromList [("casa",1),("la",2),("luz",1)]`. Mira el paso 11: dentro del mapa queda `("la", 1 + 1)`, **sin sumar**. `insertWith` no tiene prisa: deja la cuenta apuntada, y se hace cuando `print` la necesita. Es la pereza otra vez, la del `foldl` del capítulo 8. Con cuatro palabras no importa; con el Quijote entero, sí. Volverá en la Parte IV.

Con esto ya se puede contar las palabras de cualquier texto: es el corazón del proyecto del capítulo 26.

### 4 · Conjuntos

Un `Set` es un mapa sin valores: solo claves, ordenadas y sin repetir. Es la idea de conjunto de las matemáticas, y tiene sus operaciones: unión, intersección, diferencia.

:::{tip} Predice
¿Qué letras distintas tiene «mississippi»? ¿Y cuáles comparte con «missouri»?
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
{"archivo":"datos/trazas/15-map-set-4.json","config":{"etiqueta":"conjuntos","idea":"fromList quita las repetidas y ordena. La intersección se queda con las que están en los dos.","titulo":"Las letras de dos palabras"}}
```

`fromList "imps"`: once letras, cuatro distintas, en orden. Las comunes con «missouri» son `"ims"`, y la `p` no está en «missouri». Un conjunto de letras se escribe como un texto, porque `Show` escribe así las listas de letras.

Para quitar los repetidos de una lista, este es el atajo más corto: `Set.toList (Set.fromList xs)`. Sale, además, ordenada.

### 5 · Por qué no se tuerce

Por dentro, `Map` y `Set` son árboles de búsqueda, como los del capítulo 13, con un dato más en cada nodo: **cuántos nodos tiene debajo**. Al insertar o borrar, se mira si una rama ha crecido demasiado respecto a la otra, y si es así se gira un trozo del árbol para enderezarlo. La documentación de la biblioteca dice que son *size balanced binary trees*, árboles equilibrados por tamaño.

Así, buscar, insertar y borrar cuestan siempre del orden de log₂ *n* preguntas: unas 20 con un millón de claves, lleguen como lleguen. Medido con GHC, con un millón de parejas:

| | Buscar una clave |
|---|---|
| En la lista, con `lookup` | Unos 6,6 milisegundos de media (la recorre) |
| En el mapa, con `Map.lookup` | Alrededor de un microsegundo |

Miles de veces más deprisa. Los números exactos cambian de un ordenador a otro; la diferencia, no.

::::{div}
:class: afondo
### 6 · Plegar dentro de un mapa

`cuenta` es recursiva, pero tiene la forma del capítulo 8: algo para la lista vacía, y una forma de juntar cada palabra con lo que da el resto. Es un `foldr`:

```haskell
import qualified Data.Map as Map

letras :: String -> Map.Map Char Int
letras = foldr (\c m -> Map.insertWith (+) c 1 m) Map.empty

main :: IO ()
main = print (letras "pala")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/15-map-set-5.json","config":{"etiqueta":"a fondo","idea":"foldr empieza por la derecha: la última letra es la primera que entra en el mapa.","titulo":"Las letras de «pala»"}}
```

`fromList [('a',2),('l',1),('p',1)]`. El mapa vacío hace de `0`, e `insertWith` hace de `+`.

Hay una versión de `Data.Map` que no deja cuentas apuntadas: `Data.Map.Strict`. Su documentación dice que **calcula cada valor antes de guardarlo**, y que eso suele ir mejor cuando la pereza no hace falta. Para contar, es la buena. Las funciones se llaman igual; solo cambia el `import`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Clave y valor | `Map.Map String String` | `dict` | `Std.TreeMap`, `Std.HashMap` |
| Por dentro | Un árbol equilibrado: claves ordenadas | Una tabla hash: claves sin orden | `TreeMap`, un árbol; `HashMap`, una tabla hash |
| Al recorrerlo | Por orden de clave: Ana, Luis | Por **orden de llegada**: Luis, Ana | `TreeMap`, por orden de clave |
| Insertar | Un mapa nuevo; el viejo sigue | Cambia el diccionario | Un mapa nuevo |
| Conjuntos | `Set.fromList "mississippi"` | `set("mississippi")` | `Std.TreeSet`, `Std.HashSet` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Una tabla hash no necesita comparar claves, solo saber si son iguales y calcular un número a partir de ellas. Por eso un `dict` de Python no pide un orden, y por eso no lo tiene.
:::

## Conexiones

- **Historia.** La documentación de `Data.Map` cita dos artículos como base: el de Stephen Adams, *Efficient sets: a balancing act* (Journal of Functional Programming, 1993), escrito para un lenguaje funcional, y el de J. Nievergelt y E. M. Reingold, *Binary search trees of bounded balance* (SIAM Journal on Computing, 1973), que inventó la idea de equilibrar por tamaño. Los árboles AVL del capítulo 13 equilibran por altura; estos, por número de nodos.
- **Matemáticas.** Un `Map` es una **función con dominio finito**: a cada clave le corresponde un valor, y nunca dos. Por eso `Map.lookup` devuelve un `Maybe`: fuera del dominio, la función no está definida (capítulo 12). Y un `Set` es un conjunto finito, con su unión e intersección.
- **Árboles o tablas.** Para buscar deprisa hay dos grandes familias: los árboles, que piden un orden y lo conservan, y las tablas hash, que solo piden una forma de convertir la clave en un número. Python eligió tablas para `dict`; la biblioteca básica de Haskell, árboles. Las dos son buenas, y cada una sabe hacer algo que la otra no.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/mapas","texto":"La libreta de las comandas, con una línea por plato: allí también se cuenta con un mapa, y el orden de recorrido cambia de una vez a otra."},
{"libro":"python","ruta":"/capitulos/diccionarios","texto":"La agenda del móvil, donde buscas a Marta y aparece su teléfono: allí el mapa es un dict."},
{"libro":"c","ruta":"/capitulos/hash","texto":"El guardarropa del teatro, con su ficha numerada: allí se construye a mano una tabla hash, la otra familia."},
{"libro":"cpp","ruta":"/capitulos/asociativos","texto":"El libro de reservas y la lista de la puerta: allí std::map es un árbol rojo-negro que se cambia en su sitio, y std::unordered_map, una tabla hash."}
]}
```

## La grieta

En el apartado 3, el mapa guardó `1 + 1` sin sumar, y la suma esperó hasta el `print`. No es la primera vez. En el capítulo 1, `roto = 7 `div` 0` no paraba nada mientras nadie lo usara. En el 7, `map` y `filter` daban el primer resultado antes de mirar el resto. En el 8, `foldl` llenó cientos de megas de cuentas apuntadas.

Haskell no hace una cuenta hasta que alguien la necesita. ¿Quién decide cuándo hace falta? ¿Y qué se gana, y qué se pierde, con esperar?

## Ejercicios

1. **Con repuesto.** Con la agenda del apartado 2, escribe `telefono :: String -> String` que devuelva el teléfono, o `"desconocido"` si no está. Usa `Map.findWithDefault`.

2. **Borrar.** ¿Qué dan `Map.member "Luis" (Map.delete "Luis" agenda)` y `Map.member "Luis" agenda`? ¿Por qué no se contradicen?

3. **Contar letras.** Con `cuenta` o con `letras`, ¿qué da contar las letras de «abracadabra»?

4. **Sin repetidos.** Escribe `distintos :: Ord a => [a] -> [a]` con un `Set`. ¿Qué da `distintos [3, 1, 3, 2, 1]`? ¿Conserva el orden de la lista?

5. **Palabras comunes.** Escribe `comunes :: [String] -> [String] -> [String]`, las palabras que están en las dos listas, sin repetir.

6. **Una clave, dos veces.** ¿Qué da `Map.fromList [("a", 1), ("a", 2)]`? ¿Y `Map.size` de ese mapa?

::::{div}
:class: afondo
7. **Al revés.** Escribe `inversa :: Map.Map String String -> Map.Map String String`, que dé, para cada teléfono, el nombre. ¿Qué pasa si dos personas comparten teléfono?

8. **La más repetida.** Con el mapa de `cuenta`, escribe `masRepetida :: Map.Map String Int -> Maybe String`. Con `cuenta ["la", "casa", "la", "luz"]` da `Just "la"`.
::::

## Solucionario

1. `findWithDefault` pide el repuesto, la clave y el mapa:

   ```text
   telefono :: String -> String
   telefono n = Map.findWithDefault "desconocido" n agenda
   ```

2. `False` y `True`. `Map.delete` fabrica un mapa nuevo sin Luis; `agenda` sigue con él. Son dos mapas distintos.

3. `fromList [('a',5),('b',2),('c',1),('d',1),('r',2)]`.

4. Se mete todo en un conjunto y se saca:

   ```text
   distintos :: Ord a => [a] -> [a]
   distintos xs = Set.toList (Set.fromList xs)
   ```

   `distintos [3, 1, 3, 2, 1]` da `[1,2,3]`: no conserva el orden de la lista, sale ordenada.

5. La intersección de dos conjuntos:

   ```text
   comunes :: [String] -> [String] -> [String]
   comunes xs ys = Set.toList (Set.intersection (Set.fromList xs) (Set.fromList ys))
   ```

6. `fromList [("a",2)]`, de tamaño 1. Con una clave repetida, gana la **última**: cada `insert` cambia el valor de la anterior.

::::{div}
:class: afondo
7. Se dan la vuelta las parejas y se vuelve a fabricar el mapa:

   ```text
   inversa :: Map.Map String String -> Map.Map String String
   inversa m = Map.fromList [(tel, nombre) | (nombre, tel) <- Map.toList m]
   ```

   Si dos personas comparten teléfono, en el mapa nuevo esa clave sale una sola vez, y gana el nombre que va **después** en orden alfabético (el último de `toList`). Un mapa es una función: no puede dar dos valores para la misma clave.

8. Se recorren las parejas quedándose con la de mayor cuenta:

   ```text
   masRepetida :: Map.Map String Int -> Maybe String
   masRepetida m = fmap fst (foldr mejor Nothing (Map.toList m))
     where
       mejor p Nothing = Just p
       mejor p (Just q)
         | snd p > snd q = Just p
         | otherwise     = Just q
   ```

   `fmap fst` saca el nombre de dentro del `Just` sin abrirlo a mano: lo verás en el capítulo 20.
::::
