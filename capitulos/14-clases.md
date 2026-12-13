---
title: "Clases de tipos"
subtitle: El mando universal
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En casa hay tres televisores de tres marcas, y un solo mando universal. Tiene los botones de siempre: encender, subir el volumen, cambiar de canal. Por dentro, cada marca hace esas cosas a su manera, con su propia señal.

El mando funciona con las tres porque alguien escribió, para cada marca, qué señal manda cada botón. Y con una marca que no está en su lista, no hace nada.

Lo interesante es lo que se puede hacer **encima** de los botones. «Bajar el volumen y apagar» es un truco que vale para cualquier televisor que el mando sepa manejar, sin saber de qué marca es.

## La pregunta

El capítulo anterior terminó con un árbol de búsqueda que solo valía para `Int`. Al cambiar `Int` por `a`, GHC protestó:

```text
error: [GHC-39999]
    • No instance for ‘Ord a’ arising from a use of ‘<’
```

`inserta` compara con `<`, y no todos los tipos se pueden comparar. ¿Cómo se dice «vale para cualquier tipo… que se pueda comparar»? ¿Y cómo se le enseña a comparar a un tipo nuevo?

## La idea

Con una **clase de tipos**: una lista de funciones con nombre, como los botones del mando. Cada tipo que sabe hacerlas tiene una **instancia**, que dice cómo las hace ese tipo.

```text
class Eq a where
  (==) :: a -> a -> Bool
  (/=) :: a -> a -> Bool
```

:::{important} Una clase, sus instancias y un requisito
Una **clase** dice qué funciones hay (`Eq`: `==` y `/=`). Una **instancia** dice cómo las hace un tipo concreto. Y en una firma, `Ord a =>` es un **requisito**: la función vale para cualquier `a` que tenga instancia de `Ord`.
:::

Una clase de tipos no tiene nada que ver con las clases de Python o de Java. No fabrica objetos: es una lista de capacidades.

## Construcción

### 1 · El requisito

Basta con escribir el requisito delante de la firma, con una flecha doble: `Ord a =>`. Ahora `inserta` vale para números, para letras, para textos…

:::{tip} Predice
Se mete «Eva» en un árbol que solo tiene a «Luis». ¿A qué lado va?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

inserta :: Ord a => a -> Arbol a -> Arbol a
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

enOrden :: Arbol a -> [a]
enOrden Vacio        = []
enOrden (Nodo i x d) = enOrden i ++ [x] ++ enOrden d

