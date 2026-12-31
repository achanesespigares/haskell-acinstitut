# Erratas del original en español

Lo que han visto los seis revisores de la edición en inglés (31·XII·2026) al comprobar cada afirmación ejecutándola con GHC 9.14.2, Cabal 3.18, QuickCheck 2.19, Lean 4.36 y Python 3.13. El español no se ha tocado: lo decide Tony.
En inglés están ya corregidas (ver `en/diferencias.txt`), salvo las que dicen «en inglés, igual».

## Las que más importan

- `capitulos/07-map-filter.md`, apartado 7. «`filter (< 5) [1 ..]` escribe `[1,2,3,4` y se queda ahí para siempre». En GHCi y con `runghc`, sí. Compilado con `ghc` y ejecutado en una terminal **no escribe nada**: la salida se guarda hasta el final de la línea, que no llega. La comprobación `07-map-filter-b.hs` no lo ve porque pone `hSetBuffering stdout NoBuffering`. Basta con decir «en GHCi».
- `capitulos/15-map-set.md`, ejercicio 3. «Con `cuenta` o con `letras`…, contar las letras de «abracadabra»». Con `cuenta` no compila: es de tipo `[String] -> …`, y «abracadabra» es un `[Char]` (`GHC-83865`). Hay que cambiar `String` por `Char` en su firma. Y `letras` está en un «A fondo»: quien siga la ruta base solo tiene `cuenta`.
- `capitulos/17-infinitas.md`, apartado 3. «Del rollo salen justo cuatro números». Salen cinco: `zip` mira primero la primera lista, fabrica el 5 y entonces ve que no quedan letras. Lo enseña el paso 10 del visualizador de encima. Con `zip "hola" [1 ..]` sí saldrían cuatro.
- `capitulos/17-infinitas.md`, apartado 5, la criba. «Cada número… tiene que pasar por todos los filtros de los primos anteriores»: solo los primos. Un compuesto se para en el primer filtro que lo divide (el 4, el 6, el 8 y el 10 solo se prueban con el 2).
- `capitulos/22-modulos.md`, apartado 6 y respuesta 7. «Ninguna hucha de ningún programa tendrá un saldo negativo». Con números enormes sí, porque `Int` da la vuelta: `cuantoHay (mete 1 (mete maxBound vacia))` escribe `-9223372036854775808`. Bastaría «mientras las cuentas quepan en un `Int`», o usar `Integer`.
- `capitulos/23-quickcheck.md`, apartado 4. «Con denominador 0, todos los productos cruzados dan 0». Hace falta que también el numerador sea 0: `Fraccion 1 0 == Fraccion 2 1` da `False`. La fracción del medio es siempre `Fraccion 0 0` (comprobado con 2000 semillas).
- `capitulos/23-quickcheck.md`, apartado 3. `withMaxSuccess` está anticuado en QuickCheck 2.19, la versión que pide el propio capítulo: funciona, pero GHC avisa (`Use withNumTests instead`), y el libro no lo dice. En inglés, igual.
- `capitulos/24-stm.md`, apartado 2. «Tendría que dar 200 000, y nunca da lo mismo»: las dos primeras salidas que se enseñan son iguales (138732).
- `capitulos/26-palabras.md`, apartado 5. El perfilador reparte el tiempo «casi a medias» entre partir el texto y el `Map`. Medido aquí con cuatro opciones de perfil, tres veces cada una: entre el 60 y el 71 % es del `Map`, y entre el 23 y el 36 %, de partir el texto.

## Datos y cuentas

