---
title: "Repetir sin bucles: la recursión"
subtitle: Las muñecas rusas
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Te regalan una muñeca rusa, una *matrioska*. ¿Cuántas muñecas hay en total?

Por fuera no se sabe. Así que la abres, y dentro hay otra más pequeña. Ahora la pregunta es la misma, pero **para una muñeca más pequeña**: ¿cuántas hay en esta? Cuando lo sepas, le sumas 1, la que tienes en la mano, y ya está.

La abres, y dentro hay otra. Y otra. Hasta que llegas a una muy pequeña, maciza, que no se abre. Para esa no hay que preguntar nada: hay una.

Y entonces empiezas a cerrarlas, de dentro afuera, contando: una, dos, tres, cuatro.

## La pregunta

Para sumar los números del 1 al 100 sin bucles, una función tiene que usarse a sí misma. Pero `x = x + 1` también se usaba a sí misma, y se mordía la cola. ¿Por qué esto es distinto?

## La idea

Para resolver un problema grande, se resuelve **el mismo problema, pero más pequeño**, y con eso se completa el grande. A esto se le llama **recursión**.

Siempre tiene dos partes:

- **El caso pequeño**, que se contesta sin preguntar a nadie. Es la muñeca maciza.
- **El caso grande**, que usa la respuesta de uno más pequeño. Es la muñeca que se abre.

:::{important} Dos reglas para que una recursión acabe
1. Hay un caso que se contesta directamente.
2. Cada paso se acerca a él.
:::

## Construcción

### 1 · Sumar hasta cuatro

La suma de los números del 1 al 4 es 4 más la suma de los números del 1 al 3. En general, la suma hasta `n` es `n` más la suma hasta `n - 1`. ¿Y la suma hasta 0? Cero: no hay nada que sumar.

Dicho en Haskell, son dos ecuaciones, con los patrones del capítulo anterior:

:::{tip} Predice
¿Cuándo se hace la primera suma: al principio, o después de haber abierto todas las muñecas?
:::

```haskell
suma :: Int -> Int
suma 0 = 0
suma n = n + suma (n - 1)

main :: IO ()
main = print (suma 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-1.json","evaluador":{"calla":["-"]},"config":{"etiqueta":"recursión","idea":"Mira la forma que va tomando la pizarra: crece al abrir las muñecas y se recoge al cerrarlas.","titulo":"La suma hasta 4","entera":true,"notas":{"2":"La muñeca del 4 se ha abierto, y dentro está la del 3.","6":"<b>Es la muñeca maciza</b>: ya no hay que preguntar más. Ahora se van cerrando.","10":"Todas cerradas."}}}
```

La pizarra dibuja una montaña tumbada. En la **subida** no se suma nada: solo se van dejando cuentas a medias. En la **bajada** se van haciendo, empezando por la última.

Y ahora se ve por qué no se muerde la cola. Para saber cuánto vale `x` en `x = x + 1`, hay que saber cuánto vale… `x`. Es **la misma** pregunta, y no se acaba nunca. Pero para saber cuánto vale `suma 4` hay que saber cuánto vale `suma 3`. Es **otra** pregunta, y más fácil. Una muñeca contiene a otra más pequeña; nunca se contiene a sí misma.

Con esto, la suma hasta 100 ya está hecha. No hay que cambiar nada:

```text
ghci> suma 100
5050
```

### 2 · Cuando falla una de las dos reglas

**Sin el caso pequeño.** Si quitas la línea `suma 0 = 0`, la cuenta pasa por el 0 sin enterarse, y sigue: −1, −2, −3… No hay muñeca maciza.

**Con el caso pequeño mal puesto.** Es el error del capítulo anterior: si `suma n` va primero, encaja con todo, y el 0 no llega nunca a la segunda línea. GHC te avisa: *Pattern match is redundant*.

**Sin acercarse.** Con las dos líneas en su sitio, ¿qué pasa con `suma (-1)`? Que pregunta por `suma (-2)`, que pregunta por `suma (-3)`… El caso pequeño existe, pero vamos en dirección contraria.

En los tres casos pasa lo mismo: el programa va abriendo muñecas hasta que se queda sin memoria. Si uno tuyo se queda pensando y no contesta, sospecha de esto. (Se para con `Ctrl` + `C`).

Para el tercero hay un buen arreglo: cambiar el patrón por una guarda, y que el caso pequeño no sea solo el 0.

