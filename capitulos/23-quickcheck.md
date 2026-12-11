---
title: "Probar con QuickCheck"
subtitle: El niño y el mando
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Le das el mando de la tele a un niño de tres años. No lee las instrucciones: aprieta botones al azar, deprisa, en combinaciones que a ti nunca se te ocurrirían. Al rato, la tele se queda colgada.

Ahora quieres saber por qué. Lo que ha pulsado el niño es una tira larguísima de botones. Así que la repites quitando pulsaciones, de una en una: si la tele se sigue colgando, esa pulsación sobraba. Al final te queda la combinación más corta que la cuelga: «menú, 7». Con eso, el fallo se entiende.

## La pregunta

En el capítulo 22, `limpia` quedó escondida dentro del módulo `Palabras`, y se puede cambiar sin tocar nada de fuera. Pero ¿sigue `palabras` haciendo lo mismo después del cambio? Probar tres frases no basta: la fórmula de Euler del capítulo 10 daba primos hasta el 39. Y demostrarlo cada vez que se toca algo es caro.

¿Puede el ordenador hacer de niño con el mando: probar cientos de datos al azar y, si algo falla, darte el caso más pequeño?

## La idea

:::{important} Una propiedad, cien casos
Una **propiedad** es una función que da `Bool` y que debería dar `True` con **cualquier** dato. QuickCheck mira el tipo de sus argumentos, fabrica datos al azar de ese tipo y la prueba con cien.

Si todas dan `True`, dice `+++ OK, passed 100 tests.` Si alguna da `False`, **encoge** el dato que ha fallado, quitando y simplificando mientras siga fallando, y te enseña el más simple que encuentra: un **contraejemplo**.
:::

Es la mitad que faltaba del capítulo 10. Allí, un solo ejemplo que falla bastaba para saber que algo es falso. QuickCheck es una máquina de buscar ese ejemplo.

:::{note} Para compilar los programas de este capítulo
QuickCheck no viene con GHC: es un paquete de Hackage. Lo más cómodo es un proyecto como el del capítulo 22, con QuickCheck en la ficha:

```text
    build-depends:    base ^>=4.22, containers ^>=0.8, QuickCheck ^>=2.19
```

y `cabal run`. La primera vez, Cabal baja QuickCheck y los dos paquetes que necesita, `random` y `splitmix`.

Si prefieres seguir con `ghc` a secas, instálalo con `cabal install --lib QuickCheck containers`. Con `--lib QuickCheck` solo, GHC deja de ver `containers`, y `import Data.Map` ya no compila: *It is a member of the hidden package ‘containers-0.8.1’*.
:::

## Construcción

### 1 · La primera propiedad

:::{tip} Predice
Girar un tren dos veces, ¿lo deja como estaba? ¿Con cualquier tren?
:::

```haskell
alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

prop_dosVeces :: [Int] -> Bool
prop_dosVeces xs = alReves (alReves xs) == xs

main :: IO ()
main = print (prop_dosVeces [1, 2])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-1.json","config":{"etiqueta":"una propiedad","idea":"Una propiedad es una función como otra cualquiera. Mira cómo alReves gira el tren, lo vuelve a girar y == compara el resultado con el de partida.","titulo":"Girar dos veces"}}
```

`True`. Nada nuevo: `prop_dosVeces` es una función, y con `[1, 2]` da `True`. Su nombre empieza por `prop_` por costumbre, para que se vea que es una propiedad.

Lo nuevo es quién elige el dato. En lugar de `[1, 2]`, que lo elija QuickCheck:

```text
import Test.QuickCheck

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

prop_dosVeces :: [Int] -> Bool
prop_dosVeces xs = alReves (alReves xs) == xs

main :: IO ()
main = quickCheck prop_dosVeces
```

```text
+++ OK, passed 100 tests.
```

`quickCheck` ha leído `[Int]` en la firma de `prop_dosVeces` y ha fabricado cien listas de enteros: la vacía, cortas, más largas, con negativos. Con todas ha dado `True`.