- `capitulos/01-ghci.md`, solución 7. «Como Python o C, el programa se pararía en la división». En C es comportamiento indefinido: con gcc se para sin optimizar, y con `-O2` escribe 6 y termina bien.
- `capitulos/02-nombres.md`, apartado 6. `2 * siguiente()` da 2 solo si `cuenta` vuelve a 0 antes. Escrito detrás de la otra línea, da 6.
- `capitulos/03-tipos.md`, tabla de tipos. `Char` es «una letra», y uno de los ejemplos es `'?'`. En la tabla de `round` no se dice que a mitad de camino va al par: `round 2.5` da 2 (en inglés, igual).
- `capitulos/06-listas.md`, Biología. La maquinaria de la célula no recorre la cadena desde un extremo para llegar a un gen: se une cerca de él. Lo que hace base a base, en un sentido y sin saltar, es leerlo (de memoria).
- `capitulos/08-plegar.md`, tabla, «Restas». Con Lean sale 2 y −6 solo con `Int`. Con `Nat`, que es lo que toma si no se dice nada, sale 1 y 0.
- `capitulos/08-plegar.md`, apartado 5. Los 600 MB y los 44 KB son datos vivos (`maximum residency`). Lo que ocupa el programa es 1159 y 6 MB: unas 190 veces menos, no diez mil (en inglés, igual). Y «menos de cinco segundos» (solución 7) depende de la máquina.
- `capitulos/08-plegar.md` y `capitulos/18-cara.md`. Con GHC 9.14, `foldl'` ya está en el `Prelude`: `import Data.List (foldl')` sobra, y con `-Wall` GHC lo dice (en inglés, igual).
- `capitulos/08-plegar.md`, recuadro «Dos formas de plegar». «Con otras cuentas, no»: con el producto también dan lo mismo.
- `capitulos/10-demostrar.md`, apartado 6. GHC no lleva la regla `map/map` tal cual, sino varias que consiguen lo mismo (`-ddump-rule-firings`). Y con la regla falsa sí avisa, pero de otra cosa (que quizá no salte nunca).
- `capitulos/10-demostrar.md`, apartado 3. El `length` de la biblioteca no está escrito así: usa un acumulador. La ecuación es la del informe de Haskell (en inglés, igual).
- `capitulos/11-data.md`, Historia. El artículo de Hope (10.1145/800087.802799) es de la LISP Conference de 1980, en Stanford; de Edimburgo eran los autores (de memoria).
- `capitulos/13-arboles.md`, apartado 4. «Dobla los nodos en cada nivel: 1, 3, 7, 15…»: se doblan y se suma uno.
- `capitulos/14-clases.md`, solución 2. `mod` con divisor positivo no da «siempre un resto positivo»: puede dar 0.
- `capitulos/14-clases.md`, Homologar. El marcado CE también lo pone el que fabrica; el sello de un tercero es el de una entidad de certificación (de memoria; en inglés, igual).
- `capitulos/15-map-set.md`, apartado 5. El tamaño que guarda cada nodo cuenta también el propio nodo. Y la documentación cita tres artículos sobre el equilibrio, no dos.
- `capitulos/17-infinitas.md`. Newton empieza con un número **positivo**. Y con `filter (< 30)` sobre `cuadrados :: [Int]`, la búsqueda acabaría encontrando negativos por desbordamiento, a partir de 3 037 000 500 (en inglés, igual).
- `capitulos/18-cara.md`, apartado 8. `THUNK` «más del 95 %»: según el instante, de 92 a 99,9.
- `capitulos/24-stm.md`, tabla. «No se perdió ninguno: con el GIL…»: el GIL no lo garantiza. Si entre leer y escribir se llama a una función, se pierden. Apartado 4: una `TVar` no «solo se toca dentro de una transacción»: `newTVarIO` y `readTVarIO` van fuera.
- `capitulos/24-stm.md`, ejercicio 7. No dice con cuánto empieza cada hucha (100). Y en el apartado 6 no se explica qué son los tres números de `(100,100,200)` (en inglés, igual).
- `capitulos/25-medir.md`, apartado 4. El 62,6 % de `cuenta` es del total, no del 97,5. Solución 8: el cociente sale alrededor de 1 (aquí, 1,06), no 1,0 clavado.
- `capitulos/26-palabras.md`. Solución 2: `sancho`, en minúscula, no sale en el texto; están `Sancho` (2171) y `SANCHO` (3). Apartado 5: son entre seis y siete veces, no «unas seis». Apartado 3: `LC_ALL=C` es una configuración regional, no una terminal. Y Rust con un hilo tarda 27 milésimas en el apartado 5 y 26 en el 6 (en inglés, igual).
- `capitulos/27-derivar.md`, apartado 6. La mónada es `ReadP`, no «un analizador». Y la máquina no sabe leer todo lo que escribe: con `(-1) · sen x` contesta que no entiende la expresión. La propiedad pasa porque el generador solo fabrica números de 0 a 3 (en inglés, igual).
- Tablas de los tres lenguajes, columna de Lean: con `partial def` sí deja definir algo que no se sabe si acaba (capítulos 2 y 17), y dentro de un `do` el `else` puede faltar (capítulo 4). En inglés, igual.