```text
suma n
  | n <= 0    = 0
  | otherwise = n + suma (n - 1)
```

### 3 · Cómo se piensa

Para escribir una función recursiva, contesta a tres preguntas. Vamos a hacerlo con un ejemplo: ¿cuántas cifras tiene un número?

1. **¿Cuál es el caso más fácil?** Un número menor que 10 tiene una cifra.
2. **¿Cómo lo hago más pequeño?** Quitándole la última cifra. Es dividir entre 10 sin decimales: ``2026 `div` 10`` es 202.
3. **Si ya supiera la respuesta del pequeño, ¿qué faltaría?** Si 202 tiene tres cifras, 2026 tiene una más.

La tercera es la importante. **No intentes seguir con la cabeza todas las muñecas.** Confía en que la pequeña está bien resuelta, y piensa solo en el último paso.

```haskell
cifras :: Int -> Int
cifras n
  | n < 10    = 1
  | otherwise = 1 + cifras (n `div` 10)

main :: IO ()
main = print (cifras 2026)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-2.json","evaluador":{"calla":["div"]},"config":{"etiqueta":"tres preguntas","idea":"La misma montaña, pero el número no baja de uno en uno: pierde una cifra en cada paso.","titulo":"¿Cuántas cifras tiene 2026?","entera":true}}
```

### 4 · Una recursión que no crece

Hay recursiones sin montaña. La más famosa tiene más de dos mil años: es el **algoritmo de Euclides**, que calcula el máximo común divisor de dos números. No hay que descomponer en factores. Dice así: el máximo común divisor de `a` y `b` es el mismo que el de `b` y el resto de dividir `a` entre `b`. Y cuando el resto es 0, ya está.

:::{tip} Predice
¿Cuántas veces hará falta dividir para 48 y 18?
:::

```haskell
mcd :: Int -> Int -> Int
mcd a 0 = a
mcd a b = mcd b (a `mod` b)

main :: IO ()
main = print (mcd 48 18)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-3.json","config":{"etiqueta":"Euclides","idea":"Los números se hacen pequeños, pero la pizarra no crece.","titulo":"El máximo común divisor"}}
```

Tres divisiones y ya está: 6. Aquí no queda ninguna cuenta a medias. La respuesta de la muñeca pequeña **ya es** la de la grande, así que al llegar al final no hay nada que cerrar.

### 5 · Dos muñecas dentro de cada una

La sucesión de **Fibonacci** empieza por 0 y 1, y cada número es la suma de los dos anteriores: 0, 1, 1, 2, 3, 5, 8, 13… Se escribe casi sola:

:::{tip} Predice
Para calcular `fib 4` hay que calcular `fib 3` y `fib 2`. ¿Cuántas veces se calculará `fib 2`?
:::

```haskell
fib :: Int -> Int
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)

main :: IO ()
main = print (fib 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-4.json","evaluador":{"arbol":"fib","calla":["-"]},"config":{"etiqueta":"dos llamadas","idea":"Cada muñeca lleva dos dentro, y sale un árbol. Fíjate en las del borde granate.","titulo":"Fibonacci"}}
```

Dos veces. `fib 1`, tres. La función es correcta, pero **repite trabajo**: cada rama empieza desde cero, sin saber que la de al lado ya lo ha calculado. Y la cosa empeora muy deprisa:

| Se calcula | Vale | Llamadas |
|---|---|---|
| `fib 4` | 3 | 9 |
| `fib 10` | 55 | 177 |
| `fib 20` | 6765 | 21 891 |
| `fib 30` | 832 040 | 2 692 537 |
| `fib 40` | 102 334 155 | 331 160 281 |

¿No decíamos que Haskell calcula las cosas una sola vez? Lo hace con **un mismo nombre**: si `x` sale dos veces, es un solo cálculo. Pero aquí `fib (n - 1)` y `fib (n - 2)` son dos cálculos distintos, y Haskell no se acuerda de las funciones que ya ha hecho. Hay una manera mucho mejor de escribirla, y la tienes en el ejercicio 7.

::::{div}
:class: afondo
### 6 · Llevar la cuenta en la mano

¿Se puede sumar sin montaña, como en Euclides? La idea es llevar el total en la mano: en lugar de dejar sumas a medias para la vuelta, se van haciendo a la ida. Hace falta un dato más, el total, que empieza en 0. Se llama **acumulador**.

:::{tip} Predice
¿Qué irá valiendo el total: 4, 7, 9 y 10?
:::