Eso no es una demostración. En el capítulo 10 dijimos que es verdad para cualquier lista finita, y lo es. Pero las cien listas de QuickCheck son solo cien. Que pasen dice que no ha encontrado un fallo, no que no lo haya.

### 2 · Un contraejemplo, encogido

:::{tip} Predice
En el capítulo 10, alguien pensaba que girar dos trenes enganchados es lo mismo que girar cada uno y engancharlos. ¿Qué dirá QuickCheck?
:::

```text
prop_girar :: [Int] -> [Int] -> Bool
prop_girar xs ys = alReves (xs ++ ys) == alReves xs ++ alReves ys

main :: IO ()
main = quickCheck prop_girar
```

```text
*** Failed! Falsified (after 3 tests and 4 shrinks):
[0]
[1]
```

Se lee así: ha fallado en la tercera prueba (*after 3 tests*), ha encogido el dato cuatro veces (*4 shrinks*) y el contraejemplo es `xs = [0]` e `ys = [1]`, uno por línea.

Es el niño con el mando. La pareja de listas que falló primero era más larga. QuickCheck probó a quitarle vagones y a cambiar sus números por otros más simples, y se quedó con el caso más pequeño que seguía fallando: un vagón en cada tren. En el capítulo 10, el contraejemplo, `[1, 2]` y `[3]`, lo buscamos nosotros. Aquí lo ha encontrado solo:

```haskell
alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

main :: IO ()
main = print (alReves ([0] ++ [1]), alReves [0] ++ alReves [1])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-2.json","config":{"etiqueta":"el contraejemplo","idea":"Los dos lados de la propiedad, con el contraejemplo de QuickCheck: los mismos vagones, en otro orden.","titulo":"[0] y [1]","entera":true}}
```

`([1,0],[0,1])`: los mismos vagones en otro orden, así que `prop_girar [0] [1]` da `False`. Si lo ejecutas tú, el número de pruebas y de encogidas será otro, porque los datos son al azar. A veces sale `[1]` y `[0]`, al revés. El tamaño, no: con cincuenta semillas distintas, las cincuenta veces acaba en dos trenes de un vagón.

La regla buena, la que demostraste en el ejercicio 8 del capítulo 10, engancha al revés:

```text
prop_girarBien :: [Int] -> [Int] -> Bool
prop_girarBien xs ys = alReves (xs ++ ys) == alReves ys ++ alReves xs
```

```text
+++ OK, passed 100 tests.
```

### 3 · Lo que no ve

Ahora, Euler. Su fórmula n² + n + 41 da primos para n = 0, 1, 2… hasta 39. La propiedad tiene una condición: `n` no puede ser negativo.

```text
esPrimo :: Int -> Bool
esPrimo n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

prop_euler :: Int -> Property
prop_euler n = n >= 0 ==> esPrimo (n * n + n + 41)

main :: IO ()
main = quickCheck prop_euler
```

`==>` se lee «si…, entonces…». Cuando QuickCheck fabrica un `n` negativo, la condición no se cumple y ese caso **se descarta**: ni pasa ni falla, no cuenta. Por eso la propiedad ya no da `Bool`, sino `Property`, el tipo de QuickCheck para las propiedades con condiciones.

```text
*** Failed! Falsified (after 53 tests):
40
```

40 · 40 + 40 + 41 = 1681 = 41 · 41. Pero vuelve a ejecutarlo:

```text
*** Failed! Falsified (after 62 tests and 1 shrink):
49
```

49 · 49 + 49 + 41 = 2491 = 47 · 53. También es un contraejemplo, pero no el más pequeño. Encoger no busca el menor de todos. Prueba unos pocos candidatos más simples, como el 0 o la mitad, y se queda con el último que sigue fallando. Con cincuenta semillas, QuickCheck tumba la fórmula las cincuenta veces, pero acaba en 40, en 44 o en 49.

