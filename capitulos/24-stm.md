---
title: "Varias cosas a la vez: STM"
subtitle: El bote del piso
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el piso hay un bote para la compra común, y en la nevera, un pósit con lo que hay dentro. Quien mete dinero lee el pósit, suma y escribe el número nuevo.

Un sábado, Marta y Joan meten diez euros cada uno, a la vez. Los dos leen «30», los dos suman diez y los dos escriben «40». En el bote hay 50; en el pósit, 40. Nadie se ha equivocado en la cuenta.

El piso lo arregla con una norma. Antes de escribir, mira si el pósit sigue diciendo lo que leíste. Si alguien lo ha cambiado, tu cuenta ya no vale: vuelve a leer y vuelve a sumar. Y si vas a sacar 50 y no los hay, no te quedes mirando el bote: espera a que alguien meta.

## La pregunta

Todo lo que probó QuickCheck en el capítulo 23 eran funciones puras: el mismo dato da siempre lo mismo. Pero un programa grande hace varias cosas a la vez, y a veces dos de ellas tocan lo mismo, como dos ingresos en la hucha del capítulo 22.

¿Cómo se hacen varias cosas a la vez sin que se pisen?

## La idea

:::{important} Hilos y transacciones
Un **hilo** es otra lista de recados, como las del capítulo 19, que se cumple a la vez que la de `main`. `forkIO` la pone en marcha.

Si dos hilos leen y escriben el mismo dato, se pueden pisar. Una **transacción** junta varias lecturas y escrituras: con `atomically`, se cumplen todas de golpe, como si nadie más existiera, o no se cumple ninguna. Si otro hilo ha cambiado algo de lo que leyó, se repite sola. Es la norma del pósit.
:::

Las transacciones de Haskell se llaman **STM** (*software transactional memory*, memoria transaccional por software). Vienen con GHC, en el paquete `stm`.

:::{note} Para compilar los programas de este capítulo
Los hilos de este capítulo corren de verdad a la vez si el programa se compila con `-threaded` y se le dice cuántos procesadores usar:

```text
$ ghc -threaded programa.hs
$ ./programa +RTS -N2
```

`+RTS -N2` le pide a GHC dos procesadores. Sin `-threaded`, los hilos se turnan en uno solo. Los programas de este capítulo cambian lo que escriben de una ejecución a otra, así que no tienen visualizador. Lo que sí se puede ver paso a paso es un modelo del pósit, en el apartado 2.
:::

## Construcción

### 1 · Otra lista de recados

```text
import Control.Concurrent

main :: IO ()
main = do
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "ya está la cena")
  putStrLn "me voy a poner la mesa"
```

`forkIO` recibe una acción y la pone en marcha en un hilo nuevo, sin esperarla. `threadDelay 100000` espera 100 000 microsegundos, una décima de segundo.

```text
me voy a poner la mesa
```

La cena no sale. Cuando `main` termina, el programa termina, y los demás hilos se cortan donde estén. Para esperar a otro hilo hace falta un aviso. Una **`MVar`** es una caja con sitio para una sola cosa: `newEmptyMVar` la crea vacía, `putMVar` deja algo dentro y `takeMVar` lo saca. Si está vacía, `takeMVar` espera.

```text
main :: IO ()
main = do
  hecho <- newEmptyMVar
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "ya está la cena"
         putMVar hecho ())
  putStrLn "me voy a poner la mesa"
  takeMVar hecho
```

```text
me voy a poner la mesa
ya está la cena
```

`main` pone la mesa y se queda en `takeMVar hecho` hasta que el otro hilo deja su `()` en la caja.

### 2 · El pósit

:::{tip} Predice
Dos hilos ingresan un euro cien mil veces cada uno en el mismo saldo. ¿Cuánto debería quedar? ¿Cuánto quedará?
:::

Un **`IORef`** es una casilla que se puede cambiar desde `IO`: `newIORef` la crea, `readIORef` la lee y `writeIORef` escribe en ella.

```text
import Control.Concurrent
import Control.Monad (replicateM_)
import Data.IORef

main :: IO ()
main = do
  saldo <- newIORef (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (do
        s <- readIORef saldo
        writeIORef saldo (s + 1))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readIORef saldo >>= print
```

`replicateM_ 100000` cumple la misma acción cien mil veces, y `main` espera a los dos hilos con dos `takeMVar`. Cinco ejecuciones seguidas:

```text
138732
138732
137528
109934
172253
```

Tendría que dar 200 000, y nunca da lo mismo. Es lo del pósit: entre que un hilo lee el saldo y escribe el suyo, el otro puede haber leído el mismo número. Las dos escrituras ponen lo mismo, y un ingreso se pierde. A esto se le llama una **carrera**: el resultado depende de quién llegue antes.

