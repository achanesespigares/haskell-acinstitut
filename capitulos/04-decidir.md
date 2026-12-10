---
title: "Decidir: guardas y patrones"
subtitle: La máquina de clasificar monedas
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En los bancos hay máquinas que clasifican monedas. Por dentro son muy sencillas: las monedas ruedan por una rampa con ranuras, cada una un poco más ancha que la anterior. Cada moneda pasa de largo por las que le quedan estrechas y cae en **la primera en la que cabe**.

Nadie le dice a la máquina qué moneda viene. Tampoco lo pregunta. Las ranuras, en el orden correcto, deciden solas.

Fíjate en dos detalles. El orden importa: si la ranura más ancha estuviera la primera, caerían todas en ella. Y al final de la rampa tiene que haber un cubo, por si llega una que no cabe en ninguna.

## La pregunta

El valor absoluto de `x` es `x` si es positivo, y `-x` si es negativo: **depende**. Pero en Haskell una ecuación dice qué es algo, y lo dice para siempre. ¿Cómo se escribe un «depende» con un signo igual?

## La idea

Con varias ecuaciones, puestas como las ranuras de la máquina. Haskell las prueba **de arriba abajo** y se queda con la primera que vale.

Hay dos clases de ranuras:

- las **guardas**, que hacen una pregunta: ¿es mayor que cero?
- los **patrones**, que miran la forma: ¿es justo un 1?

:::{important} La primera que vale, y solo esa
Cuando una ecuación vale, se usa, y las de debajo ni se miran.
:::

## Construcción

### 1 · Guardas: hacer preguntas

En matemáticas, el valor absoluto se escribe con una llave:

$$
|x| = \begin{cases} x & \text{si } x \ge 0 \\ -x & \text{en otro caso} \end{cases}
$$

En Haskell se escribe casi igual. En lugar de la llave, una barra vertical en cada línea, `|`, que se lee «si». Primero va la pregunta, y después, lo que vale:

:::{tip} Predice
¿Cuántas preguntas se harán para calcular `valorAbsoluto (-5)`? ¿Y para `valorAbsoluto 3`?
:::

```haskell
valorAbsoluto :: Int -> Int
valorAbsoluto x
  | x >= 0    = x
  | otherwise = -x

main :: IO ()
main = do
  print (valorAbsoluto (-5))
  print (valorAbsoluto 3)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-1.json","evaluador":{"decide":true},"config":{"etiqueta":"guardas","idea":"La caja «Preguntas» es la rampa con las ranuras. Mira en cuál cae cada número.","titulo":"El valor absoluto"}}
```

El −5 pasa de largo por la primera y cae en la segunda. El 3 cae en la primera, y la segunda ni se mira.

`otherwise` significa «en cualquier otro caso». Es el cubo del final: vale siempre, y por eso se pone en último lugar.

Ya tenemos la respuesta a la pregunta. Cada línea **sigue siendo una igualdad**, pero con una condición: `valorAbsoluto x` es igual a `x` cuando `x >= 0`, y es igual a `-x` cuando no. Un «depende» son varias igualdades, y cada una dice cuándo es cierta.

### 2 · El orden importa

:::{tip} Predice
¿Qué nota escribirá este programa para un 9.5?
:::

```haskell
nota :: Double -> String
nota n
  | n >= 5    = "aprobado"
  | n >= 9    = "sobresaliente"
  | otherwise = "suspenso"

main :: IO ()
main = putStrLn (nota 9.5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-2.json","evaluador":{"decide":true},"config":{"etiqueta":"el orden","idea":"La ranura más ancha está la primera.","titulo":"¿Aprobado o sobresaliente?"}}
```

Un 9.5 también es mayor que 5, así que cae en la primera ranura. La de `n >= 9` no sirve para nada: nadie llegará nunca hasta ella. Se arregla poniendo delante la más estrecha:

```text
nota n
  | n >= 9    = "sobresaliente"
  | n >= 5    = "aprobado"
  | otherwise = "suspenso"
```

Ahora la segunda línea solo la ven las notas que no han caído en la primera. Por eso basta con escribir `n >= 5`, y no hace falta añadir «y menor que 9».

:::{note} ¿No decías que el orden no importa?
En el capítulo 1 vimos que las definiciones se pueden escribir en cualquier orden. Y sigue siendo así: `nota` puede ir antes o después de `main`. Lo que tiene orden son las opciones **dentro** de una misma función, porque cada una lleva escondido un «si no ha valido ninguna de las anteriores».
:::

### 3 · Si no hay cubo al final