Y hay cosas que no ve nunca. Esta propiedad es falsa:

```text
main :: IO ()
main = quickCheck (withMaxSuccess 10000 (\n -> n < (1000 :: Int)))
```

```text
+++ OK, passed 10000 tests.
```

Diez mil pruebas (`withMaxSuccess` cambia las cien de siempre), y ni una ha fallado. QuickCheck empieza con datos pequeños y los va agrandando poco a poco. Con lo que trae por defecto, sus `Int` nunca pasan de 99. Un fallo que solo aparece con números grandes no lo va a encontrar.

### 4 · Las leyes, a prueba

En el capítulo 14, la igualdad de fracciones rompía una ley. En el 20, la instancia tramposa de `Par` rompía otra. Las dos compilaban: GHC no comprueba las leyes. QuickCheck tampoco las demuestra, pero las pone a prueba en un momento.

```text
data Par a = Par a a deriving (Show, Eq)

instance Functor Par where
  fmap f (Par x y) = Par (f y) (f x)

instance Arbitrary a => Arbitrary (Par a) where
  arbitrary = Par <$> arbitrary <*> arbitrary

prop_fmapId :: Par Int -> Bool
prop_fmapId p = fmap id p == p

main :: IO ()
main = quickCheck prop_fmapId
```

QuickCheck sabe fabricar enteros y listas, pero no pares: `Par` es nuestro. La instancia de **`Arbitrary`** se lo enseña: un par al azar son dos datos al azar, juntados con `<$>` y `<*>`, los del capítulo 20. Los generadores de QuickCheck también son un `Applicative`. Y `deriving Show` hace falta para que pueda escribir el contraejemplo.

```text
*** Failed! Falsified (after 2 tests):
Par (-1) 1
```

Esta vez no ha encogido nada: con un tipo nuestro, QuickCheck no sabe cómo simplificarlo si no se lo decimos (apartado 6). Aun así, el fallo se ve:

```haskell
data Par a = Par a a deriving (Show, Eq)

instance Functor Par where
  fmap f (Par x y) = Par (f y) (f x)

prop_fmapId :: Par Int -> Bool
prop_fmapId p = fmap id p == p

main :: IO ()
main = print (fmap id (Par 0 1), prop_fmapId (Par 0 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-3.json","config":{"etiqueta":"la primera ley","idea":"fmap id tendría que dejar el par como estaba. Mira qué hace la instancia con los dos números.","titulo":"fmap id con el par tramposo"}}
```

`(Par 1 0,False)`. `fmap id` le da la vuelta al par, y la primera ley dice que no debería hacer nada.

Las fracciones del capítulo 14, con su `==` de productos cruzados, y la ley transitiva: si a = b y b = c, entonces a = c.

```text
data Fraccion = Fraccion Int Int deriving Show

instance Eq Fraccion where
  Fraccion a b == Fraccion c d = a * d == b * c

instance Arbitrary Fraccion where
  arbitrary = Fraccion <$> arbitrary <*> arbitrary

prop_trans :: Fraccion -> Fraccion -> Fraccion -> Property
prop_trans a b c = (a == b && b == c) ==> a == c

main :: IO ()
main = quickCheck prop_trans
```

```text
*** Failed! Falsified (after 2 tests):
Fraccion 1 1
Fraccion 0 0
Fraccion (-1) 1
```

1/1 = 0/0 y 0/0 = −1/1, pero 1/1 no es −1/1. El culpable, como en el capítulo 14, es el `Fraccion 0 0` del medio: con denominador 0, todos los productos cruzados dan 0. Con cincuenta semillas, QuickCheck la tumba 43 veces, y en todas la fracción del medio tiene denominador 0. Las otras 7 se rinde, por una razón que verás en el ejercicio 8.

### 5 · La grieta del 22

Por fin, `palabras`. Esta `limpia2` es más corta que la del capítulo 22: solo mira las letras de la a a la z, en minúscula o en mayúscula. ¿Da lo mismo?

