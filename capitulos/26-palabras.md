---
title: "Proyecto: contar palabras"
subtitle: Las cabras de Sancho
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Es de noche, en el capítulo XX de la primera parte del *Quijote*. Suenan unos golpes que nadie sabe qué son, y Sancho, muerto de miedo, cuenta un cuento para pasar el rato. El pastor Lope Ruiz tiene que cruzar el Guadiana con su rebaño, y el único barco que encuentra es *tan pequeño que solamente podían caber en él una persona y una cabra*. El pescador pasa una cabra, vuelve, pasa otra…

Sancho avisa a su amo: *Tenga vuestra merced cuenta en las cabras que el pescador va pasando, porque si se pierde una de la memoria, se acabará el cuento.* Don Quijote se impacienta: *Haz cuenta que las pasó todas*, que de una en una *no acabarás de pasarlas en un año*. Sancho le pregunta cuántas han pasado. Don Quijote no lo sabe, y el cuento se acaba ahí.

Contar es eso: no perder ni una cabra. Y si el barco solo lleva una cada vez, se tarda muchísimo.

## La pregunta

El contador de palabras ha salido en los capítulos 22, 23 y 25, siempre con textos de juguete. Ahora le toca al *Quijote* entero: más de dos millones de caracteres.

¿Cuántas palabras tiene, cuántas distintas y cuáles salen más? Y una condición: la respuesta tiene que ser **la misma**, letra por letra, que la de los libros de C y de Rust, que cuentan el mismo texto con las mismas reglas.

## La idea

:::{important} Las piezas de antes, un libro de verdad y la cuenta exacta
El programa son las piezas de los capítulos anteriores: las funciones puras del capítulo 22 cuentan, y `IO` solo lee el archivo y escribe el resultado.

Para fiarse de la cuenta hay dos pruebas: que salga lo mismo que en C y en Rust, y que QuickCheck (capítulo 23) no encuentre un texto en el que se pierda una cabra. Y para que no tarde un año, se mide (capítulo 25) y se cambia lo que cuesta: **cómo se guarda el texto**.
:::

## Construcción

### 1 · El texto y las reglas