Los hilos de verdad no se pueden seguir paso a paso, pero el pósit, sí. Este modelo es puro: cada paso es de Marta o de Joan, y el estado es el pósit con lo que ha leído cada uno.

```haskell
data Paso = MartaLee | MartaEscribe | JoanLee | JoanEscribe

-- el pósit, lo que ha leído Marta y lo que ha leído Joan
paso :: (Int, Int, Int) -> Paso -> (Int, Int, Int)
paso (p, m, j) MartaLee     = (p, p, j)
paso (p, m, j) JoanLee      = (p, m, p)
paso (p, m, j) MartaEscribe = (m + 10, m, j)
paso (p, m, j) JoanEscribe  = (j + 10, m, j)

posit :: [Paso] -> Int
posit pasos = primero (foldl paso (30, 0, 0) pasos)

primero :: (Int, Int, Int) -> Int
primero (p, _, _) = p

main :: IO ()
main = print (posit [MartaLee, MartaEscribe, JoanLee, JoanEscribe], posit [MartaLee, JoanLee, MartaEscribe, JoanEscribe])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/24-stm-1.json","config":{"etiqueta":"el pósit","idea":"Los mismos cuatro pasos en dos órdenes. Fíjate en lo que ha leído Joan cuando le toca escribir.","titulo":"Marta y Joan meten diez euros","entera":true}}
```

`(50,40)`. Con Marta entera y después Joan, el pósit acaba en 50. Si los dos leen antes de que nadie escriba, Joan escribe 40 encima del 40 de Marta. En el programa de verdad pasa lo mismo, miles de veces, y cada vez en un sitio distinto.

### 3 · Un candado

La primera forma de arreglarlo es que solo uno pueda tocar el saldo. Una `MVar` llena sirve de candado: quien hace `takeMVar` se lleva lo de dentro, y los demás esperan hasta que lo devuelva. `modifyMVar_` hace las dos cosas: saca el saldo, lo cambia y lo vuelve a dejar.

```text
main :: IO ()
main = do
  saldo <- newMVar (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (modifyMVar_ saldo (\s -> return (s + 1)))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readMVar saldo >>= print
```

```text
200000
```

Siempre 200 000. Es el piso con un solo bolígrafo: mientras uno lo tiene, nadie más escribe en el pósit.

### 4 · Transacciones

La segunda forma es la norma del pósit. Una **`TVar`** es una casilla que solo se toca dentro de una transacción, y `atomically` cumple la transacción entera.

```text
import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

main :: IO ()
main = do
  saldo <- newTVarIO (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (atomically (modifyTVar' saldo (+ 1)))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readTVarIO saldo >>= print
```

```text
200000
```

Aquí nadie se lleva ningún candado. Cada transacción lee lo que necesita y apunta sus cambios aparte, en un borrador. Al terminar, GHC mira si alguna de las `TVar` que leyó ha cambiado mientras tanto. Si no, copia el borrador de una vez. Si sí, tira el borrador y vuelve a empezar.

Para poder tirarlo, dentro de una transacción solo puede haber cosas que se puedan deshacer. Y el tipo lo vigila: `atomically` recibe un `STM a`, no un `IO a`. Una transacción que quiera escribir en la pantalla no compila:

```text
main :: IO ()
main = do
  hucha <- newTVarIO (20 :: Int)
  atomically (do
    s <- readTVar hucha
    putStrLn "voy a sacar"
    writeTVar hucha (s - 5))
```

```text
ioenstm.hs:8:5: error: [GHC-83865]
    • Couldn't match type ‘IO’ with ‘STM’
      Expected: STM ()
        Actual: IO ()
    • In a stmt of a 'do' block: putStrLn "voy a sacar"
```

Lo escrito en la pantalla no se puede borrar si hay que repetir. Es la frontera del capítulo 19, entre lo puro y lo que toca el mundo, ahora con un tercer lado: lo que se puede repetir.

### 5 · Esperar a que haya

:::{tip} Predice
La hucha tiene 20 euros y un hilo quiere sacar 50. ¿Qué hace mientras no hay bastante?
:::

```text
import Control.Concurrent
import Control.Concurrent.STM

saca :: TVar Int -> Int -> STM ()
saca hucha n = do
  s <- readTVar hucha
  if s < n then retry else writeTVar hucha (s - n)

main :: IO ()
main = do
  hucha <- newTVarIO 20
  hecho <- newEmptyMVar
  _ <- forkIO (do
         atomically (saca hucha 50)
         putStrLn "Ya he sacado 50"
         putMVar hecho ())
  threadDelay 100000
  putStrLn "Meto 40"
  atomically (modifyTVar' hucha (+ 40))
  takeMVar hecho
  readTVarIO hucha >>= print
```

