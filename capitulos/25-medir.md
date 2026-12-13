---
title: "Rendimiento: medir"
subtitle: La tarta por encargo
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Entras en la pastelería, encargas una tarta de chocolate y miras el reloj: treinta segundos. ¡Qué rapidez! Pero no tienes ninguna tarta. La pastelera solo ha apuntado el encargo en su libreta. Para saber cuánto tarda una tarta hay que cronometrar hasta tenerla en la mano.

Y una sola vez no basta. Un día el horno ya estaba caliente; otro, había cola. Si quieres que la pastelería vaya más deprisa, tampoco le regales una batidora nueva sin preguntar. La pastelera apunta cuánto tarda cada cosa, y resulta que casi todo el tiempo se va en el horno.

## La pregunta

En el capítulo 24, los hilos corrían a la vez en dos procesadores. Pero ¿iba el programa más deprisa? Para saberlo hay que medir, y la pereza del capítulo 16 lo complica: en Haskell, un cálculo puede no haberse hecho todavía cuando miras el reloj.

¿Cómo se mide de verdad cuánto tarda un programa, y dónde se le va el tiempo, sin engañarse?

## La idea

:::{important} Medir el trabajo hecho, muchas veces, y preguntar antes de cambiar
Medir es cronometrar un trabajo **que se ha hecho de verdad**, repetirlo **muchas veces** y mirar el del medio: la **mediana**.

En Haskell hay dos trampas propias de la pereza: cronometrar algo que todavía no se ha calculado, y cronometrar algo que ya estaba calculado de antes. Y antes de mejorar nada, se le pregunta al **perfilador** dónde se va el tiempo.
:::

En este capítulo se mide el tiempo. La memoria ya se midió en el capítulo 18, con `+RTS -s` y `-hT`. Los tiempos de los ejemplos son de la máquina de pruebas, un Intel Xeon a 2,1 GHz. En la tuya serán otros: lo que cuenta es cuánto más rápido es uno que otro.

## Construcción

### 1 · Un cronómetro

`getMonotonicTime`, de `GHC.Clock`, da los segundos que han pasado desde un momento fijo. Restando dos lecturas, sale lo que ha tardado lo de en medio.

:::{tip} Predice
Entre `t0` y `t1` se suman los números del 1 al diez millones. ¿Cuánto marcará el cronómetro?
:::

```text
import Control.Exception (evaluate)
import GHC.Clock (getMonotonicTime)
import Text.Printf (printf)

main :: IO ()
main = do
  t0 <- getMonotonicTime
  let s = sum [1 .. 10000000 :: Int]
  t1 <- getMonotonicTime
  printf "sin evaluate: %.4f s\n" (t1 - t0)
  t2 <- getMonotonicTime
  _ <- evaluate s
  t3 <- getMonotonicTime
  printf "con evaluate: %.4f s\n" (t3 - t2)
  t4 <- getMonotonicTime
  _ <- evaluate s
  t5 <- getMonotonicTime
  printf "otra vez:     %.4f s\n" (t5 - t4)
  print s
```

```text
sin evaluate: 0.0000 s
con evaluate: 0.1441 s
otra vez:     0.0000 s
50000005000000
```

Salen las dos trampas a la vez:

- **Sin `evaluate`**, el cronómetro marca 0. `let s = …` no suma nada: apunta el encargo, como la pastelera. La suma se haría cuando alguien necesitara `s`.
- **`evaluate`**, de `Control.Exception`, es una acción que obliga a calcular ya. Con ella, la suma tarda 0,14 segundos.
- **Otra vez**, 0. `s` ya está calculada, y Haskell no repite un cálculo que ya ha hecho (capítulo 16): la segunda vez no cuesta nada.

```haskell
suma :: Int -> Int
suma n = sum [1 .. n]

main :: IO ()
main = do
  let s = suma 4
  print (s + s)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/25-medir-1.json","config":{"etiqueta":"una vez","idea":"s se usa dos veces, pero suma 4 se calcula una sola. Fíjate en la memoria: después de la primera vez, s ya es 10.","titulo":"s + s"}}
```

`20`. Si cronometraras la segunda `s`, medirías nada.