El texto es `textos/quijote.txt`, el mismo archivo en todos los libros de la colección. Es la edición de [Project Gutenberg](https://www.gutenberg.org/ebooks/2000) (eBook n.º 2000), de dominio público, sin las notas de Project Gutenberg del principio y del final. Ocupa 2 168 288 bytes en UTF-8: 37 671 líneas y 2 110 705 caracteres.

Las reglas son las mismas en todos los libros:

- **Letra**: de la `a` a la `z`, de la `A` a la `Z`, y las letras con tilde, diéresis o virgulilla: `á`, `Ñ`, `ü`…
- **Palabra**: un trozo de letras seguidas. Todo lo demás corta: espacios, signos, guiones, rayas, números.
- **Minúsculas**: `Que` y `que` son la misma palabra. Las tildes se conservan: `está` y `esta` son dos.
- **Orden**: de más a menos veces; si dos empatan, en orden alfabético.
- **Salida**: `N palabras, M distintas` y las diez primeras, cada una con sus veces en siete columnas.

`isAlpha` y `toLower`, de `Data.Char`, conocen todas las letras de Unicode. En este texto dan justo esas reglas: comprobado con cada uno de sus 2 110 705 caracteres. (`isAlpha` es lo mismo que `isLetter`, otra función de `Data.Char`.) Así que `limpia` es la del capítulo 22, y la cuenta, la del 15:

```haskell
import Data.Char (isAlpha, toLower)
import qualified Data.Map as Map

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

cuenta :: [String] -> Map.Map String Int
cuenta []       = Map.empty
cuenta (p : ps) = Map.insertWith (+) p 1 (cuenta ps)

main :: IO ()
main = print (Map.toList (cuenta (words (map limpia "¡Ya, ya!"))))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/26-palabras-1.json","config":{"etiqueta":"una frase","idea":"Los signos se vuelven espacios y la Y, una y. Después words corta, y cuenta apunta cada palabra en el Map.","titulo":"¡Ya, ya!"}}
```

`[("ya",2)]`: dos cabras, y ninguna perdida.

### 2 · El programa

`Palabras.hs` es el del capítulo 22 con una función más, `primeras`, que ordena:

```text
module Palabras (palabras, frecuencias, primeras) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

-- las letras, en minúscula; todo lo demás, un espacio
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

frecuencias :: [String] -> Map.Map String Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]

-- de más a menos veces; si empatan, en orden alfabético
primeras :: Int -> Map.Map String Int -> [(String, Int)]
primeras k m = take k (sortOn (\(p, n) -> (Down n, p)) (Map.toList m))
```

- `sortOn f`, de `Data.List`, ordena una lista según lo que da `f` con cada elemento.
- `Down n`, de `Data.Ord`, le da la vuelta al orden: el número más grande va primero. Con el par `(Down n, p)`, si dos palabras salen las mismas veces, decide la palabra.

`Main.hs` lee el archivo y escribe. `printf`, de `Text.Printf`, escribe como el de C: `%7d` es un número en siete columnas.

```text
module Main (main) where

import qualified Data.Map.Strict as Map
import Text.Printf (printf)
import Palabras (frecuencias, palabras, primeras)

main :: IO ()
main = do
  texto <- readFile "quijote.txt"
  let ps = palabras texto
      m  = frecuencias ps
  printf "%d palabras, %d distintas\n" (length ps) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n p) (primeras 10 m)
```

La ficha `contar.cabal` es la del capítulo 22, con `quijote.txt` en la carpeta del proyecto.

:::{tip} Predice
¿Cuántas palabras crees que tiene el *Quijote*? ¿Y cuál es la que más sale?
:::

```text
$ cabal run -v0 contar
383633 palabras, 22943 distintas
  20769 que
  18410 de
  18272 y
  10492 la
   9876 a
   8285 en
   8265 el
   6346 no
   4769 los
   4752 se
```

383 633 palabras, y `que` sale 20 769 veces: más de una de cada veinte. `diff` compara esta salida con la de los programas de C y de Rust, y no encuentra ni una diferencia.

### 3 · Leer en UTF-8

`readFile` convierte los bytes del archivo en caracteres según la configuración de la terminal. Casi siempre es UTF-8, pero no siempre. Con `LC_ALL=C`, la terminal más básica de Unix, solo entiende ASCII:

```text
$ LC_ALL=C cabal run -v0 contar
contar: Uncaught exception ghc-internal:GHC.Internal.IO.Exception.IOException:

quijote.txt: hGetContents: invalid argument (cannot decode byte sequence starting from 195)
```

El byte 195 (`0xC3`) es el primero de `á`, `é`, `ñ` y las demás letras con tilde en UTF-8. Sin UTF-8, `readFile` no sabe qué hacer con él y para.

El arreglo es decir en el programa cómo está escrito el archivo, en lugar de fiarse de la terminal. `openFile` abre el archivo, `hSetEncoding` le pone la codificación y `hGetContents` lo lee, todo de `System.IO`:

```text
  h <- openFile "quijote.txt" ReadMode
  hSetEncoding h utf8
  texto <- hGetContents h
```

Con este cambio, el programa da la misma salida también con `LC_ALL=C`.

### 4 · ¿Está bien contado?

Que salga lo mismo que en C y en Rust es una prueba fuerte, pero de un solo texto. QuickCheck (capítulo 23) prueba muchos. Los textos se fabrican con letras y signos del castellano:

```text
texto :: Gen String
texto = listOf (elements "aAáÁñÑ ,.¡!-\n")
```

La primera propiedad compara la cuenta con el `Map` con la cuenta lenta del capítulo 25, la que recorre las palabras una vez por cada palabra distinta. No hay manera más sencilla de contar, y por eso sirve de referencia:

```text
cuentaLenta :: [String] -> Map.Map String Int
cuentaLenta ps = Map.fromList [ (p, length (filter (== p) ps)) | p <- nub ps ]

prop_exacta :: Property
prop_exacta = forAll texto (\t -> frecuencias (palabras t) == cuentaLenta (palabras t))
```

La segunda dice que no se pierde ninguna cabra: la suma de las cuentas es el número de palabras.

```text
prop_total :: Property
prop_total = forAll texto (\t -> sum (Map.elems (frecuencias (palabras t))) == length (palabras t))
```

```text
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
```

Y lo mismo con 50 semillas distintas: las dos pasan siempre.

`prop_total` sirve para algo más. `Main.hs` usa `ps` dos veces, para `length` y para `frecuencias`. Mientras una de las dos no ha terminado, la lista de las 383 633 palabras se queda entera en memoria: es la pereza que sale cara del capítulo 18. Si la suma de las cuentas es el número de palabras, el programa puede usar la suma:

```text
  let m = frecuencias (palabras texto)
  printf "%d palabras, %d distintas\n" (sum (Map.elems m)) (Map.size m)
```

La salida es la misma, y `+RTS -s` (capítulo 18) dice cuánto ocupa a la vez: 35 MB antes, 5 MB ahora. La propiedad deja hacer el cambio sin miedo.

### 5 · ¿Cuánto tarda?

Compilado con Cabal, que optimiza con `-O1` (capítulo 25), el programa tarda 0,48 segundos. En el mismo tipo de máquina, el programa de C tarda 29 milésimas y el de Rust, 27, contando desde el texto ya leído.

¿Dónde está la diferencia? Un `String` es una lista de caracteres (capítulo 6): cada letra va en su propia pieza, con su enlace a la siguiente. Es el barco de Sancho, una cabra cada vez. El paquete `text`, que viene con GHC, tiene el tipo **`Text`**: el texto entero en un solo bloque de memoria, como en C y en Rust.

El cambio es pequeño, porque `Data.Text` tiene sus propias `words`, `map` y `readFile`:

```text
import qualified Data.Text as T

palabras :: T.Text -> [T.Text]
palabras texto = T.words (T.map limpia texto)
```

`frecuencias` y `primeras` solo cambian `String` por `T.Text` en sus tipos. En `Main.hs`, el texto se lee con `Data.Text.IO.Utf8`, que lee siempre en UTF-8, sin preguntar a la terminal, y `T.unpack` convierte cada palabra a `String` para `printf`. En `contar.cabal`, `text ^>=2.1` se añade al `build-depends`.

La salida es la misma, también con `LC_ALL=C`. Medianas de siete veces en la máquina de pruebas, con `+RTS -s`:

| versión | tiempo | memoria reservada en total | memoria ocupada a la vez |
|---|---|---|---|
| `String`, con `length ps` | 0,61 s | 769 MB | 35,0 MB |
| `String`, con la suma de las cuentas | 0,48 s | 771 MB | 5,1 MB |
| `Text` | 0,19 s | 251 MB | 3,6 MB |

Con `Text`, dos veces y media más rápido. Leer el archivo es lo de menos: una milésima. Pero sigue tardando unas seis veces más que C y Rust. No es el único barco pequeño: C y Rust guardan las palabras en tablas hash, y el `Map` es un árbol (capítulo 15), que compara cada palabra nueva con varias de las que ya tiene. El perfilador (capítulo 25) reparte el tiempo de la versión con `Text` casi a medias: partir el texto en palabras, y meterlas en el `Map`.

::::{div}
:class: afondo
### 6 · Dos barcos

Con dos procesadores, se pueden pasar las cabras en dos barcos: cada hilo (capítulo 24) cuenta una mitad del texto, y al final se juntan las dos cuentas.

Cortar justo por la mitad puede partir una palabra en dos. Por eso `mitades` corta por la mitad y pasa a la primera mitad las letras que siguen al corte (`T.span isAlpha` las separa):

```text
mitades :: T.Text -> (T.Text, T.Text)
mitades texto = (T.append a resto, b')
  where
    (a, b) = T.splitAt (T.length texto `div` 2) texto
    (resto, b') = T.span isAlpha b
```

QuickCheck lo prueba: con cualquier texto y cualquier punto de corte, contar las dos partes y juntarlas da lo mismo que contar todo. Con este corte, la propiedad pasa con las 50 semillas. Con el corte justo, sin mover las letras, falla con las 50. Un contraejemplo:

```text
*** Failed! Falsified (after 5 tests):
"\n\193\241"
2
```

El texto es `"\nÁñ"` (`print` escribe la `Á` y la `ñ` con sus números, como en el capítulo 23), y el corte, después del segundo carácter: `Áñ` se cuenta como dos palabras, `á` y `ñ`.

El programa con dos hilos:

```text
main :: IO ()
main = do
  texto <- T.readFile "quijote.txt"
  let (a, b) = mitades texto
  caja <- newEmptyMVar
  _ <- forkIO (evaluate (force (cuenta a)) >>= putMVar caja)
  mb <- evaluate (force (cuenta b))
  ma <- takeMVar caja
  let m = Map.unionWith (+) ma mb
  printf "%d palabras, %d distintas\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n (T.unpack p)) (primeras 10 m)
```

- `cuenta t` es `frecuencias (palabras t)`.
- El hilo nuevo cuenta la primera mitad y deja el `Map` en la `MVar`; `main` cuenta la segunda mientras tanto.
- `evaluate (force …)` es la lección del capítulo 25. Sin ella, el hilo dejaría en la caja el encargo sin hacer, y la cuenta la haría `main` al escribir: un solo barco.
- `Map.unionWith (+)` junta los dos `Map` y suma las cuentas de las palabras que están en los dos.

En `contar.cabal`, el programa lleva `ghc-options: -threaded -with-rtsopts=-N2`: hilos de verdad, en dos procesadores. La salida es la misma, y tarda 0,125 segundos en lugar de 0,19: una vez y media más rápido, no dos. El programa de Rust, con dos hilos, también se queda lejos de la mitad: de 26 a 16 milésimas. Leer el archivo, juntar las cuentas y ordenarlas lo hace un solo hilo.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Leer el archivo en UTF-8 | `Data.Text.IO.Utf8.readFile`, o `hSetEncoding h utf8` | `open("quijote.txt", encoding="utf-8")` | `IO.FS.readFile` |
| ¿Es una letra? | `isAlpha`: todas las de Unicode | `str.isalpha`: todas las de Unicode | `Char.isAlpha`: solo las de ASCII |
| Contar | `Map.fromListWith (+)` | `collections.Counter` | `Std.HashMap` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Python da la misma salida, en 0,28 segundos. En Lean, `'á'.isAlpha` es `false`: `está` se queda en `est`, y con su `isAlpha` y su `toLower` salen 410 289 palabras y 20 208 distintas. Escribiendo a mano la regla de letra y la de minúscula, sale lo mismo que en los otros. Con `lean --run`, que interpreta el programa, tarda unos 30 segundos.
:::

## Conexiones

- **La ley de Zipf.** George Kingsley Zipf, filólogo de Harvard, la describió en *The Psycho-Biology of Language* (1935) y volvió sobre ella en *Human Behavior and the Principle of Least Effort* (1949): en un texto, la segunda palabra más frecuente sale más o menos la mitad de veces que la primera, la tercera un tercio, y así. Unas pocas palabras salen muchísimo y la mayoría, casi nada. El ejercicio 8 lo comprueba con el *Quijote*.
- **Project Gutenberg.** Es una biblioteca de libros de dominio público, gratuita y hecha por voluntarios. El *Quijote* de este capítulo es su transcripción de Joaquín Cuenca Abela y un voluntario anónimo.
- **Cervantes, 1605 y 1615.** Las dos partes del *Quijote* salieron con diez años de diferencia, y el archivo las tiene las dos. El cuento de las cabras está en la primera.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"c","ruta":"/capitulos/palabras","texto":"El mismo Quijote y la misma salida, con una tabla hash hecha a mano que se duplica cuando se llena, y Valgrind para comprobar que se libera cada reserva."},
{"libro":"rust","ruta":"/capitulos/palabras","texto":"El programa de C traducido a Rust en dieciocho líneas, con la misma salida. También cuenta con dos hilos, cortando sin partir una palabra, como en el apartado 6."},
{"libro":"cpp","ruta":"/capitulos/palabras","texto":"El retablo de maese Pedro: el mismo Quijote y la misma salida, con string_view para contar sin copiar las palabras."}
]}
```

## La grieta

El contador ya lee un libro entero, da las mismas cuentas que C y Rust, y QuickCheck no ha encontrado un texto en el que pierda una cabra. Pero todo lo que hace es contar: el texto entra como datos y sale como números.

Las matemáticas de la pizarra son otra cosa: expresiones que se transforman en otras expresiones. Los `data` del capítulo 11 y los árboles del 13 sirven para escribir `x² · sen x` como un dato. ¿Puede un programa derivarlo, como en la pizarra, y simplificar lo que sale?

## Ejercicios

1. **Predice.** ¿Quién sale más veces en el texto: `quijote` o `sancho`? Escribe la línea que lo comprueba con el `Map` del apartado 2.

2. **Sin minúsculas.** Si `limpia` no pasa las letras a minúsculas, ¿hay más palabras distintas o menos? ¿Cuántas veces salen entonces `que` y `Que`?

3. **Al revés.** Si `primeras` ordena con `sortOn snd`, ¿qué palabra sale la primera? ¿Por qué esa, si hay miles que salen una sola vez?

4. **Una sola vez.** ¿Cuántas palabras salen una sola vez en todo el *Quijote*? Escríbelo con `Map.filter`.

5. **La más larga.** ¿Cuál es la palabra más larga del texto, y cuántas letras tiene?

6. **`Data.Text.IO` a secas.** Si la versión con `Text` lee con `Data.Text.IO.readFile` en lugar de `Data.Text.IO.Utf8.readFile`, ¿qué pasa con `LC_ALL=C`?

::::{div}
:class: afondo
7. **El corte justo.** Si el *Quijote* se corta justo por la mitad, sin mover letras, ¿qué cuentas salen? ¿Qué palabra se parte?

8. **Zipf.** Si la ley de Zipf se cumpliera al pie de la letra, el puesto de una palabra por sus veces daría siempre lo mismo. Calcula ese producto del puesto 2 al 1000. ¿Entre qué valores se queda? ¿Y en el puesto 1?
::::

## Solucionario

1. `quijote`, por poco: 2241 veces, frente a 2174 de `sancho`.

   ```text
   print (Map.lookup "quijote" m, Map.lookup "sancho" m)
   ```

2. Más: 24 484 distintas en lugar de 22 943, porque `Que` y `que`, `Sancho` y `sancho`, cuentan aparte. `que` sale 20 668 veces y `Que`, 101: entre las dos, las 20 769 de antes.

3. `abades`. `sortOn snd` pone primero las que salen menos, y entre las que salen una sola vez, deja el orden que traían. `Map.toList` las da en orden alfabético, y la primera que sale una vez es `abades`. `sortOn` no desordena los empates.

4. 11 151, casi la mitad de las palabras distintas:

   ```text
   print (Map.size (Map.filter (== 1) m))
   ```

5. `bienintencionadamente`, con 21 letras. No hay otra tan larga.

6. Falla igual que `readFile`: *cannot decode byte sequence starting from 195*. `Data.Text.IO.readFile` también pregunta a la terminal cómo está escrito el archivo; solo `Data.Text.IO.Utf8` lee siempre en UTF-8.

::::{div}
:class: afondo
7. 383 634 palabras y 22 944 distintas: una más de cada. La mitad cae en el carácter 1 055 352, en medio de `desapercebido`, que se cuenta como `desa` y `percebido`. `desa` ya salía en el texto (es «de esa»), así que gana una vez; `percebido` es una palabra distinta nueva.

8. Del puesto 2 al 1000, el producto se queda entre 35 640 y 57 855: no es constante, pero tampoco se aleja mucho. El puesto 1, `que`, da 20 769, muy por debajo. Zipf es una ley aproximada, y en las primeras palabras de un texto se cumple peor.
::::
