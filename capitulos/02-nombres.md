---
title: Nombres que no cambian
subtitle: El marcador y el acta
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Partido de baloncesto. Al descanso, el equipo de casa lleva 40 puntos. Hay dos formas de llevar la cuenta.

En la pared está el **marcador** luminoso. Entra una canasta, se apaga el 40 y se enciende el 42. El 40 ya no existe.

En la mesa, alguien rellena el **acta**. Entra una canasta y anota una línea nueva: minuto 21, 42 puntos. La línea de antes se queda donde está.

Los dos cuentan el mismo partido. Pero si al acabar preguntas «¿cómo iban al descanso?», solo el acta lo sabe.

## La pregunta

¿Se puede llevar la cuenta de algo que cambia sin borrar nunca nada?

## La idea

Casi todos los lenguajes trabajan como el marcador. Una variable es una casilla: se borra lo que había y se escribe otra cosa.

Haskell trabaja como el acta. Un nombre dice **qué es** algo, y lo dice para siempre:

```text
descanso = 40
```

Nunca habrá otra línea que diga que `descanso` es otra cosa. ¿Y cuando algo cambia? No se borra lo viejo: se le pone **un nombre nuevo a lo nuevo**.

```text
minuto21 = descanso + 2
```

:::{important} Un nombre no es una casilla
En Haskell no hay casillas que se borran y se vuelven a llenar. Hay nombres, y cada nombre es de una sola cosa. Por eso no se dice «`x` guarda un 5», sino «`x` **es** 5».
:::

## Construcción

### 1 · ¿Y si *x* es *x* + 1?

El capítulo anterior acabó con una pregunta. En muchos lenguajes, `x = x + 1` es lo más normal del mundo: suma 1 al marcador. ¿Qué hace Haskell?

:::{tip} Predice
¿Compilará? Y si compila, ¿qué escribirá?
:::

```haskell
main :: IO ()
main = print x

x :: Int
x = x + 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-1.json","config":{"etiqueta":"<<loop>>","idea":"Una igualdad que no puede ser verdad. GHC no protesta, pero hay que calcularla.","titulo":"x es x + 1"}}
```

Compila, porque está bien escrito: `x` es un entero, y `x + 1` también. El problema llega al calcularlo. Para saber cuánto vale `x` hay que sumar `x + 1`, y para sumar hace falta saber cuánto vale `x`. Es un perro que se muerde la cola. El programa se da cuenta y se para: *loop* quiere decir «bucle».

Fíjate en lo que **no** ha hecho: sumar 1. Para Haskell, esa línea no dice «súmale 1 a `x`». Dice «`x` es igual a `x` más 1», y eso no lo cumple ningún número.

(Si haces la prueba en GHCi, se quedará pensando sin decir nada. Se corta con Ctrl + C.)

### 2 · Dos líneas para el mismo nombre

Otra forma de intentar cambiar un nombre: definirlo dos veces.

```haskell
main :: IO ()
main = print precio

precio :: Int
precio = 5

precio :: Int
precio = 7
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-2.json","config":{"etiqueta":"no compila","idea":"Si el orden no importa, ¿cuál de los dos precios valdría?","titulo":"Un nombre, dos valores"}}
```

`Multiple declarations` quiere decir «varias definiciones». GHC no lo admite, y tiene su lógica. En el capítulo 1 viste que el orden de las líneas no importa. Entonces no hay una «primera» y una «última» que mande sobre la otra: hay dos frases que se contradicen.

### 3 · Apuntar en lugar de borrar

Vamos a por el partido. Una canasta suma 2 puntos. Es una función: recibe los puntos que había y devuelve los que hay.

:::{tip} Predice
Este programa escribe primero cómo va el partido en el minuto 22, y después, cómo iba al descanso. ¿Qué dos números saldrán?
:::

```haskell
canasta :: Int -> Int
canasta puntos = puntos + 2

descanso :: Int
descanso = 40

minuto21 :: Int
minuto21 = canasta descanso

minuto22 :: Int
minuto22 = canasta minuto21

main :: IO ()
main = do
  print minuto22
  print descanso
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-3.json","config":{"etiqueta":"el acta","idea":"La memoria es el acta del partido: una línea por cada momento. Ninguna se borra.","titulo":"Dos canastas"}}
```