### 2 · Muchas veces, y el del medio

Para que cada vez haya que calcular de nuevo, la suma va en una función, `suma n`, y cada vuelta le pide un número distinto.

```text
suma :: Int -> Int
suma n = sum [1 .. n]

cronometra :: IO a -> IO Double
cronometra accion = do
  t0 <- getMonotonicTime
  _ <- accion
  t1 <- getMonotonicTime
  return (t1 - t0)

main :: IO ()
main = do
  ts <- mapM (\k -> cronometra (evaluate (suma (10000000 + k)))) [1 .. 9]
  mapM_ (printf "%.4f\n") ts
  printf "mediana: %.4f\n" (sort ts !! 4)
```

`cronometra` recibe cualquier acción y dice cuánto ha tardado. `sort` es el de `Data.List`.

```text
0.1052
0.1012
0.1024
0.1014
0.1020
0.1048
0.1317
0.1320
0.1340
mediana: 0.1048
```

Nueve medidas del mismo trabajo, y las tres últimas un 30 % más lentas. El ordenador hace otras cosas a la vez, y el recolector de basura de GHC (el que tira lo que ya no se usa) entra cuando quiere. Ordenadas, la del medio, la quinta, es la **mediana**: 0,1048. Una medida rara, muy lenta o muy rápida, no la mueve, y a la media sí.

### 3 · Solo la primera capa

`evaluate` calcula, pero solo hasta saber **qué forma** tiene el resultado. Con un número es el número entero. Con una lista, basta con saber si es vacía o tiene un primer elemento, y lo demás se queda sin hacer: es abrirla **por fuera**, la forma normal débil de cabeza del capítulo 16.

```text
  let xs = [1 .. 1000000] :: [Int]
  a <- cronometra (evaluate (map (* 2) xs))
  b <- cronometra (evaluate (force (map (* 2) xs)))
  printf "evaluate: %.6f  force: %.4f\n" a b
```

```text
evaluate: 0.000002  force: 0.1502
```

Dos millonésimas de segundo, sin evaluar ningún doble. **`force`**, de `Control.DeepSeq` (viene con GHC, como en el capítulo 18), abre la lista entera y cada elemento. Ahora sí: 0,15 segundos.

Entre las dos hay un término medio. `length` recorre la lista para contar sus piezas, pero no necesita saber qué hay dentro:

```haskell
main :: IO ()
main = do
  let xs = map (* 2) [1, 2, 3]
  print (length xs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/25-medir-2.json","config":{"etiqueta":"la columna de la lista","idea":"length cuenta las piezas de la lista. Mira qué pasa con (* 2) 2: aparece, pero nadie lo calcula.","titulo":"length de una lista sin calcular","entera":true}}
```

`3`, y ningún doble calculado. Cronometrar `evaluate (length …)` mide recorrer la lista, no calcular sus elementos. Al medir en Haskell hay que preguntarse cuánto del trabajo se ha hecho de verdad.

### 4 · ¿Dónde se va el tiempo?

Este es el contador de palabras de los capítulos 22 y 23, con un texto de prueba de 60 000 palabras sacadas de mil distintas. `frecuencias` está escrita a lo sencillo: para cada palabra distinta (`nub`, de `Data.List`), cuenta cuántas veces sale recorriendo el texto entero.

```text
cuenta :: String -> [String] -> Int
cuenta w ws = length (filter (== w) ws)

frecuencias :: [String] -> [(String, Int)]
frecuencias ws = [ (w, cuenta w ws) | w <- nub ws ]

main :: IO ()
main = print (masFrecuentes (frecuencias (palabras texto)))
```

Tarda 2,4 segundos. ¿Qué parte? No hay que adivinarlo: se le pregunta al **perfilador**.

```text
$ ghc -prof -fprof-auto -rtsopts perfil.hs
$ ./perfil +RTS -p
```

`-prof` prepara el programa para perfilar; `-fprof-auto` pone un **centro de coste** en cada función, una cuenta aparte de lo que se gasta en ella. Al terminar, el programa deja `perfil.prof`. De su árbol, la columna que importa es el porcentaje de tiempo **heredado**: el de la función con todo lo que llama. Recortado, con solo las funciones del programa:

```text
                          entradas   %tiempo heredado
 main                            1       98.2
  frecuencias                    1       97.5
   cuenta                      976       62.6
  palabras                       1        0.6
   limpia                   239999        0.1
 texto                           1        1.8
```

`frecuencias` se lleva el 97,5 %. De eso, `cuenta` el 62,6 %, llamada 976 veces, una por palabra distinta. El resto se va en `nub`, que compara cada palabra con todas las ya vistas. Y `limpia`, la función que cambiamos en los capítulos 22 y 23, el 0,1 %: hacerla más rápida no se notaría nunca.

Lo que hay que cambiar es la forma de contar. Con el `Map` del capítulo 15, cada palabra se apunta una sola vez:

```text
frecuencias :: [String] -> [(String, Int)]
frecuencias ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])
```

Las dos versiones escriben lo mismo:

```text
[("aab",1472),("aib",1234),("aeb",833)]
```

Pero, cronometradas con `time`, la lenta tarda 2,42 segundos y la rápida, 0,14: unas diecisiete veces más deprisa. Un detalle del perfil: con `-prof`, el programa lento tarda 7 segundos en lugar de 2,4. Perfilar cuesta, y los **porcentajes** del perfil sirven, pero sus segundos no.

### 5 · Medir lo que se va a usar

La suma del apartado 2, compilada con `ghc -O1`:

```text
0.0067
0.0066
0.0064
…
mediana: 0.0065
```

0,0065 segundos frente a 0,1048: unas dieciséis veces más rápido, sin cambiar una letra del programa. Con `-O1`, GHC se da cuenta de que no hace falta construir la lista `[1 .. n]` y suma los números según van saliendo. `+RTS -s` lo confirma: `print (sum [1 .. 10000000 :: Int])` reserva 880 MB sin optimizar y 50 KB con `-O1`.

`ghc` a secas compila sin optimizar; `cabal build`, con `-O1` (lo dice al empezar: *Build profile: -w ghc-9.14.2 -O1*, capítulo 22). Hay que medir el programa como se va a usar. Y comparar siempre con las mismas opciones: en el capítulo 24, `-O1` llegó a hacer desaparecer la carrera.

::::{div}
:class: afondo
### 6 · Tiempo y memoria a la vez

`+RTS -s` (capítulo 18) también da el tiempo, separado en lo que trabaja el programa (`MUT`) y lo que trabaja el recolector de basura (`GC`). Las dos versiones del contador, compiladas con `-rtsopts`:

```text
                       lenta           rápida
bytes allocated       93,939,160     120,292,704
maximum residency      4,645,824         243,096
MUT time                 2.238s          0.109s
GC time                  0.038s          0.004s
```

La rápida **reserva más** memoria en total, 120 MB frente a 94, y aun así va veinte veces más deprisa. Reservar memoria en GHC es barato; lo caro era recorrer el texto 976 veces. Lo que sí baja mucho es la memoria ocupada a la vez (`maximum residency`): de 4,6 MB a 0,24.

Una medida, por tanto, no basta para decir qué es mejor: hay que saber qué se ha medido.

**Con una biblioteca.** `tasty-bench`, de Hackage, hace con método lo que en este capítulo se ha hecho a mano. Se instala con Cabal, como QuickCheck en el capítulo 23: `tasty-bench` en el `build-depends`.

```text
import Test.Tasty.Bench

main :: IO ()
main = defaultMain
  [ env (return (palabras texto)) (\ws -> bgroup "frecuencias"
      [ bench "lenta" (nf lenta ws)
      , bcompare "lenta" (bench "rápida" (nf rapida ws))
      , bench "rápida, solo por fuera" (whnf rapida ws)
      ])
  ]
```

```text
All
  frecuencias
    lenta:                  OK
      2.021 s ± 144 ms
    rápida:                 OK
      25.2 ms ± 1.5 ms, 0.01x
    rápida, solo por fuera: OK
      24.3 ms ± 837 μs
```