¿Y si una moneda no cae en ninguna ranura?

```haskell
clima :: Int -> String
clima grados
  | grados < 10 = "frío"
  | grados > 25 = "calor"

main :: IO ()
main = do
  putStrLn (clima 30)
  putStrLn (clima 18)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-3.json","evaluador":{"decide":true},"config":{"etiqueta":"falta un caso","idea":"Dos ranuras y ningún cubo. Con 30 grados no pasa nada.","titulo":"Ni frío ni calor"}}
```

El programa compila, funciona con 30 y se para con 18. Es un error peligroso, porque puede tardar meses en aparecer: hasta que llegue el primer día de 18 grados.

GHC lo sabe, pero si no le preguntas, se calla. Para que te lo diga, compila con `-Wall`, que pide todos los avisos:

```text
$ ghc -Wall programa.hs
programa.hs:2:1: warning: [GHC-62161] [-Wincomplete-patterns]
    Pattern match(es) are non-exhaustive
    In an equation for ‘clima’: Patterns of type ‘Int’ not matched: _
```

*Non-exhaustive* quiere decir «no están todos los casos». Acostúmbrate a usar siempre `-Wall`: es el mejor amigo de quien programa en Haskell.

### 4 · Patrones: reconocer la forma

A veces no hay nada que preguntar. El primero se lleva el oro; el segundo, la plata; el tercero, el bronce; y los demás, nada. En ese caso se escribe una ecuación para cada uno:

:::{tip} Predice
¿Cuántas ecuaciones se probarán para `medalla 2`? ¿Y para `medalla 7`?
:::

```haskell
medalla :: Int -> String
medalla 1 = "oro"
medalla 2 = "plata"
medalla 3 = "bronce"
medalla _ = "nada"

main :: IO ()
main = do
  putStrLn (medalla 2)
  putStrLn (medalla 7)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-4.json","evaluador":{"decide":true},"config":{"etiqueta":"patrones","idea":"Cuatro ecuaciones de la misma función. Se usa la primera que encaja.","titulo":"El podio"}}
```

Lo que va a la izquierda del igual es un **patrón**, un molde. `medalla 1` solo encaja con el 1. El guion bajo, `_`, encaja con **cualquier cosa**: quiere decir «lo que sea, me da igual». Es el cubo del final de los patrones.

En el fondo, un nombre también es un patrón. En `doble x = x + x`, la `x` encaja con cualquier cosa, como el guion bajo, pero además le pone nombre para poder usarla a la derecha.

Si te equivocas y pones el cubo el primero, GHC te avisa, esta vez sin que se lo pidas: *Pattern match is redundant*, «esta ecuación sobra».

### 5 · Mirar dos cosas a la vez

Los patrones brillan cuando hay que mirar varias cosas juntas. Piedra, papel o tijera: ¿quién gana?

```haskell
gana :: String -> String -> Bool
gana "piedra" "tijera" = True
gana "tijera" "papel"  = True
gana "papel"  "piedra" = True
gana _        _        = False

main :: IO ()
main = do
  print (gana "tijera" "papel")
  print (gana "papel" "papel")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-5.json","evaluador":{"decide":true},"config":{"etiqueta":"dos patrones","idea":"Para que una ecuación valga, tienen que encajar los dos.","titulo":"Piedra, papel o tijera"}}
```

Parece el reglamento del juego, porque **es** el reglamento del juego. Las tres maneras de ganar, y en cualquier otro caso, no ganas.

Un patrón también sirve para abrir paquetes. Dos datos que van juntos, como las coordenadas de un vector, se guardan en una **tupla**, entre paréntesis y separados por una coma. Y el patrón los saca:

```text
suma :: (Int, Int) -> (Int, Int) -> (Int, Int)
suma (a, b) (c, d) = (a + c, b + d)
```

Así, `suma (1, 2) (3, 4)` es `(4, 6)`. Es la regla del libro de Física, copiada tal cual.

### 6 · `if`, para los casos sencillos

También existe `if`, como en otros lenguajes:

```text
mayor :: Int -> Int -> Int
mayor a b = if a > b then a else b
```

Se lee «si `a > b`, entonces `a`; si no, `b`». Pero tiene una diferencia importante: el `else` es **obligatorio**. Y tiene sentido. En Haskell no se dan órdenes: todo son valores. Un `if` sin `else` sería como decir «el mayor es `a`, si `a > b`», y callarse. ¿Y si no? Tiene que valer algo.

¿Cuál de los tres usar?