```text
Meto 40
Ya he sacado 50
10
```

**`retry`** abandona la transacción y la deja esperando. No vuelve a probar cada poco: duerme hasta que cambie alguna de las `TVar` que leyó. Cuando `main` mete 40, la hucha cambia, la transacción se repite, ahora hay 60 y saca 50.

Fíjate en que `saca` no dice a quién hay que esperar ni qué hay que vigilar. Dice solo «así no puedo seguir». Lo demás lo pone `atomically`.

::::{div}
:class: afondo
### 6 · Componer transacciones

Pasar dinero de una hucha a otra es sacar de una y meter en otra, y las dos cosas tienen que ir juntas: si se hiciera solo la primera, el dinero desaparecería.

```text
mete :: TVar Int -> Int -> STM ()
mete hucha n = modifyTVar' hucha (+ n)

pasa :: TVar Int -> TVar Int -> Int -> STM ()
pasa de a n = do
  saca de n
  mete a n
```

`pasa` es una transacción hecha con dos, y `atomically (pasa a b 10)` cumple las dos juntas. Con dos hilos, uno pasando diez mil veces de `a` a `b` y otro de `b` a `a`, y 100 euros en cada una:

```text
(100,100,200)
```

Con candados, la misma idea se atasca. Si un hilo coge el candado de `a` y luego el de `b`, y el otro coge primero el de `b` y luego el de `a`, cada uno se queda esperando el que tiene el otro. GHC lo detecta y para el programa:

```text
abrazo: Uncaught exception ghc-internal:GHC.Internal.IO.Exception.BlockedIndefinitelyOnMVar:

thread blocked indefinitely in an MVar operation
```

Es un **bloqueo mutuo**. Con transacciones no hay candados que coger en orden, así que no puede pasar.

Y una transacción se puede elegir entre dos. **`orElse`** prueba la primera; si hace `retry`, prueba la segunda:

```text
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically (saca c 50 `orElse` saca d 50)
```

En `c` no hay 50, así que saca de `d`: quedan `(30,50)`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Otro hilo | `forkIO accion` | `threading.Thread(target=f).start()` | `IO.asTask accion .dedicated` |
| Leer y escribir por separado, con dos hilos | Se pierden ingresos (`IORef`) | No se perdió ninguno: con el GIL, solo corre un hilo a la vez | Se pierden ingresos (`IO.Ref`, con `get` y `set`) |
| Un candado | `MVar`, con `modifyMVar_` | `threading.Lock`, con `with` | `Std.Mutex`, con un método que se llama `atomically`, aunque es un candado |
| Transacciones | STM: `TVar`, `atomically`, `retry`, `orElse` | No las trae | No las trae |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36: dos hilos de cien mil ingresos (en Python, también de dos millones). En Lean, `IO.Ref.modify` tampoco pierde ninguno.
:::

## Conexiones