```text
import Data.Char (isAlpha, toLower)
import Test.QuickCheck

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

limpia2 :: Char -> Char
limpia2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

palabras2 :: String -> [String]
palabras2 texto = words (map limpia2 texto)

prop_igual :: String -> Bool
prop_igual t = palabras t == palabras2 t

main :: IO ()
main = quickCheck prop_igual
```

```text
*** Failed! Falsified (after 6 tests and 3 shrinks):
"\15034"
```

Un texto de un solo carácter, el número 15034: `show` escribe así los caracteres que no son ASCII. Es un carácter chino. `isAlpha` dice que es una letra, y `limpia` lo deja; `limpia2` lo cambia por un espacio. QuickCheck elige uno de cada cuatro caracteres entre todos los de Unicode, y por eso encuentra lo que tú no habrías tecleado. En español, el fallo está mucho más cerca:

```haskell
import Data.Char (isAlpha, toLower)

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

limpia2 :: Char -> Char
limpia2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

palabras2 :: String -> [String]
palabras2 texto = words (map limpia2 texto)

main :: IO ()
main = print (palabras "ñu", palabras2 "ñu")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/23-quickcheck-4.json","config":{"etiqueta":"la ñ","idea":"Las dos limpias con la misma palabra. Fíjate en lo que hace cada una con la ñ.","titulo":"El ñu, con las dos limpias","entera":true}}
```

`(["\241u"],["u"])`. El `\241` es la ñ, escrita por `show` con su número, como el 15034 de antes. La vieja deja la ñ; la nueva la cambia por un espacio y se queda con la `u`.

La propiedad no dice cuál de las dos está bien. Dice que **no hacen lo mismo**, y te da el caso para verlo. Aquí, la buena es la vieja: `limpia2` se queda en el cajón, y `prop_igual` se queda en el proyecto, para el próximo cambio.

::::{div}
:class: afondo
### 6 · Dentro de QuickCheck

**Lo que fabrica.** `collect` apunta cada caso en una lista, y al final QuickCheck dice cuántos ha habido de cada clase. Con la longitud de las listas:

```text
main :: IO ()
main = quickCheck (\xs -> collect (length xs) (prop_dosVeces xs))
```

```text
+++ OK, passed 100 tests:
 6% 0
 6% 11
 4% 19
 4% 4
…
```

Listas de todos los tamaños, de la vacía a varias decenas de vagones. QuickCheck va subiendo un **tamaño** de prueba en prueba, de 0 a 99: es lo que acota los `Int` del apartado 3 y la longitud de estas listas.

**Generadores a medida.** Un generador es un dato de tipo `Gen a`, y `Gen` es una mónada: se puede escribir con `do`, como en el capítulo 21. Estas fracciones tienen el numerador y el denominador entre 0 y 2:

```text
pequena :: Gen Fraccion
pequena = do
  a <- elements [0, 1, 2]
  b <- elements [0, 1, 2]
  return (Fraccion a b)

main :: IO ()
main = quickCheck (forAll pequena (\a -> forAll pequena (\b -> forAll pequena (\c ->
         (a == b && b == c) ==> a == c))))
```

`elements` elige uno de la lista, y `forAll` usa ese generador en lugar del de `Arbitrary`.

```text
*** Failed! Falsified (after 5 tests):
Fraccion 1 1
Fraccion 0 0
Fraccion 0 1
```

**Enseñar a encoger.** `shrink` da, para un dato, una lista de datos más simples para probar. Para un par: los pares que salen de encoger sus dos números, con el `shrink` que QuickCheck ya tiene para las parejas:

```text
instance Arbitrary a => Arbitrary (Par a) where
  arbitrary = Par <$> arbitrary <*> arbitrary
  shrink (Par x y) = [Par a b | (a, b) <- shrink (x, y)]
```

```text
*** Failed! Falsified (after 3 tests and 3 shrinks):
Par 0 1
```

