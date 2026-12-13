---
title: GHC y GHCi
subtitle: Un programa hecho de igualdades
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Abres una hoja de cálculo para saber cuánto te va a costar una compra. En una casilla escribes el precio. En otra, las unidades. Y en la de arriba del todo, porque es la que te importa, pones el total: `= precio * unidades`.

Fíjate en lo que **no** has hecho. No has dicho «primero lee el precio, después lee las unidades, después multiplícalos». Solo has dicho **qué es** el total. Tampoco te has preocupado del orden: el total está escrito antes que el precio, y la hoja se las arregla.

## La pregunta

¿Se puede escribir un programa entero así, diciendo qué es cada cosa en lugar de qué hay que hacer?

## La idea

Sí, y ese es el plan de Haskell. Un programa es una lista de **ecuaciones**:

```text
doble x = x + x
```

Esto no es una orden. Es una igualdad, la de las matemáticas: el doble de *x*, sea quien sea *x*, es *x* + *x*. Y si dos cosas son iguales, donde está una se puede poner la otra.

Eso es todo lo que hace Haskell para calcular: **cambiar una cosa por otra igual**, una vez y otra, hasta que no queda nada que cambiar. Lo mismo que haces tú en la pizarra:

$$
\text{doble}\;5 \;=\; 5 + 5 \;=\; 10
$$

Para usarlo hay dos herramientas, que vienen juntas:

- **GHCi**, para **preguntar**. Le escribes una expresión y te contesta cuánto vale.
- **GHC**, para **compilar**. Traduce tu programa entero y crea otro que se ejecuta solo.

:::{important} El = de Haskell es el de las matemáticas
En la mayoría de los lenguajes, `x = 5` es una orden: guarda un 5 en `x`. En Haskell es una afirmación: `x` **es** 5. Parece un matiz, y es la diferencia de la que sale todo lo demás.
:::

## Construcción

### 1 · Preguntar