| Si… | usa |
|---|---|
| tienes que preguntar: mayor, menor, par… | guardas |
| son casos concretos: un 1, un `"rojo"`… | patrones |
| es un sí o no, en medio de una cuenta | `if` |

::::{div}
:class: afondo
### 7 · Cómo está hecho el «y»

Para decir «y» se escribe `&&`: `3 > 2 && 2 > 5` es falso, porque lo segundo no se cumple. En muchos lenguajes, `&&` es una pieza especial. En Haskell es una función normal, hecha con patrones. Podemos fabricar la nuestra:

:::{tip} Predice
``1 `div` 0`` para el programa. ¿Se parará este?
:::

```haskell
y :: Bool -> Bool -> Bool
y False _ = False
y True  b = b

main :: IO ()
main = do
  print (y (3 > 2) (2 > 5))
  print (y False (1 `div` 0 == 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/04-decidir-6.json","evaluador":{"decide":true},"config":{"etiqueta":"a fondo","idea":"Para elegir ecuación hay que saber si lo primero es False o True. ¿Hay que saber algo de lo segundo?","titulo":"Un «y» hecho en casa"}}
```

No se para. El primer patrón dice: si lo primero es falso, el resultado es falso, **sea lo que sea lo segundo**. El guion bajo no lo mira, y lo que nadie mira no se calcula.

Fíjate en otra cosa: los patrones son los que **obligan a calcular**. En `y (3 > 2) (2 > 5)` no se puede elegir ecuación sin saber si `3 > 2` es verdad, así que se calcula. `2 > 5`, en cambio, espera hasta el final. Esta es la mitad del secreto de la pereza, y la otra mitad llega en el capítulo 16.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Hacer preguntas | Guardas: `\| x >= 0 = …` | `if`, `elif`, `else` | `if … then … else` |
| Reconocer formas | Una ecuación por caso | `match` y `case` | `match`, o una línea por caso |
| ¿Se prueban en orden? | Sí, y gana la primera | Sí, y gana la primera | Sí, y gana la primera |
| ¿Puede faltar el `else`? | No: no compila | Sí | No: no compila |
| ¿Y si falta un caso? | Compila, y se para si llega. Con `-Wall`, avisa | La función devuelve `None`, sin avisar | **No compila**: *Missing cases* |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Lean no perdona, y tiene un buen motivo: allí una función con casos es una demostración por casos, y una demostración a la que le falta uno no demuestra nada.
:::

## Conexiones