```haskell
sumaCon :: Int -> Int -> Int
sumaCon total 0 = total
sumaCon total n = sumaCon (total + n) (n - 1)

main :: IO ()
main = print (sumaCon 0 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/05-recursion-5.json","evaluador":{"calla":["-"]},"config":{"etiqueta":"a fondo","idea":"Mira qué pasa con el total en cada paso. Quizá no es lo que esperabas.","titulo":"La suma, con acumulador","entera":true}}
```

¡Sorpresa! La montaña ha vuelto. Nadie ha preguntado cuánto vale el total, y lo que nadie pregunta no se calcula. Así que las sumas se van apuntando, una detrás de otra: `0 + 4 + 3 + 2 + 1`.

En otros lenguajes, el acumulador ahorra memoria. En Haskell, la pereza lo estropea, si no se le dice que se dé prisa. Cómo se le dice es el asunto del capítulo 18. (Y hay una ayuda: si compilas con `ghc -O`, GHC suele darse cuenta él solo).
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Lo normal para repetir | Recursión | Un bucle: `for` o `while` | Recursión |
| `suma` hasta 1000, con recursión | 500500 | `RecursionError`: solo deja abrir unas mil muñecas | 500500 |
| Una recursión que no acaba | Compila, y se queda sin memoria | `RecursionError` al ejecutar | **No compila** |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. (En Haskell, hasta un millón también va bien). En Lean hay que **convencer** al compilador de que la función acaba. Si escribes nuestra `suma` para números que pueden ser negativos, la rechaza: *fail to show termination*. Ha visto la trampa de `suma (-1)`.
:::

## Conexiones