Salen 44 y 40. El partido ha avanzado, y el 40 del descanso sigue ahí, intacto.

`canasta` no cambia los puntos que recibe. No podría aunque quisiera. Con el número que le dan, **fabrica otro**. En Haskell, todo lo que en otros lenguajes es «cambiar algo» se hace así: una función que recibe lo viejo y devuelve lo nuevo.

Aquí también ves una palabra nueva, `do`. Sirve para que `main` haga varias cosas, una detrás de otra. Cada una va en su línea, y todas empiezan a la misma altura.

### 4 · Nombres para andar por casa

A veces, para calcular algo, viene bien ponerle nombre a un paso intermedio. Compras tres unidades de un producto y te descuentan la décima parte:

```haskell
pagar :: Int -> Int
pagar precio = total - descuento
  where
    total = precio * 3
    descuento = total `div` 10

main :: IO ()
main = print (pagar 20)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-4.json","evaluador":{"nombres":true},"config":{"etiqueta":"where","idea":"total y descuento solo existen dentro de pagar. Mira en la memoria cuándo aparecen y cuándo se van.","titulo":"Tres con descuento"}}
```

`where` quiere decir «donde». Se lee de corrido, como en un problema de matemáticas: hay que pagar el total menos el descuento, **donde** el total es el precio por 3 y el descuento es la décima parte del total.

Lo importante va arriba, y los detalles, debajo. El orden, ya sabes, no importa.

Dos cosas más:

- **La sangría cuenta.** Lo que va debajo de `where` tiene que estar más a la derecha que `pagar`, y todas sus líneas, a la misma altura. Así sabe Haskell qué es de quién.
- **De puertas adentro.** `total` y `descuento` solo se conocen dentro de `pagar`. Si `main` preguntara por `descuento`, GHC diría `Variable not in scope`: ahí fuera nadie lo ha definido.

Hay otra forma de decir lo mismo, con `let … in`, que pone los nombres primero:

```text
pagar precio =
  let total = precio * 3
      descuento = total `div` 10
  in total - descuento
```

Elige la que se lea mejor. En este libro usaremos casi siempre `where`.

### 5 · El mismo nombre en dos sitios

En el apartado 2, dos `precio` eran un error. Aquí también hay dos.

:::{tip} Predice
¿Compila? Y si compila, ¿qué escribe: 14 y 100, o 200 y 100?
:::

```haskell
precio :: Int
precio = 100

doble :: Int -> Int
doble precio = precio + precio

main :: IO ()
main = do
  print (doble 7)
  print precio
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-5.json","config":{"etiqueta":"tapar","idea":"Hay un precio para todo el programa y otro que solo existe dentro de doble.","titulo":"Dos que se llaman igual"}}
```

Compila, y escribe 14 y 100. No se contradicen porque viven en sitios distintos: uno vale para todo el programa, y el otro, solo dentro de `doble`. Es como tener una compañera de clase y una vecina que se llaman Ana: en clase, «Ana» es la compañera.

Dentro de `doble`, el nombre de dentro **tapa** al de fuera. No lo cambia: lo tapa. Al salir, `precio` sigue siendo 100.

### 6 · Siempre se puede sustituir

Que nada cambie parece una limitación. Es, en realidad, lo que hace que la pizarra funcione.

Mira esta función de Python. Cada vez que la llamas, te da el número siguiente:

```text
cuenta = 0

def siguiente():
    global cuenta
    cuenta = cuenta + 1
    return cuenta
```

`siguiente() + siguiente()` da 3, porque la primera vez vale 1 y la segunda, 2. Pero `2 * siguiente()` da 2. Cualquiera diría que sumar algo consigo mismo es multiplicarlo por dos, y aquí no lo es.

En Haskell, sí, siempre. Una función, con lo mismo, da **siempre lo mismo**. Por eso puedes cambiar un nombre por lo que vale, o `f 3 + f 3` por `2 * f 3`, sin mirar nada más: ni qué ha pasado antes, ni cuántas veces se ha llamado a `f`. A esto se le llama **transparencia referencial**. El nombre asusta, pero ya la conoces: es lo que hace posible que cada renglón de la pizarra empiece con un =.