- `env` prepara el dato una vez, antes de medir: la lista de palabras no entra en la cuenta.
- `nf lenta ws` calcula `lenta ws` entera, y `whnf` solo por fuera. Las dos piden **la función y el dato por separado** (el ejercicio 8 dice por qué).
- Cada medida se repite, doblando las veces, hasta que la desviación baja del 5 %. El `±` son dos desviaciones típicas, y `0.01x` es lo que tarda la rápida al lado de la lenta: unas ochenta veces menos.

La última línea tiene sorpresa. Solo por fuera cuesta casi lo mismo que entera, 24,3 ms frente a 25,2. Para dar el primer par de `Map.toList` hay que construir el `Map` entero. Calcular por fuera no siempre es barato.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Un cronómetro | `getMonotonicTime`, de `GHC.Clock` | `time.perf_counter()` | `IO.monoNanosNow` |
| ¿Se puede cronometrar algo sin calcularlo? | Sí, por la pereza: hace falta `evaluate`, o `force` | No: la suma se hace en la línea del `sum` | No: el `let` ya calcula |
| Repetir y comparar | A mano, o con `tasty-bench` o `criterion` (Hackage) | `timeit.repeat`, en la biblioteca estándar | A mano |
| Dónde se va el tiempo | `-prof` y `+RTS -p` | `cProfile`, en la biblioteca estándar | No se ha probado aquí |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36: la suma del 1 al diez millones tarda 0,19 s en Python y 1,6 s en Lean con `lean --run`, que interpreta el programa en lugar de compilarlo.
:::

## Conexiones