Si has instalado Haskell con [GHCup](https://www.haskell.org/ghcup/), abre una terminal y escribe `ghci`. Aparece el indicador `ghci>`, que quiere decir «pregunta». Se sale con `:quit`.

```text
$ ghci
GHCi, version 9.14.2: https://www.haskell.org/ghc/  :? for help
ghci> 2 + 3 * 4
14
ghci> 7 / 2
3.5
ghci> div 7 2
3
ghci> sqrt 16
4.0
ghci> max 3 7
7
```

Las cuentas, como en una calculadora. `div` es la división entera, la de «¿cuántas veces cabe?». `sqrt` es la raíz cuadrada. `max`, el mayor de dos números.

Mira cómo se usan: `max 3 7`, **sin paréntesis y sin comas**. En matemáticas escribirías $\max(3, 7)$. En Haskell, el nombre de la función, un espacio, y lo que se le da.

Los paréntesis sirven para agrupar, como siempre. Hacen falta cuando lo que se le da es una cuenta:

:::{tip} Predice
¿Cuánto vale `max (2 + 3) 4`? ¿Y qué habría que calcular primero?
:::

```haskell
main :: IO ()
main = print (max (2 + 3) 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-1.json","config":{"etiqueta":"preguntar","idea":"Un programa que hace una sola pregunta. Lo que va delante, main = print, lo verás en el apartado 4.","titulo":"El mayor de dos números"}}
```

Cada renglón de la pizarra es igual que el anterior. Al final queda un 5, que ya no se puede cambiar por nada más sencillo: es la respuesta.

### 2 · Definir

Ahora, una función tuya. Escribe estas dos líneas en un archivo llamado `doble.hs`:

```text
doble :: Int -> Int
doble x = x + x
```

La segunda línea es la ecuación. La primera es su **firma**, y dice de qué va la función: `::` se lee «es de tipo», `Int` son los números enteros, y la flecha va de lo que recibe a lo que devuelve. En matemáticas se escribe casi igual:

$$
\text{doble} : \mathbb{Z} \to \mathbb{Z} \qquad\qquad \text{doble}(x) = x + x
$$

Abre GHCi con ese archivo, y la función ya está ahí:

```text
$ ghci doble.hs
ghci> doble 21
42
ghci> doble (3 + 4)
14
```

Si cambias el archivo, `:reload` lo vuelve a leer.

:::{tip} Predice
En `doble (doble 3)` hay dos dobles. ¿Cuál se calcula primero, el de dentro o el de fuera?
:::

```haskell
doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (doble (doble 3))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-2.json","config":{"etiqueta":"ecuación","idea":"La ecuación vale para cualquier x. También para un x que todavía no se ha calculado.","titulo":"El doble del doble"}}
```

**El de fuera.** Quizá esperabas lo contrario. La ecuación dice que `doble x` es `x + x`, y no le hace falta saber cuánto vale `x` para usarla: pone `doble 3 + doble 3`, tal cual. Solo después, para poder sumar, hay que calcular `doble 3`.

¿Y no es hacer el trabajo dos veces? No. Los dos `doble 3` llevan un subrayado de puntos porque son el mismo: Haskell sabe que los dos son la misma `x`, lo calcula **una sola vez**, y el resultado aparece en los dos sitios.

### 3 · El orden no importa

Volvamos a la hoja de cálculo. Aquí está la compra del principio, con el total arriba del todo.

:::{tip} Predice
`total` usa `precio` y `unidades`, que están escritos más abajo. ¿Funcionará?
:::

```haskell
main :: IO ()
main = print total

total :: Int
total = precio * unidades

precio :: Int
precio = 5

unidades :: Int
unidades = 3
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-3.json","config":{"etiqueta":"orden","idea":"Cada nombre tiene una casilla en la memoria. Mira cuándo se llena la de total.","titulo":"La hoja de cálculo"}}
```

Funciona. Una lista de igualdades no se lee de arriba abajo: es verdad entera. Cuando a Haskell le hace falta el precio, busca qué es el precio, esté donde esté.

Mira también la memoria. `precio` y `unidades` ya son números: ahí no hay nada que calcular. `total`, en cambio, empieza **pendiente**. Haskell sabe cómo calcularlo, pero espera a que alguien pregunte.

### 4 · Un programa que se ejecuta solo

Para que otra persona use tu programa no le vas a pedir que abra GHCi. Hay que **compilarlo**.

Todo programa necesita una ecuación con un nombre especial, `main`, que en inglés quiere decir «principal». Es lo que se pone en marcha.

```haskell
main :: IO ()
main = putStrLn "Hola, mundo"
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-4.json","config":{"etiqueta":"main","idea":"No hay ninguna cuenta que hacer. Solo algo que escribir.","titulo":"Hola, mundo"}}
```

En la terminal hay dos órdenes. `ghc programa.hs` compila: lee el programa, lo repasa y, si está bien, crea otro archivo, `programa`. `./programa` lo ejecuta.

`putStrLn` escribe un texto y salta de línea. `print`, que ya has visto, escribe cuánto vale algo. Las dos **hacen** algo, y eso las distingue de `doble` o de `max`, que solo **valen** algo. Haskell apunta esa diferencia en la firma:

- `doble :: Int -> Int` va de un entero a un entero. Nada más. Puedes estar seguro de que no escribe en la terminal, no abre archivos y no mira la hora.
- `main :: IO ()` es una **acción**: algo que, al ejecutarse, habla con el mundo. `IO` viene de *input/output*, entrada y salida. Los paréntesis vacíos, `()`, dicen que no devuelve nada que interese.

De momento, quédate con eso. `IO` tiene su propio capítulo, el 19.

### 5 · Cuando no compila

¿Y si una función dice que va de un entero a un entero, pero intenta escribir en la terminal?

```haskell
doble :: Int -> Int
doble x = putStrLn "Hola"

main :: IO ()
main = print (doble 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-5.json","config":{"etiqueta":"no compila","idea":"La firma promete un entero, y la ecuación hace otra cosa.","titulo":"Una promesa incumplida"}}
```

GHC no lo deja pasar. La firma promete un `Int`, y `putStrLn "Hola"` no es un `Int`: es una acción, un `IO ()`. El mensaje se lee así:

- `programa.hs:2:11: error:` es el sitio: el archivo, la línea 2, la columna 11.
- `[GHC-83865]` es el número del error. En [errors.haskell.org](https://errors.haskell.org/messages/GHC-83865/) hay una página para cada uno, con ejemplos.
- `expected type ‘Int’` es lo que esperaba; `actual type ‘IO ()’`, lo que ha encontrado.

Este es, con mucha diferencia, el error que más vas a ver: **los tipos no casan**. Aquí hay otro igual.

:::{tip} Predice
`doble` pide un entero. ¿Qué dirá GHC si le das un texto?
:::

```haskell
doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (doble "tres")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-6.json","config":{"etiqueta":"no compila","idea":"El doble de un texto no tiene sentido. GHC se da cuenta sin ejecutar nada.","titulo":"El doble de «tres»"}}
```

`String` es el tipo de los textos. Esperaba un `Int`, `Expected`, y ha encontrado un `String`, `Actual`.

Los mensajes están en inglés, y en este libro los verás tal cual, como en tu ordenador. Al principio imponen. Busca siempre esas dos palabras, *expected* y *actual*: casi todo lo demás son detalles.

### 6 · Lo que nadie pregunta

Dividir entre cero es imposible. Aquí hay dos ecuaciones, y una de ellas lo hace.

:::{tip} Predice
¿Qué pasará al ejecutarlo? ¿Se parará el programa?
:::

```haskell
main :: IO ()
main = print bueno

bueno :: Int
bueno = 7 `div` 2

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-7.json","config":{"etiqueta":"pendiente","idea":"La ecuación de roto no se puede calcular. Mira su casilla en la memoria.","titulo":"Una división imposible"}}
```

No pasa nada. El programa escribe un 3 y termina tan tranquilo. `roto` está definido, pero nadie ha preguntado cuánto vale, así que Haskell ni lo ha intentado. Su casilla se queda pendiente para siempre.

(Las comillas inclinadas de `` 7 `div` 2 `` permiten poner la función en medio, como un signo. Es lo mismo que `div 7 2`.)

Si alguien pregunta, entonces sí:

```haskell
main :: IO ()
main = print roto

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/01-ghci-8.json","config":{"etiqueta":"se para","idea":"El mismo cálculo imposible. Ahora, alguien lo necesita.","titulo":"Ahora alguien pregunta"}}
```

El programa compila: GHC comprueba que los tipos casan, y casan. El fallo solo se ve al ejecutarlo. La terminal dice `divide by zero`, «división entre cero», y el programa deja el código de salida 1, que quiere decir que algo ha ido mal.

Calcular solo lo que hace falta es la **pereza** de Haskell. Es lo que más lo distingue de los demás lenguajes, y la protagonista de la parte IV.

::::{div}
:class: afondo
### 7 · GHC también comparte

Has visto que `doble 3` aparece dos veces y se calcula una. ¿Es un adorno de la pizarra, o GHC lo hace de verdad? Se puede mirar.

Antes de crear el programa, GHC traduce tu código a un lenguaje intermedio, mucho más pequeño, llamado **Core**. Con esta orden lo enseña:

```text
ghc -ddump-simpl -dsuppress-all -dsuppress-uniques programa.hs
```

Para el programa de `doble (doble 3)`, la parte que importa es esta:

```text
main
  = print
      $fShowInt
      (let { x = let { x1 = I# 3# } in + $fNumInt x1 x1 } in
       + $fNumInt x x)
```

Hay que leerlo con calma. `let { x = … } in` pone un nombre: a partir de ahí, `x` es eso. GHC ya ha usado la ecuación de `doble` dos veces, y al `doble 3` de dentro le ha puesto de nombre `x`. Después suma `x x`: lo usa dos veces, y lo ha definido **una**. Ahí está el subrayado de puntos. (Lo que empieza por `$f` dice cómo se suman y cómo se escriben los enteros; es cosa del capítulo 14.)

Y con la opción `-O`, que pide optimizar, se ve algo mejor:

```text
main2 = $fShowCallStack_itos' 12# []
```

Los dobles han desaparecido. Solo queda un 12. Como todo son igualdades, GHC ha podido hacer la cuenta él mismo **mientras compilaba**: el programa ya no calcula nada, solo escribe el resultado.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Preguntar | `ghci` | `python3` | `#eval` |
| Definir el doble | `doble x = x + x` | `def doble(x): return x + x` | `def doble (x : Nat) : Nat := x + x` |
| Usarlo | `doble 21` | `doble(21)` | `doble 21` |
| Usar un nombre antes de la línea que lo define | Funciona | `NameError` | No compila |
| `7 / 2` | 3.5 | 3.5 | 3 |
| Definir `roto`, una división entre 0 que nadie usa | No pasa nada | El programa se para | No pasa nada: allí, 7 / 0 es 0 |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Lean, `7 / 2` es 3 porque entiende que son números naturales. Y que 7 / 0 sea 0 es un convenio: así todas las divisiones dan algo.
:::

## Conexiones

- **Matemáticas.** Cambiar cosas por otras iguales es lo que haces al simplificar una expresión o al resolver una ecuación. En Haskell, lo que sabes de igualdades se puede usar con los programas, y en el capítulo 10 demostrarás con ellas que un programa es correcto.
- **Hojas de cálculo.** El parecido del principio no es casualidad. Simon Peyton Jones, uno de los autores de GHC, trabajó después en [llevar las funciones de usuario a Excel](https://www.microsoft.com/en-us/research/podcast/advancing-excel-as-a-programming-language-with-andy-gordon-and-simon-peyton-jones/). De ahí salió `LAMBDA`, que permite definir funciones propias en una casilla.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/compilar","texto":"Otro compilador que no perdona una. Vigila lo mismo que GHC, los tipos, y además de quién es cada trozo de memoria."},
{"libro":"python","ruta":"/capitulos/como-funciona-python","texto":"La otra forma de entender un programa: una lista de órdenes que se cumplen de arriba abajo."},
{"libro":"lean","ruta":"/capitulos/calculadora","texto":"También empieza por preguntar, y las funciones se usan igual, sin paréntesis. Allí, las igualdades se demuestran."},
{"libro":"c","ruta":"/capitulos/compilar","texto":"El mismo camino, del texto al programa. Allí hay que decir cada paso, y en qué orden."},
{"libro":"cpp","ruta":"/capitulos/compilar","texto":"El ensayo y la función: allí también se compila antes de actuar, y un aviso de -Wall es casi siempre un error."}
]}
```

## La grieta

El = de Haskell es el de las matemáticas. En casi todos los lenguajes, esta línea es de las más corrientes, y quiere decir «suma 1 a `x`»:

```text
x = x + 1
```

En matemáticas, no hay ningún número que sea igual a sí mismo más uno. ¿Qué hará Haskell con esa ecuación? Y si un nombre no puede cambiar nunca, ¿cómo se programa algo que cambia: un marcador, un reloj, una cuenta bancaria?

## Ejercicios

1. **Los paréntesis.** Con la función `doble` del apartado 2, predice cuánto vale cada expresión y compruébalo en GHCi: (a) `doble 3 + 1`; (b) `doble (3 + 1)`; (c) `max 9 5 + 10`; (d) `max 9 (5 + 10)`. ¿Qué se hace antes, llamar a la función o sumar?

2. **El triple.** Escribe `triple :: Int -> Int`. Después calcula a mano `triple (triple 2)`, un renglón por cada cambio, como en la pizarra.

3. **La media.** Escribe una función `media` que reciba dos notas y dé su media. Su firma es `media :: Double -> Double -> Double`: recibe dos `Double`, que son números con decimales, y devuelve otro. ¿Cuánto vale `media 7 8`? ¿Por qué `media 7 (media 8 9)` no es la media de las tres notas?

4. **Con descuento.** Añade al programa de la hoja de cálculo un descuento de 2 euros, y una casilla `pagar` con lo que hay que pagar. Pon la ecuación de `pagar` la primera y haz que el programa la escriba.

5. **¿Cuándo falla?** Di si cada programa falla al compilar, falla al ejecutarse o no falla. Todos llevan además la definición de `doble`.

   ```text
   (a)  main = print (doble True)
   (b)  main = print (7 `div` 0)
   (c)  main = print (doble 4 5)
   (d)  main = print (7 / 0)
   ```

6. **La mayúscula.** Este programa no compila. ¿Qué crees que le molesta a GHC? Arréglalo.

   ```text
   Triple x = 3 * x

   main = print (Triple 5)
   ```

::::{div}
:class: afondo
7. **Un invitado incómodo.** Con `primero a b = a + a`, ¿cuánto vale ``primero (1 + 2) (7 `div` 0)``? Escribe los renglones de la pizarra. ¿Qué pasaría en un lenguaje que calcula lo que se le da a una función antes de llamarla?

8. **Sin firma.** Quita la primera línea de `doble.hs`, la de la firma, y pregunta en GHCi `:type doble`. ¿Qué contesta? ¿Por qué ahora se puede calcular `doble 2.5`, y antes no?
::::

## Solucionario

1. (a) 7, (b) 8, (c) 19 y (d) 15. Lo primero es llamar a la función: `doble 3 + 1` es `(doble 3) + 1`. Si lo que se le da es una cuenta, hacen falta paréntesis.

2. La función es:

   ```text
   triple :: Int -> Int
   triple x = 3 * x
   ```

   Y la pizarra:

   ```text
     triple (triple 2)
   = 3 * triple 2
   = 3 * (3 * 2)
   = 3 * 6
   = 18
   ```

3. La función es:

   ```text
   media :: Double -> Double -> Double
   media a b = (a + b) / 2
   ```

   `media 7 8` vale 7.5. `media 7 (media 8 9)` vale 7.75, y la media de las tres notas es 8. Al hacer la media en dos veces, el 7 pesa la mitad, y el 8 y el 9, una cuarta parte cada uno.

4. Las ecuaciones pueden ir en cualquier orden:

   ```text
   main :: IO ()
   main = print pagar

   pagar :: Int
   pagar = total - descuento

   total :: Int
   total = precio * unidades

   descuento :: Int
   descuento = 2

   precio :: Int
   precio = 5

   unidades :: Int
   unidades = 3
   ```

   Escribe 13.

5. (a) Falla al compilar: `doble` pide un `Int`, y `True` es un `Bool`, un sí o no. (b) Compila, y falla al ejecutarse: `divide by zero`. (c) Falla al compilar: `doble` recibe un número, y le das dos. (d) No falla: escribe `Infinity`. `/` es la división con decimales, y ahí dividir entre cero da infinito.

6. Le molesta la T mayúscula. El error dice ``Not in scope: data constructor ‘Triple’``: en Haskell, los nombres de las funciones empiezan por minúscula, y los que empiezan por mayúscula son otra cosa, que verás en el capítulo 11. Basta con escribir `triple` en los dos sitios.

::::{div}
:class: afondo
7. Vale 6. La ecuación no usa `b`, así que nadie pregunta por él:

   ```text
     primero (1 + 2) (7 `div` 0)
   = (1 + 2) + (1 + 2)
   = 3 + 3
   = 6
   ```

   Los dos `1 + 2` son el mismo cálculo, y por eso cambian a la vez. En un lenguaje que calcula antes lo que se le da a una función, como Python o C, el programa se pararía en la división sin llegar a llamarla.

8. Contesta `doble :: Num a => a -> a`. Sin firma, GHC deduce la más general: de un tipo `a` al mismo tipo `a`, siempre que `a` sea un tipo de números (`Num`). Con decimales también vale, y `doble 2.5` da 5.0. Al escribir `Int -> Int` prometías solo enteros. Lo que es `Num` se verá en el capítulo 14.
::::