Ahora sí: el par más simple que se puede girar y notarlo. A veces sale `Par 1 0`, que es igual de simple.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| La propiedad | `prop_girar xs ys = …`, una función que da `Bool` | `def prop_girar(xs, ys): return …`, igual | Un enunciado: `alReves (xs ++ ys) = alReves xs ++ alReves ys` |
| Probarla con datos al azar | `quickCheck prop_girar` | A mano: un bucle con `random` | No viene en Lean: lo trae el paquete Plausible |
| Encoger el contraejemplo | QuickCheck lo hace solo | El bucle da el primero que falla, sin encoger | — |
| Comprobar el contraejemplo | `prop_girar [0] [1]` da `False` | `prop_girar([0], [1])` da `False` | `#eval` de los dos lados da `false` |
| Demostrar la buena | A mano, con igualdades (capítulo 10) | No se puede | `induction` y `simp`; con la falsa, se queda un objetivo sin resolver |

Comprobado con GHC 9.14.2 y QuickCheck 2.19, Python 3.13 (solo la biblioteca estándar) y Lean 4.36 sin paquetes. Python también tiene una biblioteca que prueba al azar y encoge, Hypothesis, que no se ha usado aquí.
:::

## Conexiones

- **Historia.** Koen Claessen y John Hughes empezaron QuickCheck en 1998, casi por diversión, en la Universidad Chalmers de Gotemburgo, y lo publicaron en el congreso ICFP de 2000, en Montreal. En 2010 recibió el premio al artículo más influyente de aquel congreso. El original eran unas trescientas líneas de Haskell, y la idea se ha copiado en decenas de lenguajes: proptest en Rust, Hypothesis en Python.
- **Probar y demostrar.** Edsger Dijkstra lo dejó escrito en sus *Notes on Structured Programming* (1970): probar un programa puede enseñar que tiene errores, pero nunca que no los tiene. QuickCheck no lo contradice. Busca errores muy bien, como el apartado 2, y a veces no ve nada, como el apartado 3. Que no los tiene solo lo dice una demostración, como las del capítulo 10.
- **Matemáticas.** Euler conjeturó en 1769 que, para sumar una potencia quinta, hacen falta al menos cinco potencias quintas. Duró casi doscientos años. En 1966, L. J. Lander y T. R. Parkin la tumbaron con una búsqueda por ordenador, y su artículo tenía cinco líneas: 27⁵ + 84⁵ + 110⁵ + 133⁵ = 144⁵. Un solo contraejemplo, encontrado por una máquina, como los de QuickCheck.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/pruebas","texto":"La maestra que pedía «haz la prueba»: allí, proptest prueba una propiedad con mil casos al azar, como quickCheck aquí."},
{"libro":"c","ruta":"/capitulos/pruebas","texto":"Mil parejas al azar cazan un desbordamiento en punto_medio que las pruebas escritas a mano no veían. Justo lo que QuickCheck no ve con sus Int pequeños."},
{"libro":"python","ruta":"/capitulos/probar-y-depurar","texto":"El puente y los camiones: allí cada prueba es un caso escrito a mano con su resultado esperado. Aquí, los casos los elige QuickCheck."}
]}
```

## La grieta

Todo lo que ha probado QuickCheck en este capítulo son funciones puras: con el mismo dato dan siempre lo mismo, y por eso un contraejemplo se puede repetir y encoger. Pero un programa grande hace varias cosas a la vez. Si dos partes sacan dinero de la misma hucha del capítulo 22 al mismo tiempo, el resultado puede depender de cuál llegue antes.

¿Cómo se hacen varias cosas a la vez sin que se pisen?

## Ejercicios

1. **Predice.** ¿Pasa `quickCheck (\xs -> alReves xs == xs)`? Si no, ¿cuál será el contraejemplo encogido?

2. **Longitudes.** Escribe una propiedad que diga que la longitud de `xs ++ ys` es la suma de las longitudes. ¿Pasa?

3. **Ordenar.** Con `sort` de `Data.List` y esta función:

   ```text
   ordenada :: [Int] -> Bool
   ordenada (x : y : zs) = x <= y && ordenada (y : zs)
   ordenada _            = True
   ```

   escribe la propiedad «`sort` da una lista ordenada». ¿Pasa? ¿Pasaría también si `sort` fuera `\_ -> []`? ¿Qué le falta a la propiedad?

4. **La ñ.** ¿Qué dan `palabras "Año nuevo"` y `palabras2 "Año nuevo"`?

5. **Un cuadrado.** ¿Pasa `quickCheck (\n -> n * n >= (0 :: Int))`? ¿Es verdad para cualquier `Int`? Prueba con `3037000500 * 3037000500`.

6. **La segunda ley.** Para el `Par` tramposo, escribe `fmap ((+ 1) . (* 2)) p == fmap (+ 1) (fmap (* 2) p)` como propiedad. ¿La rompe también? ¿Con qué pares falla?

::::{div}
:class: afondo
7. **Encoger sin `shrink`.** El `shrink` del apartado 6 usa el de las parejas. Escríbelo sin él, con dos listas por comprensión: una que encoja el primer número y otra el segundo. ¿Qué contraejemplo da ahora `prop_fmapId`?

8. **Se rinde.** Con este generador de fracciones con denominador entre 1 y 10:

   ```text
   positiva :: Gen Fraccion
   positiva = do
     a <- arbitrary
     b <- choose (1, 10)
     return (Fraccion a b)
   ```

   ¿Qué dice QuickCheck de la ley transitiva con `forAll positiva`? ¿Por qué no es un `OK`?
::::

## Solucionario

1. No pasa:

   ```text
   *** Failed! Falsified (after 6 tests and 2 shrinks):
   [0,1]
   ```

   A veces sale `[1,0]`. La lista vacía y las de un vagón son iguales al revés, así que hacen falta dos vagones distintos. `[0,1]` es lo más simple: dos vagones, con los dos números más simples que se distinguen.

2. Pasa las cien:

   ```text
   prop_longitud :: [Int] -> [Int] -> Bool
   prop_longitud xs ys = length (xs ++ ys) == length xs + length ys
   ```

3. `prop_ordena xs = ordenada (sort xs)` pasa las cien. Con `\_ -> []` también pasaría: la lista vacía está ordenada. Le falta decir que `sort` no pierde ni inventa vagones. Por ejemplo, que la longitud no cambia, o que cada número aparece las mismas veces.

4. `["a\241o","nuevo"]` y `["a","o","nuevo"]` (el `\241` es la ñ): `limpia2` cambia la ñ por un espacio y parte la palabra en dos.

5. Pasa las cien, y es falsa: `3037000500 * 3037000500` da `-9223372036709301616`. Con `Int`, la multiplicación se sale de lo que cabe y da la vuelta a los negativos. QuickCheck no lo ve porque sus `Int` no pasan de 99.

6. También la rompe. Con `Par 0 1`, el lado izquierdo da `Par 3 1` y el derecho, `Par 1 3`: cada `fmap` le da la vuelta, y la derecha se la da dos veces. Falla con cualquier par de números distintos.

::::{div}
:class: afondo
7. Con las dos listas:

   ```text
   shrink (Par x y) = [Par a y | a <- shrink x] ++ [Par x b | b <- shrink y]
   ```

   Encoge un número cada vez, y con cincuenta semillas vuelve a acabar siempre en `Par 0 1` o en `Par 1 0`.

8. `*** Gave up! Passed only 1 test; 1000 discarded tests.` Con números al azar casi nunca salen tres fracciones iguales, así que `==>` descarta casi todos los casos. Al llegar a mil descartados, QuickCheck se rinde. No es un `OK`: con un solo caso de verdad, no ha probado nada. Para esta ley haría falta un generador que fabrique a propósito fracciones iguales.
::::