- **Matemáticas.** Las guardas son una **función definida a trozos**. La próxima vez que veas una llave con varias líneas, léela como una rampa con ranuras.
- **Biología.** Para saber qué planta tienes delante se usan las **claves dicotómicas**: ¿tiene las hojas en forma de aguja? Si no, ¿el borde es liso? Cada respuesta lleva a la siguiente pregunta, hasta que queda una sola especie.
- **Impuestos.** En la declaración de la renta hay **tramos**: hasta cierta cantidad se paga un porcentaje, y a partir de ahí, otro. Es una función con guardas.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/decidir","texto":"Allí `if` también vale algo, y `match` no te deja olvidar ningún caso: si falta uno, no compila."},
{"libro":"python","ruta":"/capitulos/condicionales","texto":"`if`, `elif` y `else`: las mismas ranuras, pero en ellas se guardan órdenes y no valores."},
{"libro":"lean","ruta":"/capitulos/disyuncion","texto":"Demostrar por casos. Si los cubres todos, queda demostrado; si falta uno, no."}
]}
```

## La grieta

Ya sabes decidir. Falta lo otro que hace todo programa: **repetir**. Para sumar los números del 1 al 100, en otros lenguajes se usa un bucle: una variable que empieza en 0 y va cambiando, cien veces. Pero en Haskell nada cambia. Ni hay bucles.

Solo queda una salida, y es un poco rara: que una función **se use a sí misma**. La suma hasta 100 es 100 más la suma hasta 99.

Pero en el capítulo 2 vimos qué pasa cuando algo se define con su propio nombre. `x = x + 1` se mordía la cola. ¿Por qué esto iba a ser distinto?

## Ejercicios

1. **¿En qué ranura?** ¿Qué escribe este programa? Di, para cada número, cuántas preguntas se hacen.

   ```text
   talla :: Int -> String
   talla cm
     | cm < 160  = "S"
     | cm < 175  = "M"
     | cm < 190  = "L"
     | otherwise = "XL"

   main :: IO ()
   main = do
     putStrLn (talla 150)
     putStrLn (talla 180)
     putStrLn (talla 200)
   ```

2. **La entrada del cine.** Escribe `entrada :: Int -> Int`, que recibe la edad y devuelve el precio: los menores de 4 años no pagan; los menores de 14, 5 euros; a partir de 65 años, 6 euros; y los demás, 9 euros.

3. **El semáforo.** Escribe con patrones `semaforo :: String -> String`: con `"rojo"` devuelve `"para"`; con `"ámbar"`, `"frena"`; con `"verde"`, `"pasa"`; y con cualquier otra cosa, `"llama al técnico"`.

4. **Encuentra el fallo.** Este programa tendría que escribir `sábado`, y escribe `laborable`. ¿Por qué? ¿Cómo se arregla?

   ```text
   dia :: Int -> String
   dia _ = "laborable"
   dia 6 = "sábado"
   dia 7 = "domingo"

   main :: IO ()
   main = putStrLn (dia 6)
   ```

5. **El signo.** Escribe `signo :: Int -> Int`, que da 1 si el número es positivo, −1 si es negativo y 0 si es cero. Puedes mezclar: un patrón para el 0 y guardas para los demás.

6. **La distancia.** Un punto del plano es una tupla de dos `Double`. Escribe `distancia`, que recibe dos puntos y devuelve la distancia que hay entre ellos. La raíz cuadrada es `sqrt`. Con `(1, 2)` y `(4, 6)` tiene que dar 5.

::::{div}
:class: afondo
7. **El «o».** Escribe con patrones `o :: Bool -> Bool -> Bool`, que es verdad si lo es alguno de los dos. Hazlo de manera que ``o True (1 `div` 0 == 1)`` dé `True` sin que el programa se pare. ¿Qué pasará con ``o (1 `div` 0 == 1) True``?

8. **Los bisiestos.** Un año es bisiesto si se puede dividir entre 4; pero los que se pueden dividir entre 100 no lo son, salvo que también se puedan dividir entre 400. Escríbelo con guardas. Después, intenta escribirlo con una sola ecuación, sin guardas, con `&&` y `||`.
::::

## Solucionario

1. Escribe `S`, `L` y `XL`. Para 150 se hace una pregunta; para 180, tres; y para 200, tres también, que dan falso, y acaba en `otherwise`.

2. El orden de las dos primeras importa: un niño de 3 años también es menor de 14.

   ```text
   entrada :: Int -> Int
   entrada edad
     | edad < 4   = 0
     | edad < 14  = 5
     | edad >= 65 = 6
     | otherwise  = 9
   ```

3. Una ecuación para cada color, y el guion bajo al final:

   ```text
   semaforo :: String -> String
   semaforo "rojo"  = "para"
   semaforo "ámbar" = "frena"
   semaforo "verde" = "pasa"
   semaforo _       = "llama al técnico"
   ```

4. El guion bajo encaja con todo y está el primero, así que todos los días caen ahí. Es la ranura ancha al principio de la rampa. Se arregla pasando esa ecuación al final. GHC ya lo avisaba: *Pattern match is redundant*, en las otras dos.

5. Primero el patrón y después las guardas:

   ```text
   signo :: Int -> Int
   signo 0 = 0
   signo n
     | n > 0     = 1
     | otherwise = -1
   ```

6. El patrón abre las dos tuplas, y a la derecha va el teorema de Pitágoras:

   ```text
   distancia :: (Double, Double) -> (Double, Double) -> Double
   distancia (a, b) (c, d) = sqrt ((c - a) ^ 2 + (d - b) ^ 2)
   ```

   Escribe `5.0`.

::::{div}
:class: afondo
7. Si lo primero es verdad, ya está, y lo segundo ni se mira:

   ```text
   o :: Bool -> Bool -> Bool
   o True  _ = True
   o False b = b
   ```

   ``o (1 `div` 0 == 1) True`` **se para**: para elegir ecuación hay que saber si lo primero es `True` o `False`, y al calcularlo se divide entre cero. Da igual que lo segundo sea verdad. El mismo «o», con los datos al revés, no es igual de prudente.

8. Con guardas, de la ranura más estrecha a la más ancha:

   ```text
   bisiesto :: Int -> Bool
   bisiesto a
     | a `mod` 400 == 0 = True
     | a `mod` 100 == 0 = False
     | a `mod` 4   == 0 = True
     | otherwise        = False
   ```

   Con una sola ecuación:

   ```text
   bisiesto a = a `mod` 4 == 0 && (a `mod` 100 /= 0 || a `mod` 400 == 0)
   ```

   Cuando las guardas solo devuelven `True` o `False`, casi siempre sobran: la propia pregunta ya es la respuesta.
::::