- **Knuth.** Donald Knuth lo escribió en 1974, en *Structured Programming with go to Statements*: los programadores pierden muchísimo tiempo preocupándose por la velocidad de partes que no importan, y hay que olvidarse de las pequeñas mejoras el 97 % de las veces. Pero no del 3 % que sí importa, y para encontrarlo pedía herramientas que dijeran dónde se va el tiempo. La frase que se cita, sin el resto, es la del medio: *premature optimization is the root of all evil*.
- **El perfilador de GHC.** Medir dónde se va el tiempo es más difícil en un lenguaje perezoso: el programa no se cumple en el orden en que está escrito, y lo que se calcula en un sitio se paga en otro. Patrick Sansom y Simon Peyton Jones lo resolvieron en Glasgow con los **centros de coste**: Sansom en su tesis de 1994, y los dos en POPL 1995, con el primer perfilador de tiempo y memoria para un lenguaje así compilado. Es el `-prof` del apartado 4.
- **Medir con método.** Bryan O'Sullivan publicó `criterion` en septiembre de 2009, y se sigue manteniendo. Andrew Lelechenko escribió `tasty-bench` en 2021, más ligera y con la misma forma de usarla: la del apartado 6.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/medir","texto":"El trayecto al trabajo: un día no dice casi nada, hay que medir muchos y quedarse con la mediana. Allí black_box hace lo que aquí evaluate: que el compilador no se salte el trabajo."},
{"libro":"c","ruta":"/capitulos/rendimiento","texto":"Dos programas con las mismas instrucciones, uno cinco veces más lento solo por el orden en que lee la memoria. Allí, como aquí, el perfilador dice dónde se va el trabajo."},
{"libro":"julia","ruta":"/capitulos/rendimiento","texto":"La primera llamada tarda más que las siguientes porque Julia compila: otra forma de medir algo que no es el trabajo."},
{"libro":"cpp","ruta":"/capitulos/rendimiento","texto":"El contrapeso de la tramoya: allí se mide con -O2 y la mediana, y una suma cuyo resultado nadie usa desaparece, como aquí un cálculo que nadie pide."}
]}
```

## La grieta

Con el 25 se cierra la parte V: el programa ya se parte en módulos, se prueba con QuickCheck, hace varias cosas a la vez y se mide. Falta juntarlo todo en un programa de verdad.

El contador de palabras ha salido en los capítulos 22, 23 y 25, siempre con textos de juguete. ¿Cuánto tarda con el Quijote entero? ¿Y da las mismas palabras, con las mismas cuentas, que los contadores de C y de Rust?

## Ejercicios

1. **Predice.** ¿Cuánto marca `cronometra (return (suma 10000000))`? ¿Por qué?

2. **Media y mediana.** Cinco medidas: 0,10, 0,10, 0,11, 0,10 y 0,95. ¿Cuánto dan la media y la mediana? ¿Cuál describe mejor cuánto tarda?

3. **La misma suma nueve veces.** Si en el apartado 2 se cronometra nueve veces `evaluate (suma 10000000)`, con el mismo número, ¿qué pasa con `ghc` a secas? ¿Y con `ghc -O1`?

4. **Contar sin calcular.** Para una lista de un millón de dobles sin calcular, ordena de más rápido a más lento: `evaluate xs`, `evaluate (length xs)` y `evaluate (force xs)`.

5. **Leer el perfil.** En el perfil del apartado 4, `limpia` tiene 239 999 entradas y `cuenta`, 976. ¿Qué cuenta cada número?

6. **Las opciones de Cabal.** Si mides un programa con `ghc programa.hs` y lo usas compilado con `cabal build`, ¿qué estás midiendo mal?

::::{div}
:class: afondo
7. **Predice con `+RTS -s`.** Antes de mirar la tabla del apartado 6: ¿cuál de las dos versiones del contador reservará más memoria en total? ¿Y cuál ocupará más a la vez?

8. **Comparar dos versiones.** Escribe `compara :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double`, que calcule entero nueve veces cada resultado, alternándolos, y dé el cociente de las dos medianas. ¿Cuánto da con las dos `frecuencias` y la lista de palabras ya calculada? ¿Por qué recibe las funciones y el dato, y no dos acciones como `evaluate (force (lenta ws))`?
::::

## Solucionario

1. Casi nada: 0,000001 s. `return` no calcula lo que devuelve. Mete el encargo en la bolsa sin abrirlo, como la pastelera que apunta la tarta.

2. La media es 0,272 y la mediana, 0,10. La mediana: el 0,95 es una medida rara (otro programa, el recolector de basura), y arrastra la media hasta casi el triple.

3. Con `ghc` a secas, las nueve tardan lo mismo, unos 0,09 s: cada vuelta calcula de nuevo. Con `-O1`, la primera tarda 0,004 s y las demás, 0: GHC ve que `suma 10000000` no depende de la vuelta, la saca fuera y la calcula una sola vez. Mides la segunda tarta, que ya estaba hecha. Por eso cada vuelta lleva un número distinto.

4. `evaluate xs` (casi nada: la primera capa), después `evaluate (length xs)` (recorre el millón de piezas: 0,012 s) y después `evaluate (force xs)` (calcula también cada doble: 0,12 s).

5. `limpia` se llama una vez por carácter del texto: 239 999. `cuenta`, una vez por palabra distinta: hay 976, y cada llamada recorre las 60 000 palabras.

6. Mides el programa sin optimizar. `cabal build` compila con `-O1`, que puede cambiar mucho el tiempo: en el apartado 5, dieciséis veces.

::::{div}
:class: afondo
7. La rápida reserva más en total (120 MB frente a 94), pero ocupa mucho menos a la vez (0,24 MB frente a 4,6). Reservar en GHC es barato: el recolector tira enseguida lo que ya no se usa.

8. Por ejemplo (`NFData` y `force` son de `Control.DeepSeq`):

   ```text
   compara :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double
   compara f g x = do
     pares <- mapM (\_ -> do
                tf <- cronometra (evaluate (force (f x)))
                tg <- cronometra (evaluate (force (g x)))
                return (tf, tg)) [1 .. 9 :: Int]
     let mediana xs = sort xs !! 4
     return (mediana (map fst pares) / mediana (map snd pares))
   ```

   Con `compara lenta rapida ws`, en la máquina de pruebas, unas ochenta veces. Es más que las diecisiete del apartado 4, porque allí se medía el programa entero, que también fabrica el texto y lo parte en palabras, y eso lo pagan igual las dos versiones.

   Con dos acciones ya construidas, el cociente sale 1,0. `evaluate (force (lenta ws))` es un solo valor: la primera vuelta calcula las frecuencias y las demás las encuentran hechas, así que se compara nada con nada. Es la segunda trampa del apartado 1. Por eso `tasty-bench` y `criterion` piden la función y el dato por separado: `nf lenta ws`.
::::