## Lo que se dice de pasada y no cuadra

- `capitulos/07-map-filter.md`, La grieta. `todas` no sale en el capítulo 6. Apartado 2: «`a` y `b` pueden ser distintos», con un ejemplo de dos tipos iguales.
- `capitulos/09-a-medias.md`. Apartado 5: `(f . g) x = f (g x)` es f ∘ g, no g ∘ f. Apartado 7: `flip (:)` está mal explicado. Apartado 3: `precio` no vale 12 en el capítulo 2. Visualizador 4: no se calcula antes «lo de dentro»; se abre antes `doble`.
- `capitulos/10-demostrar.md`, nota del paso 8. No es «el único renglón que no sale de una ecuación»: el 3 y el 9 son de álgebra.
- `capitulos/11-data.md`, apartado 5. «`siguiente` y `nombre` hacen lo mismo de dos maneras»: una da un color y la otra un texto.
- `capitulos/12-maybe-either.md`, apartado 5. ``7 `div` 0`` paraba el programa en el capítulo 1, no en el 3.
- `capitulos/13-arboles.md`, apartado 5. «La ecuación de en medio» es la primera guarda de la segunda. Y al meter el 25, la rama del 10 la comparte la otra guarda, `Nodo i y (inserta x d)`.
- `capitulos/14-clases.md`, apartado 7. «Primero la rama derecha…» contradice el visualizador de encima: la derecha se queda pendiente y se calcula la última.
- `capitulos/15-map-set.md`, solución 8. `fmap fst` saca el nombre de la pareja, no de dentro del `Just`. Apartado 5: «6,6 milisegundos de media (la recorre)»: de media recorre la mitad.
- `capitulos/18-cara.md`. «Como en el capítulo 8»: el 8 no nombra `+RTS -s`.
- `capitulos/19-io.md`, solución 4. El mensaje citado sale con `main :: IO ()` encima; sin firma, GHC dice `IO t0`. La grieta: las hojas de un árbol no llevan números en este libro. Y «los quince capítulos anteriores» son dieciocho.
- `capitulos/20-functor.md`, apartado 1. La que no usa `(* 2)` es la primera ecuación, no «la segunda línea».
- `capitulos/21-monadas.md`, solución 6. `concat` no sale en el capítulo 8 ni en ningún otro.
- `capitulos/22-modulos.md`, apartado 3. `hiding` no había salido antes en el libro.
- `capitulos/25-medir.md`, apartado 5. El capítulo 24 no cuenta que `-O1` quite la carrera (es verdad, pero no se ha dicho).

## Instalación, web y visualizadores (en inglés, igual, salvo que se diga)

- `capitulos/22-modulos.md` y `capitulos/23-quickcheck.md`. Falta `cabal update`: con una carpeta de Cabal recién hecha, `cabal run` contesta que no hay lista de paquetes. Y `cabal-version: 3.18` no vale con un Cabal anterior.
- `capitulos/00-como-leer.md`. Ya no hay tarjetas «con borde discontinuo»: los doce libros están publicados (en inglés se habla de las que llevan «(in Spanish)»).
- `index.md` y `README.md`. En la lista de libros de la colección faltan los de C++ y Go. Y el párrafo del laboratorio separa «Los 27 capítulos, por partes:» de su tabla (en inglés, arreglado).
- `capitulos/25-medir.md`, visualizador 1. Con una lista vacía dice «entrega su primer elemento y deja el resto pendiente: `[]`».
- `herramientas/evaluador.mjs`. «Eso no es un patrón y hay «=»» no se entiende: encajaría «se esperaba un patrón», como en los otros mensajes (en inglés, arreglado).
- Cabecera de la web en español: ensancha la página de 320 a 360 px (hasta 41 px), de 525 a 585 (hasta 63) y de 640 a 880 (hasta 216), medido con Chromium. En inglés no se sale.
- `.github/workflows/publicar.yml`: `sitemap.xml` y `robots.txt` llevan `http://pre.render` en lugar de la dirección de la web, y todas las páginas se marcan como inglés (`<html lang="en">`).