- **Matemáticas.** La recursión es la **inducción**, vista desde el otro lado. Para demostrar algo por inducción, lo compruebas en el caso más pequeño y después demuestras que, si vale para $n-1$, vale para $n$. Son las dos mismas partes. Y la misma confianza: «supongamos que ya está hecho para el anterior».
- **Naturaleza.** Un árbol es un tronco del que salen ramas, y cada rama es… un árbol más pequeño. Un romanesco está hecho de romanescos. A esas formas se las llama **fractales**.
- **Historia.** Euclides escribió su algoritmo hacia el año 300 antes de Cristo, en el libro VII de los *Elementos*. Es uno de los más antiguos que se conocen, y se sigue usando: está, por ejemplo, dentro del cifrado RSA.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/induccion","texto":"La inducción: las mismas dos partes, pero en lugar de calcular un número, se demuestra un teorema."},
{"libro":"python","ruta":"/capitulos/bucles","texto":"Así se repite allí: con una variable que va cambiando. Es el marcador, en lugar del acta."},
{"libro":"c","ruta":"/capitulos/pila","texto":"Dónde se guardan las cuentas a medias mientras se abren muñecas: la pila, vista en la memoria."}
]}
```

## La grieta

Hasta ahora, las muñecas eran números: el 4 lleva dentro el 3, y el 3 lleva dentro el 2. Eso sirve para sumar 1 + 2 + 3 + 4.

Pero tienes un tique de la compra: 12, 7, 30 y 5 euros. Esos números no siguen ningún orden. Desde el 30 no se puede adivinar el 5. Hay que **guardarlos** en algún sitio.

Una lista es lo que hace falta. Y ahora, la pregunta: ¿cómo se abre una lista, como si fuera una muñeca rusa?

## Ejercicios

1. **En la pizarra.** Escribe con lápiz y papel todos los pasos de `misterio 4`. ¿Qué calcula esta función?

   ```text
   misterio :: Int -> Int
   misterio 0 = 1
   misterio n = 2 * misterio (n - 1)
   ```

2. **El factorial.** El factorial de 5 es 5 · 4 · 3 · 2 · 1 = 120. Escribe `factorial :: Integer -> Integer`. El factorial de 0 es 1.

3. **La potencia.** Escribe `potencia :: Integer -> Integer -> Integer` sin usar `^`. Con 2 y 10 tiene que dar 1024. Contesta primero a las tres preguntas del apartado 3.

4. **Encuentra el fallo.** Estas dos funciones no acaban nunca. Di cuál de las reglas falla en cada una, y arréglalas.

   ```text
   cuentaAtras :: Int -> String
   cuentaAtras n = cuentaAtras (n - 1)
   cuentaAtras 0 = "¡Despegue!"

   pares :: Int -> Int
   pares 0 = 0
   pares n = n + pares (n - 2)

   main :: IO ()
   main = do
     putStrLn (cuentaAtras 10)
     print (pares 7)
   ```

5. **Sumar las cifras.** Escribe `sumaCifras :: Int -> Int`. Con 2026 tiene que dar 10. Te servirá la función `cifras`, y recuerda que ``2026 `mod` 10`` es la última cifra.

6. **Repetir un texto.** Escribe `repite :: Int -> String -> String`, de manera que `repite 3 "ja"` dé `"jajaja"`. Para juntar dos textos se usa `++`.

::::{div}
:class: afondo
7. **Fibonacci, deprisa.** En lugar de ir hacia atrás, se puede ir hacia delante con los dos últimos números en la mano: de 0 y 1 se pasa a 1 y 1, después a 1 y 2, a 2 y 3… Completa esta función. ¿Cuántas llamadas hace para `fib 90`?

   ```text
   fib :: Int -> Int
   fib n = avanza 0 1 n

   avanza :: Int -> Int -> Int -> Int
   avanza a b 0 = a
   avanza a b n = ¿?
   ```

8. **Las torres de Hanói.** Hay que pasar una torre de discos de un palo a otro, de uno en uno y sin poner nunca un disco encima de otro más pequeño, con la ayuda de un tercer palo. Para mover `n` discos: se mueven los `n - 1` de arriba al palo libre, se mueve el grande, y se vuelven a mover los `n - 1` encima. Escribe `hanoi :: Integer -> Integer`, que diga **cuántos movimientos** hacen falta. La leyenda habla de una torre de 64 discos. ¿Te suena el resultado?
::::

## Solucionario

1. Se abre hasta el 0, y después se multiplica al cerrar:

   ```text
     misterio 4
   = 2 * misterio 3
   = 2 * (2 * misterio 2)
   = 2 * (2 * (2 * misterio 1))
   = 2 * (2 * (2 * (2 * misterio 0)))
   = 2 * (2 * (2 * (2 * 1)))
   = 2 * (2 * (2 * 2))
   = 2 * (2 * 4)
   = 2 * 8
   = 16
   ```

   Calcula las potencias de 2: `misterio n` es 2ⁿ.

2. Casi igual que la suma, pero multiplicando. El caso pequeño tiene que dar 1; si diera 0, todo sería 0.

   ```text
   factorial :: Integer -> Integer
   factorial 0 = 1
   factorial n = n * factorial (n - 1)
   ```

3. El caso más fácil es elevar a 0, que da 1. Se hace más pequeño bajando el exponente. Y si ya supieras 2⁹, faltaría multiplicar una vez más por 2.

   ```text
   potencia :: Integer -> Integer -> Integer
   potencia _ 0 = 1
   potencia x n = x * potencia x (n - 1)
   ```

4. En `cuentaAtras`, el caso pequeño está el segundo, y `cuentaAtras n` encaja con todo, también con el 0. Basta con cambiar las líneas de orden. En `pares` sí se acerca, pero **se lo salta**: desde el 7 pasa por 5, 3, 1 y −1, y no pisa el 0. Se arregla con una guarda:

   ```text
   pares n
     | n <= 0    = 0
     | otherwise = n + pares (n - 2)
   ```

5. La última cifra, más la suma de las demás:

   ```text
   sumaCifras :: Int -> Int
   sumaCifras n
     | n < 10    = n
     | otherwise = n `mod` 10 + sumaCifras (n `div` 10)
   ```

6. El caso pequeño es el texto vacío:

   ```text
   repite :: Int -> String -> String
   repite 0 _     = ""
   repite n texto = texto ++ repite (n - 1) texto
   ```

::::{div}
:class: afondo
7. Se avanza un puesto, y queda uno menos:

   ```text
   avanza a b n = avanza b (a + b) (n - 1)
   ```

   Para `fib 90` hace 91 llamadas a `avanza`, en lugar de más de nueve trillones, y contesta al momento: 2880067194370816120.

8. Dos torres de `n - 1` discos y un movimiento:

   ```text
   hanoi :: Integer -> Integer
   hanoi 0 = 0
   hanoi n = 2 * hanoi (n - 1) + 1
   ```

   Para 64 discos hacen falta 18446744073709551615 movimientos. Es 2⁶⁴ − 1: ¡los mismos que los granos de trigo del ajedrez, en el capítulo 3! A uno por segundo, se tardarían más de 580 000 millones de años.
::::