main :: IO ()
main = print (enOrden (inserta "Eva" (Nodo Vacio "Luis" Vacio)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-1.json","config":{"etiqueta":"el requisito","idea":"La misma inserta del capítulo 13, ahora con textos: los textos se pueden comparar, como en el diccionario.","titulo":"Meter a Eva"}}
```

`["Eva","Luis"]`. La función es la misma de antes; lo único nuevo es la firma. `enOrden` no lleva requisito: no compara nada.

Lee la firma en voz alta: «`inserta` recibe un `a` y un árbol de `a`, y da un árbol de `a`, **para cualquier `a` que se pueda ordenar**». Es el mando: el truco vale para cualquier marca que tenga sus botones.

### 2 · Qué pide cada clase

GHCi enseña la lista de botones de cada clase:

```text
ghci> :info Eq
class Eq a where
  (==) :: a -> a -> Bool
  (/=) :: a -> a -> Bool
  {-# MINIMAL (==) | (/=) #-}
```

La línea `MINIMAL` dice qué hace falta escribir como mínimo: `==` **o** `/=`. La otra sale sola, porque una es la contraria de la otra. `Ord` tiene siete funciones (`compare`, `<`, `<=`, `>`, `>=`, `max`, `min`), y basta con escribir `compare` **o** `<=`. Además, su cabecera es `class Eq a => Ord a`: para poder ordenar, antes hay que poder decir si dos cosas son iguales.

Y aquí se cumplen varias promesas a la vez. Las firmas con `=>` llevan todo el libro saliendo de pasada, y ya se pueden leer:

| Firma | Requisito | Qué pide |
|---|---|---|
| `(+) :: Num a => a -> a -> a` | `Num a` | Que `a` sea un número: sumar, restar, multiplicar (capítulo 3) |
| `div :: Integral a => a -> a -> a` | `Integral a` | Que sea un entero, que se pueda dividir con resto (capítulo 9) |
| `lookup :: Eq a => a -> [(a, b)] -> Maybe b` | `Eq a` | Que las claves se puedan comparar con `==` (capítulo 12) |
| `sum :: (Foldable t, Num a) => t a -> a` | Dos | Que el recipiente `t` se pueda recorrer, y que lo de dentro se pueda sumar (capítulo 8) |

`Foldable` es distinta: no habla de un tipo, como `Int`, sino de un **recipiente** con un hueco, como `[]`, `Maybe` o el `Arbol` del capítulo 13. Lo verás en el apartado 7.

### 3 · Lo que hace `deriving`

Una fracción son dos enteros. Con `deriving Eq`, GHC escribe la instancia solo: dos fracciones son iguales si tienen el mismo constructor y los mismos números, en orden.

:::{tip} Predice
¿Es 1/2 igual que 2/4?
:::

```haskell
data Fraccion = Fraccion Int Int
  deriving Eq

main :: IO ()
main = print (Fraccion 1 2 == Fraccion 2 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-2.json","config":{"etiqueta":"deriving","idea":"La igualdad que escribe deriving compara número a número: 1 con 2, y ya no son iguales.","titulo":"1/2 y 2/4, con deriving"}}
```

`False`. Para `deriving Eq`, 1/2 y 2/4 son distintas, porque `1` no es `2`. Para un matemático son el mismo número. `deriving` escribe la igualdad **de la forma**, y aquí hace falta la del **valor**.

### 4 · Una instancia a mano

Cuando la que escribe `deriving` no sirve, se escribe la instancia. Dos fracciones son iguales si sus productos cruzados lo son: a/b = c/d cuando a·d = b·c.

```haskell
data Fraccion = Fraccion Int Int

instance Eq Fraccion where
  Fraccion a b == Fraccion c d = a * d == b * c

main :: IO ()
main = print (Fraccion 1 2 == Fraccion 2 4, Fraccion 1 2 /= Fraccion 2 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-3.json","config":{"etiqueta":"instance","idea":"El == de las fracciones es el de la instancia. El /= no lo hemos escrito: sale del ==.","titulo":"1/2 y 2/4, con instancia"}}
```

`(True,False)`. Fíjate en dos cosas:

- Dentro de la instancia hay dos `==` distintos. El de la izquierda es el de las fracciones, el que se está definiendo. El de la derecha compara dos `Int`, y es el de los enteros. Cada tipo, su botón.
- `/=` no lo hemos escrito. La clase `Eq` lo trae **por defecto**: `x /= y = not (x == y)`. Por eso el `MINIMAL` pedía solo uno de los dos.

### 5 · Escribir a tu manera: `Show`

`deriving Show` escribe `Fraccion 3 4`. Con una instancia, la fracción se escribe como se escribe en un papel:

```haskell
data Fraccion = Fraccion Int Int

instance Show Fraccion where
  show (Fraccion a b) = show a ++ "/" ++ show b

main :: IO ()
main = print (Fraccion 3 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-4.json","config":{"etiqueta":"Show","idea":"print no sabe escribir fracciones: le pide su show a la instancia.","titulo":"Escribir 3/4"}}
```

`3/4`. Lo que se ve en el primer paso lo resume todo: `print x` quiere decir `putStrLn (show x)`. `print` no sabe nada de fracciones; solo sabe que el tipo tiene el botón `show`, y lo pulsa. Es lo que hacía desde el capítulo 1, pero ahora el botón lo has escrito tú.

### 6 · Una clase propia

También se pueden inventar clases. Esta tiene un botón, `medida`, y una función con un **valor por defecto**, `grande`, que usa el botón:

:::{tip} Predice
`grande` está escrita una sola vez. ¿Qué `medida` usa con un rectángulo? ¿Y con un segmento?
:::

```haskell
data Figura = Circulo Double | Rectangulo Double Double

data Segmento = Segmento Double Double

class Medible a where
  medida :: a -> Double
  grande :: a -> Bool
  grande x = medida x > 10

instance Medible Figura where
  medida (Circulo r)      = pi * r * r
  medida (Rectangulo b h) = b * h

instance Medible Segmento where
  medida (Segmento a b) = abs (b - a)

main :: IO ()
main = print (grande (Rectangulo 3 4), grande (Segmento 2 5))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-5.json","config":{"etiqueta":"clase propia","idea":"grande es la misma para los dos; medida, no. Cada dato lleva a la instancia de su tipo.","titulo":"¿Es grande?"}}
```

`(True,False)`. El rectángulo mide 12; el segmento, 3. Las dos llamadas usan la **misma** `grande`, la de la clase, y cada una pulsa el botón `medida` de su tipo. Es el truco del mando: «bajar y apagar» escrito una vez, para todas las marcas.

Las instancias no se tienen que escribir junto al tipo, ni siquiera en el mismo archivo. Se le puede dar una instancia de `Medible` a un tipo que escribió otra persona.

::::{div}
:class: afondo
### 7 · Recipientes que se recorren: `Foldable`

En el capítulo 13, el árbol tenía su `tamano`, y para sumar habría hecho falta otra función, `sumaArbol`, con la misma forma. Con una instancia de `Foldable`, basta con escribir **cómo se pliega**, `foldr`, y todo lo demás sale solo: `sum`, `length`, `elem`, `maximum`…

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

instance Foldable Arbol where
  foldr _ z Vacio        = z
  foldr f z (Nodo i x d) = foldr f (f x (foldr f z d)) i

socios :: Arbol Int
socios = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

main :: IO ()
main = print (sum socios)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/14-clases-6.json","config":{"etiqueta":"a fondo","idea":"sum no sabe nada de árboles: le pide al árbol su foldr. El resultado es el de la lista 10 + (20 + (30 + 0)).","titulo":"Sumar un árbol"}}
```

`60`. La instancia es para `Arbol`, sin la `a`: la clase habla del recipiente, no de lo que lleva. Y `foldr` recorre el árbol **en orden**: primero la rama derecha, para tener lo que va detrás, y luego el dato y la izquierda. Por eso sale lo mismo que con la lista `[10, 20, 30]`.

En la biblioteca de verdad, `sum` está escrita de otra manera, pensada para ir más deprisa. Lo que importa no cambia: usa tu `foldr`, y el depurador de GHCi comprueba que las ecuaciones de tu instancia se usan en el mismo orden que aquí.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| La lista de funciones | `class Eq a where …` | No hay: basta con que el objeto tenga el método | `class BEq (α : Type u) where …` |
| Enseñar a comparar fracciones | `instance Eq Fraccion where …` | `def __eq__(self, otra)` dentro de la clase | `instance : BEq Fraccion where …` |
| Sin escribirla | `deriving Eq`: 1/2 y 2/4 distintas | `==` mira si son **el mismo objeto**: `Sin(1, 2) == Sin(1, 2)` da `False` | `deriving BEq`: `false` |
| Escribir | `instance Show` | `def __str__(self)` | `instance : ToString` |
| Ordenar sin saber comparar | No compila: GHC-39999 | `sorted` falla al ejecutar: *'<' not supported* | No compila |
| El requisito | `Ord a =>` | No se escribe | `[Ord α]` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Lean, las clases de tipos son casi las de Haskell, con otra ortografía.
:::

## Conexiones

- **Historia.** Las clases de tipos nacieron con Haskell. Philip Wadler y Stephen Blott las presentaron en [*How to make ad-hoc polymorphism less ad hoc*](https://doi.org/10.1145/75277.75283) (POPL, 1989), mientras se diseñaba el lenguaje. El problema que resolvían era viejo: cómo dejar que `==` o `*` funcionen con tipos distintos, haciendo cosas distintas en cada uno, sin perder la comprobación de tipos.
- **Matemáticas.** Una clase de tipos se parece a una estructura algebraica. Un grupo es un conjunto con una operación que cumple unas **leyes**: asociativa, con neutro, con inversos. `Eq` también tiene leyes: `==` debería ser una relación de equivalencia (reflexiva, simétrica y transitiva). Pero GHC no las comprueba. Si tu instancia no las cumple, compila igual. El ejercicio 6 lo enseña con un ejemplo, y el capítulo 23 lo atacará con casos al azar.
- **Homologar.** Un enchufe que se vende en Europa lleva un sello que dice que cumple unas normas. Quien lo compra no tiene que abrirlo para saber que encaja en la pared. Una instancia es ese sello, con una diferencia: aquí lo pone el que fabrica, y nadie revisa las leyes.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/traits","texto":"El anuncio que pide carné de conducir: allí la lista de funciones se llama trait, y el requisito se escribe T: PartialOrd."},
{"libro":"python","ruta":"/capitulos/clases-a-fondo","texto":"Allí == compara identidad hasta que defines __eq__, y la forma de escribirse la decide __str__."},
{"libro":"c","ruta":"/capitulos/qsort","texto":"qsort ordena cualquier cosa si le pasas el comparador: el Ord de C es una función que se entrega a mano."},
{"libro":"cpp","ruta":"/capitulos/conceptos","texto":"Los requisitos del casting: allí Ord a => se escribe template <std::totally_ordered T>, y el compilador mira que estén las operaciones, no que cumplan las leyes."}
]}
```

## La grieta

Ya hay un árbol de búsqueda para cualquier tipo ordenable. Pero quedan cabos sueltos. Se tuerce si los datos llegan en orden. Solo guarda claves, y una agenda necesita guardar, con cada nombre, su teléfono. Y para borrar a alguien habría que escribir otra función, nada fácil.

Ordenar, buscar deprisa, guardar parejas de clave y valor, no torcerse: es lo que necesita cualquier programa. ¿No estará ya hecho en la biblioteca, y bien hecho?

## Ejercicios

1. **El semáforo en español.** Con `data Semaforo = Rojo | Ambar | Verde`, escribe una instancia de `Show` para que `print Ambar` escriba `ámbar`.

2. **Ángulos.** Con `data Angulo = Grados Int`, escribe una instancia de `Eq` en la que 370 grados sea igual que 10. Te servirá `mod`.

3. **Leer firmas.** ¿Qué pide `elem :: (Foldable t, Eq a) => a -> t a -> Bool`? ¿Por qué hace falta `Eq`, y no `Ord`?

4. **El mayor.** Escribe `maximo :: Ord a => [a] -> Maybe a`. Con `[3, 8, 2]` da `Just 8`; con `"hola"`, `Just 'o'`; con `[]`, `Nothing`.

5. **Una caja.** Añade `data Caja = Caja Double Double Double` y su instancia de `Medible`, con el volumen. ¿Qué da `grande (Caja 1 2 3)`? ¿Has tenido que escribir `grande`?

6. **Una ley rota.** Con la instancia del apartado 4, ¿qué dan `Fraccion 1 2 == Fraccion 0 0` y `Fraccion 0 0 == Fraccion 1 3`? ¿Y `Fraccion 1 2 == Fraccion 1 3`? ¿Qué ley no se cumple?

::::{div}
:class: afondo
7. **Ordenar fracciones.** Escribe `instance Ord Fraccion` con `compare`, suponiendo que los denominadores son positivos. ¿Qué da `maximum [Fraccion 1 2, Fraccion 2 3, Fraccion 3 5]`?

8. **Todo gratis.** Con la instancia de `Foldable` del apartado 7, ¿qué dan `length socios`, `maximum socios`, `elem 25 socios` y `foldr (:) [] socios`? ¿Has escrito alguna de esas funciones?
::::

## Solucionario

1. Una ecuación por constructor:

   ```text
   instance Show Semaforo where
     show Rojo  = "rojo"
     show Ambar = "ámbar"
     show Verde = "verde"
   ```

   Ojo: `print Ambar` escribe `ámbar` porque `print` usa tu `show`. Pero `print [Ambar]` escribe `[ámbar]`, sin comillas: es tu `show`, no el de los textos.

2. Se comparan los restos al dividir entre 360:

   ```text
   instance Eq Angulo where
     Grados a == Grados b = a `mod` 360 == b `mod` 360
   ```

   `Grados 370 == Grados 10` da `True`, y también `Grados (-90) == Grados 270`, porque `mod` da siempre un resto positivo con un divisor positivo.

3. `elem` vale para cualquier recipiente que se pueda recorrer (`Foldable t`) y cuyo contenido se pueda comparar con `==` (`Eq a`). Para saber si algo **está** basta con preguntar si es igual; no hace falta saber cuál va antes.

4. Recursión, comparando con el mayor del resto:

   ```text
   maximo :: Ord a => [a] -> Maybe a
   maximo []       = Nothing
   maximo (x : xs) = case maximo xs of
     Nothing -> Just x
     Just m  -> Just (max x m)
   ```

5. Solo `medida`:

   ```text
   instance Medible Caja where
     medida (Caja a b c) = a * b * c
   ```

   `grande (Caja 1 2 3)` da `False`: el volumen es 6. `grande` no se escribe: viene por defecto en la clase.

6. Las dos primeras dan `True` (todo por 0 es 0), y la tercera, `False`. Si `==` fuera una igualdad de verdad, de las dos primeras saldría que 1/2 = 1/3. No se cumple la **transitiva**. El culpable es el denominador 0, que no es una fracción. GHC compila la instancia sin quejarse: las leyes son cosa tuya.

::::{div}
:class: afondo
7. Con denominadores positivos, a/b < c/d cuando a·d < b·c:

   ```text
   instance Ord Fraccion where
     compare (Fraccion a b) (Fraccion c d) = compare (a * d) (b * c)
   ```

   `maximum [Fraccion 1 2, Fraccion 2 3, Fraccion 3 5]` da `2/3` (si tienes la instancia de `Show` del apartado 5). Hace falta también la de `Eq`, porque `Ord` la pide.

8. `length socios` da 3; `maximum socios`, 30; `elem 25 socios`, `False`; y `foldr (:) [] socios`, `[10,20,30]`, que es `enOrden`. No has escrito ninguna: todas salen del `foldr` de la instancia.
::::