::::{div}
:class: afondo
### 7 · Morderse la cola no siempre es malo

`x = x + 1` no funciona, porque para saber `x` hace falta `x`. ¿Y esta otra? También habla de sí misma.

```haskell
main :: IO ()
main = print (take 3 unos)

unos :: [Int]
unos = 1 : unos
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/02-nombres-6.json","config":{"etiqueta":"a fondo","idea":"unos es una lista: un 1 y, detrás, unos. Mira cómo queda en la memoria.","titulo":"Una lista de unos"}}
```

Los dos puntos, `:`, ponen un elemento delante de una lista. Así que `unos` es un 1 seguido de… `unos`. Es decir, 1, 1, 1, 1… sin fin.

La diferencia con `x = x + 1` es sutil. Para saber cuál es el **primer** elemento de `unos` no hace falta nada más: es un 1, está ahí escrito. Lo demás puede esperar. Con `x`, en cambio, no hay nada que se sepa de entrada. Una definición que se muerde la cola funciona si, antes de morderse, **entrega algo**.

Y fíjate en la memoria: la lista infinita ocupa una sola casilla, que vuelve a sí misma.

¿Se da cuenta Haskell siempre de que un cálculo no va a acabar? No. La [documentación de GHC](https://hackage.haskell.org/package/base/docs/Control-Exception.html#t:NonTermination) avisa de que no lo garantiza. Con `f n = f (n + 1)`, por ejemplo, el programa da vueltas para siempre sin decir nada. No es descuido: en 1936, Alan Turing demostró que ningún programa puede decidir, para todos los demás, si acaban o no.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| `x = x + 1` | Compila, y al calcularlo se para: `<<loop>>` | Le suma 1 a `x` | No compila: no ve cómo demostrar que el cálculo acaba |
| Definir `precio` dos veces | No compila | Vale la última | No compila |
| Nombres solo de una función | `where` o `let` | Los que se asignan dentro | `where` o `let` |
| Una función, con lo mismo | Da siempre lo mismo | Puede dar cosas distintas | Da siempre lo mismo |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Lean lleva la idea de Haskell un paso más allá: ni siquiera te deja definir algo que no sepa que acaba.
:::

## Conexiones

- **Matemáticas.** Cuando una demostración empieza con «sea *n* un número primo», ese *n* no cambia a mitad de la página. Si hace falta otro número, se le da otro nombre. Haskell hace lo mismo.
- **Contabilidad.** El acta no es cosa solo del baloncesto. El [Código de Comercio](https://www.boe.es/buscar/act.php?id=BOE-A-1885-6627), en su artículo 29, pide que los libros de cuentas se lleven por orden de fechas y sin tachaduras ni raspaduras. Lo anotado, anotado está.
- **Informática.** Los programas que guardan versiones de un trabajo, como Git, también son actas: cada versión es nueva, y las anteriores siguen ahí por si hay que volver.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/variables","texto":"Allí un nombre tampoco cambia, salvo que lo pidas con `mut`. El término medio entre el marcador y el acta."},
{"libro":"python","ruta":"/capitulos/variables-asignacion","texto":"El marcador: el mismo nombre va cambiando de valor, y hay que seguirle la pista."},
{"libro":"go","ruta":"/capitulos/variables","texto":"Otro marcador, con dos signos: `:=` para estrenar un nombre y `=` para cambiarlo."},
{"libro":"cpp","ruta":"/capitulos/variables","texto":"La estatua del reparto: allí un nombre solo se queda quieto si lleva const, y el libro se lo pone siempre que puede."}
]}
```

## La grieta

En GHCi, dos elevado a cien es un número de 31 cifras. Ahora pide la misma cuenta diciendo que el resultado es un `Int`:

```text
ghci> 2 ^ 100
1267650600228229401496703205376
ghci> 2 ^ 100 :: Int
0
```

**Cero.** Acabamos de decir que, en Haskell, lo mismo da siempre lo mismo. ¿Cómo puede una cuenta tener dos resultados?

## Ejercicios

1. **Dentro y fuera.** Sin ejecutarlo, di qué escribe este programa.

   ```text
   x :: Int
   x = 3

   suma :: Int -> Int
   suma x = x + 10

   main :: IO ()
   main = do
     print (suma 1)
     print x
   ```

2. **Tiro libre.** Añade al partido una función `tiroLibre`, que suma 1 punto, y una línea del acta, `minuto23`, en la que después del minuto 22 entra un tiro libre. Haz que el programa escriba solo el resultado del minuto 23.

3. **¿Qué falla?** Di qué pasa con cada una y por qué. En la (b), piensa antes si hay algún número que cumpla la ecuación.

   ```text
   (a)  nota = 7
        nota = 9
        main = print nota

   (b)  x = 2 * x
        main = print x

   (c)  main = print iva
        precioFinal p = p + iva
          where iva = p * 0.21
   ```

4. **La hipotenusa.** Escribe `hipotenusa :: Double -> Double -> Double`, que recibe los dos catetos. Usa `where` para dar nombre a los cuadrados. Con 3 y 4 tiene que dar 5.0.

5. **Una sola vez.** Con `total = 8 * 5`, escribe los renglones de la pizarra para `total + total`. ¿Cuántas multiplicaciones hace Haskell?

6. **De marcador a acta.** Este programa de Python lleva el saldo de una cuenta. Escríbelo en Haskell.

   ```text
   saldo = 100
   saldo = saldo - 30
   saldo = saldo + 50
   print(saldo)
   ```

::::{div}
:class: afondo
7. **El intermitente.** Define una lista infinita, `intermitente`, que sea `True`, `False`, `True`, `False`… y que hable de sí misma, como `unos`. Escribe sus cinco primeros elementos.

8. **El siguiente.** ¿Por qué no se puede escribir en Haskell una función `siguiente` como la de Python, que dé un número distinto cada vez que se la llama? ¿Qué tendría que recibir para poder hacer algo parecido?
::::

## Solucionario

1. 11 y 3. Dentro de `suma`, `x` es lo que se le da, un 1, y tapa a la `x` de fuera. Fuera, `x` sigue siendo 3.

2. Se añaden una función y una línea del acta, y `main` pregunta por ella:

   ```text
   tiroLibre :: Int -> Int
   tiroLibre puntos = puntos + 1

   minuto23 :: Int
   minuto23 = tiroLibre minuto22

   main :: IO ()
   main = print minuto23
   ```

   Escribe 45.

3. (a) No compila: `nota` está definida dos veces. (b) Compila, y al ejecutarse se para con `<<loop>>`. Hay un número que cumple la ecuación, el 0, pero Haskell no resuelve ecuaciones: solo cambia `x` por `2 * x`, y vuelve a encontrarse con `x`. (c) No compila: `iva` es un nombre de dentro de `precioFinal`, y `main` está fuera.

4. Por ejemplo:

   ```text
   hipotenusa :: Double -> Double -> Double
   hipotenusa a b = sqrt (a2 + b2)
     where
       a2 = a * a
       b2 = b * b
   ```

5. Una sola:

   ```text
     total + total
   = 8 * 5 + 8 * 5
   = 40 + 40
   = 80
   ```

   Los dos `8 * 5` son el mismo cálculo, el de `total`, y por eso cambian a la vez.

6. Un nombre para cada momento:

   ```text
   inicial :: Int
   inicial = 100

   trasElPago :: Int
   trasElPago = inicial - 30

   trasElIngreso :: Int
   trasElIngreso = trasElPago + 50

   main :: IO ()
   main = print trasElIngreso
   ```

   Escribe 120. Los nombres pueden ser otros, pero tienen que ser tres.

::::{div}
:class: afondo
7. La lista empieza con un `True` y un `False`, y después vuelve a empezar:

   ```text
   intermitente :: [Bool]
   intermitente = True : False : intermitente

   main :: IO ()
   main = print (take 5 intermitente)
   ```

   Escribe `[True,False,True,False,True]`.

8. Porque una función de Haskell, con lo mismo, da siempre lo mismo, y a `siguiente` no se le da nada: solo podría dar siempre el mismo número. La de Python puede porque lleva la cuenta en un marcador, `cuenta`, que cambia a escondidas. En Haskell, lo que cambia se tiene que ver: la función recibe la cuenta y devuelve la siguiente.

   ```text
   siguiente :: Int -> Int
   siguiente cuenta = cuenta + 1
   ```
::::