- **Historia.** Maurice Herlihy y Eliot Moss bautizaron la **memoria transaccional** en 1993, en un congreso de arquitectura de computadores (ISCA): era una propuesta para hacerla en el propio procesador. En 2005, Tim Harris, Simon Marlow, Simon Peyton Jones y Herlihy la llevaron a Haskell, hecha por software, en *Composable memory transactions* (PPoPP, Chicago), con dos piezas nuevas: `retry` y `orElse`. Ese mismo año llegó a GHC, en la versión 6.4. Peyton Jones la contó con el ejemplo de pasar dinero entre dos cuentas en *Beautiful concurrency*, que es el capítulo 24 del libro *Beautiful Code* (O'Reilly, 2007).
- **Bases de datos.** Las transacciones vienen de ahí: o se hace todo o no se hace nada, y lo que está a medias no lo ve nadie. STM lleva esa idea de las tablas a la memoria del programa. Sin disco: si se va la luz, lo de las `TVar` se pierde.
- **Por qué en Haskell.** Una transacción se puede repetir solo si no ha tocado nada que no se pueda deshacer. En casi todos los lenguajes, cualquier función puede escribir en un fichero o cambiar una variable, y nadie lo vigila. En Haskell lo vigila el tipo: dentro de `STM` solo hay `TVar` y cuentas puras. La pureza del capítulo 2 es lo que hace posible el capítulo 24.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/hilos","texto":"Los dos cocineros que salan el mismo caldo: allí la carrera se arregla con Arc<Mutex<…>>, el cucharón que solo puede tener uno, como la MVar del apartado 3."},
{"libro":"go","ruta":"/capitulos/goroutines","texto":"La jefa de cocina que grita «¡marchando!» y no espera: go hace lo que forkIO, y sync.WaitGroup espera a todos, como las takeMVar de main."},
{"libro":"sql","ruta":"/capitulos/transacciones","texto":"Dos secretarías y la última plaza del 2C: BEGIN y COMMIT hacen en la base de datos lo que atomically en la memoria del programa."},
{"libro":"cpp","ruta":"/capitulos/hilos","texto":"Dos vendedores en la misma taquilla: allí la carrera se arregla con std::mutex o std::atomic, y el visualizador enseña cada hilo con su pila."}
]}
```

## La grieta

Con `-threaded` y `+RTS -N2`, los dos hilos corren a la vez en dos procesadores. Pero ¿el programa va más deprisa? Las transacciones que se repiten, los candados que hacen esperar y el propio GHC repartiendo el trabajo también cuestan. Y en el capítulo 18 ya se vio que la pereza puede costar memoria sin avisar.

¿Cómo se mide de verdad cuánto tarda un programa, y cuánta memoria gasta, sin engañarse?

## Ejercicios

1. **Predice.** En el segundo programa del apartado 1, ¿qué escribe si se quita el `takeMVar hecho` del final?

2. **Un ingreso de golpe.** `atomicModifyIORef' saldo (\s -> (s + 1, ()))` lee y escribe el `IORef` en un solo paso. Cámbialo en el programa del apartado 2. ¿Cuánto da?

3. **Esperar para siempre.** En una hucha con 30 euros, `main` hace `atomically (saca hucha 50)`, y ningún hilo mete dinero nunca. ¿Qué pasa?

4. **Otros órdenes.** Con el modelo del apartado 2, ¿qué dan `posit [MartaLee, JoanLee, JoanEscribe, MartaEscribe]` y `posit [JoanLee, JoanEscribe, MartaLee, MartaEscribe]`?

5. **Todos los órdenes.** Marta lee antes de escribir, y Joan también. ¿De cuántas maneras se pueden ordenar los cuatro pasos? ¿En cuántas se pierden diez euros?

6. **Los tipos.** Con la `saca` del apartado 5, ¿qué tipo tiene `saca hucha 50`? ¿Y `atomically (saca hucha 50)`? ¿Se puede escribir `saca hucha 50` en el `do` de `main`?

::::{div}
:class: afondo
7. **El mismo orden.** En el programa que se bloquea del apartado 6, ¿qué cambiarías para que no se bloquee, sin STM? Si el primer hilo pasa 10 de `a` a `b` y el segundo 5 de `b` a `a`, ¿cómo quedan?

8. **Deshacer a medias.** Con `c` a 30 y `d` a 100, ¿cómo quedan después de esta transacción?

   ```text
   atomically ((saca d 50 >> saca c 50) `orElse` saca d 60)
   ```
::::

## Solucionario

1. Solo `me voy a poner la mesa`. `main` no espera al otro hilo, termina, y la cena no llega a escribirse.

2. 200 000, siempre: entre leer y escribir ya no cabe el otro hilo.

3. La transacción hace `retry` y se queda esperando a que cambie la hucha. Como no queda ningún otro hilo que pueda cambiarla, GHC lo detecta y para el programa: *thread blocked indefinitely in an STM transaction*.

4. 40 y 50. En el primero, los dos leen 30 antes de escribir, y Marta escribe la última. En el segundo, Joan hace todo antes que Marta.

5. Seis: hay que elegir en qué dos de los cuatro sitios van los pasos de Marta, y 4 · 3 / 2 = 6. Solo en dos acaba el pósit en 50: Marta entera y después Joan, o al revés. En las otras cuatro, los dos leen 30 y el pósit acaba en 40.

6. `saca hucha 50 :: STM ()` y `atomically (saca hucha 50) :: IO ()`. En el `do` de `main` no se puede: `main` es `IO`, y un `STM ()` no es una acción de `IO` hasta que `atomically` lo convierte.

::::{div}
:class: afondo
7. Que los dos hilos cojan los candados en el mismo orden: primero `a` y después `b`. Así, el que llega segundo espera en el primero, sin haber cogido nada. Quedan `(95,105)`: `a` pierde 10 y gana 5, y `b` al revés.

8. `(30,40)`. La primera rama saca 50 de `d`, pero después no puede sacar 50 de `c` y hace `retry`. `orElse` deshace también lo que había sacado de `d` y prueba la segunda, que saca 60 de los 100.
::::
