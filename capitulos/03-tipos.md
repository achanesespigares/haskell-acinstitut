---
title: Tipos y números
subtitle: Como las unidades en física
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Un tren recorre 150 kilómetros en 2 horas. ¿A qué velocidad va?

Alguien contesta: «150 + 2 = 152». La suma está bien hecha. Y sin embargo sabes que está mal **sin mirar el número**: no se pueden sumar kilómetros y horas.

Otro contesta: «150 entre 2 es 75 kilómetros por hora». No hace falta repasar la división para ver que este va por buen camino: al dividir kilómetros entre horas salen kilómetros por hora, que es justo lo que se pedía.

Las unidades avisan de los errores antes de hacer la cuenta.

## La pregunta

¿Puede un programa darse cuenta de que una cuenta está mal sin llegar a hacerla?

## La idea

En Haskell, **todo tiene un tipo**. El tipo es a un valor lo que la unidad a una cantidad: dice qué clase de cosa es. `"hola"` es un `String`, un texto. `True` es un `Bool`. `2.5` es un `Double`, un número con decimales.

Y las funciones dicen en su firma qué tipo piden y qué tipo dan:

```text
length :: String -> Int
```

Se lee: «`length` recibe un texto y devuelve un entero». Con eso basta para saber cómo se pueden juntar las piezas, igual que sabes que kilómetros entre horas da kilómetros por hora.

:::{important} GHC comprueba los tipos antes de calcular nada
Antes de crear el programa, GHC averigua el tipo de cada trozo y mira si todos encajan. Si hay uno que no, no hay programa. Los errores de tipos no salen cuando el programa ya está funcionando: salen antes.
:::

## Construcción

### 1 · Preguntar el tipo

En GHCi, la orden `:type` (o `:t`, para abreviar) dice de qué tipo es una expresión. No la calcula: solo dice qué clase de cosa saldría.

```text
ghci> :type "hola"
"hola" :: String
ghci> :type length "hola"
length "hola" :: Int
ghci> :type 7 > 3
7 > 3 :: Bool
ghci> :type not
not :: Bool -> Bool
```

Los tipos que más vas a usar:

| Tipo | Qué es | Ejemplos |
|---|---|---|
| `Int` | un número entero | `7`, `-3` |
| `Integer` | un número entero, tan grande como haga falta | `7`, `1267650600228229401496703205376` |
| `Double` | un número con decimales | `2.5`, `7.0` |
| `Bool` | verdadero o falso | `True`, `False` |
| `Char` | una letra, entre comillas simples | `'a'`, `'?'` |
| `String` | un texto, entre comillas dobles | `"hola"`, `""` |

Los dos puntos dobles, `::`, se leen «es de tipo».

### 2 · Cómo encajan los tipos

Vamos a ver a GHC por dentro, en el momento en que comprueba un programa. Aquí todavía no se ha calculado nada.

:::{tip} Predice
`length` pide un `String` y da un `Int`. ¿De qué tipo será `length "sol" < 5`?
:::

```haskell
corto :: Bool
corto = length "sol" < 5

main :: IO ()
main = print corto
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-1.json","evaluador":{"tipos":"corto"},"config":{"etiqueta":"tipos","idea":"De qué tipo es cada trozo, y cómo se juntan. Cada color es un tipo.","titulo":"¿Es un texto corto?"}}
```

Es un `Bool`. Las piezas encajan como las de un puzle: lo que sale de una tiene que ser lo que pide la siguiente.

(Los tipos los dice GHC. El orden, de los trozos pequeños a los grandes, lo hemos puesto nosotros para que se vea bien.)

Cuando una función recibe varias cosas, su firma tiene varias flechas. El último tipo es siempre el resultado, y los demás, lo que pide:

| Firma | Se lee |
|---|---|
| `doble :: Int -> Int` | recibe un entero y devuelve un entero |
| `hipotenusa :: Double -> Double -> Double` | recibe dos números con decimales y devuelve otro |
| `repite :: Int -> String -> String` | recibe un entero y un texto, y devuelve un texto |

¿Por qué una flecha entre lo que pide y otra flecha, en vez de una coma? Tiene su explicación, y es muy bonita. Llega en el capítulo 9.

### 3 · Cuando no encajan

Queremos la mitad de las letras de una palabra:

:::{tip} Predice
«sol» tiene 3 letras, así que la mitad es 1,5. ¿Escribirá `1.5`?
:::

```haskell
mitad :: Double
mitad = length "sol" / 2

main :: IO ()
main = print mitad
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-2.json","evaluador":{"tipos":"mitad"},"config":{"etiqueta":"no encaja","idea":"La cuenta parece inocente. Sigue los tipos hasta que dos colores no coincidan.","notas":{"4":"La división, <code>/</code>, trabaja con números con decimales."},"titulo":"La mitad de las letras"}}
```

No compila. La división, `/`, trabaja con números con decimales, y `length` da un entero. Es como sumar kilómetros y metros: las dos cosas son distancias, pero no puedes mezclarlas sin más.

El mensaje se lee así: *expected type* es «el tipo que hacía falta», y *actual type*, «el que hay». Con esas dos palabras se entiende la mayoría de los errores de tipos.

:::{note} Otro mensaje para el mismo error
Si no hubieras escrito la firma `mitad :: Double`, GHC diría ``No instance for ‘Fractional Int’ arising from a use of ‘/’``. Quiere decir: «has usado `/`, y los `Int` no saben dividirse con decimales». Asusta más y explica menos. Por eso conviene escribir las firmas: GHC puede deducirlas solo, pero con ellas sabe qué querías hacer tú, y sus mensajes mejoran.
:::

### 4 · Cambiar de unidad

Para sumar kilómetros y metros, primero pasas los kilómetros a metros. Aquí, igual: se pasa el entero a número con decimales. La función se llama `fromIntegral`, «desde un entero».

```haskell
mitad :: Double
mitad = fromIntegral (length "sol") / 2

main :: IO ()
main = print mitad
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-3.json","evaluador":{"deUnaVez":true},"config":{"etiqueta":"fromIntegral","idea":"Ahora sí compila. Fíjate en el paso en el que el 3 se convierte en 3.0.","titulo":"La mitad, con conversión"}}
```

En el paso de `fromIntegral`, el 3 pasa a ser 3.0. Vale lo mismo, pero ya es de otro tipo, y se puede dividir.

Para volver, de decimales a entero, hay que decidir qué se hace con lo que sobra. Por eso hay varias funciones:

| Función | Qué hace | Con `2.7` | Con `-2.7` |
|---|---|---|---|
| `round` | redondea al entero más cercano | `3` | `-3` |
| `floor` | baja al entero de debajo («suelo») | `2` | `-3` |
| `ceiling` | sube al entero de encima («techo») | `3` | `-2` |
| `truncate` | corta los decimales | `2` | `-2` |

Haskell **nunca** cambia de tipo sin que se lo pidas. Es más pesado de escribir, pero nunca te preguntarás de dónde ha salido un decimal o dónde se ha perdido.

### 5 · El reloj y el rollo de papel

El capítulo anterior acabó con un misterio: `2 ^ 100` da un número de 31 cifras, y `2 ^ 100 :: Int` da 0.

Son las 10 de la mañana. ¿Qué hora será dentro de 5 horas? Las 3. Nadie protesta porque 10 + 5 sean 3: en un reloj, después de las 12 se vuelve a empezar. Y si en lugar de horas cuentas manzanas, 10 + 5 son 15. Es la misma suma, pero **no son la misma clase de números**.

Haskell tiene las dos clases de enteros:

- **`Int` es un reloj.** Un reloj enorme: en un ordenador de hoy tiene 2⁶⁴ horas, más de 18 trillones. Al llegar al final, da la vuelta.
- **`Integer` es un rollo de papel.** Si el número no cabe, se desenrolla un poco más. No se acaba nunca.

¿Hasta dónde llega el reloj? Se le puede preguntar: `maxBound` es el mayor `Int` que existe.

:::{tip} Predice
¿Qué escribirá la segunda línea, al sumarle 1 al mayor de todos?
:::

```haskell
tope :: Int
tope = maxBound

main :: IO ()
main = do
  print tope
  print (tope + 1)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-4.json","config":{"etiqueta":"Int","idea":"El mayor Int que existe, y una hora más.","titulo":"El reloj da la vuelta"}}
```

Un número negativo. El reloj de los `Int` no empieza en el 0: la mitad de sus horas son negativas. Después de la última, la 9 223 372 036 854 775 807, viene la primera: la −9 223 372 036 854 775 808.

Y ya está resuelto el misterio. Dar 2¹⁰⁰ pasos en un reloj de 2⁶⁴ horas es dar un número **exacto** de vueltas, porque 2¹⁰⁰ es 2⁶⁴ multiplicado por 2³⁶. Después de 2³⁶ vueltas, la aguja está donde empezó: en el 0.

Entonces, ¿una cuenta tiene dos resultados? No. Son **dos cuentas distintas**: una, en el reloj, y otra, en el rollo. El tipo forma parte de la pregunta.

¿Cuál usar? Para contar cosas de andar por casa, `Int`, que es más rápido. Es el que devuelve `length`. Si los números pueden hacerse enormes, `Integer`. Y cuidado: cuando el reloj da la vuelta, Haskell **no avisa**.

### 6 · Tres maneras de dividir

Una película dura 200 minutos. ¿Cuántas horas son? Hay dos respuestas sensatas: 3 horas y 20 minutos, o 3,33 horas. Para la primera hace falta dividir como en el colegio, con cociente y resto.

```haskell
horas :: Int -> Int
horas minutos = minutos `div` 60

resto :: Int -> Int
resto minutos = minutos `mod` 60

main :: IO ()
main = do
  print (horas 200)
  print (resto 200)
  print (200 / 60)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-5.json","config":{"etiqueta":"div y mod","idea":"El cociente, el resto y la división con decimales.","titulo":"Doscientos minutos"}}
```

- `div` es el **cociente**: cuántas veces cabe.
- `mod` es el **resto**: lo que sobra. Es también el reloj de antes: ``15 `mod` 12`` es 3, las tres de la tarde.
- `/` es la división **con decimales**, y por eso pide dos `Double`.

Una última cosa sobre los `Double`. El ordenador guarda un número fijo de cifras, así que son casi exactos, pero solo casi:

```text
ghci> 0.1 + 0.2
0.30000000000000004
```

Pasa lo mismo en Python, en Rust y en casi todos los lenguajes, porque usan el mismo sistema para guardar los decimales. La consecuencia práctica: no preguntes si dos `Double` son iguales con `==`.

::::{div}
:class: afondo
### 7 · Un número que todavía no ha elegido

¿De qué tipo es el 2? Pregúntaselo a GHCi:

```text
ghci> :type 2
2 :: Num a => a
```

La letra `a`, en minúscula, es un tipo **sin decidir**. Y lo que hay antes de la flecha doble, `=>`, es una condición. Se lee: «2 es de tipo `a`, sea cual sea `a`, siempre que sea un tipo de números». El 2 todavía no ha elegido, y elegirá según el sitio en el que lo pongas.

Con una función pasa igual. Esta sirve para todos los números:

```haskell
doble :: Num a => a -> a
doble x = x + x

main :: IO ()
main = do
  print (doble 3)
  print (doble 1.5)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/03-tipos-6.json","config":{"etiqueta":"a fondo","idea":"La misma ecuación, con un entero y con un número con decimales.","titulo":"Un doble para todos"}}
```

¿Y si nadie decide? En `print (2 ^ 100)` no hay nada que diga si el 2 es un `Int` o un `Integer`. Entonces Haskell tiene una regla: si puede ser `Integer`, es `Integer`, y si no, `Double`. Por eso, en la grieta del capítulo anterior, la cuenta sin tipo salió bien. Había elegido el rollo de papel.

Por la misma razón, si preguntas en GHCi `:type length`, verás algo más largo que `String -> Int`: `length` sirve para más cosas que textos. En el capítulo 14 aprenderás a leer esas firmas y a escribir las tuyas.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| ¿Cuándo se comprueban los tipos? | Antes de crear el programa | Al ejecutar cada línea | Antes de ejecutar nada |
| `"hola" + 1` | No compila | `TypeError`, al llegar a esa línea | No compila |
| 2¹⁰⁰ con enteros | `Integer`, exacto; `Int`, 0 | Siempre exacto | `Nat` e `Int`, exactos; `Int64`, 0 |
| Siete entre dos | ``7 `div` 2`` es 3; `7 / 2`, 3.5 | `7 // 2` es 3; `7 / 2`, 3.5 | `7 / 2` es 3 |
| La mitad de las letras de una palabra | Hay que convertir con `fromIntegral` | `len(p) / 2` convierte solo | Hay que convertir con `.toFloat` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Fíjate en el `Int` de Lean: se llama igual que el de Haskell, pero es un rollo de papel.
:::

## Conexiones

- **Física.** Cuando dudas de una fórmula, miras sus unidades. ¿El periodo de un péndulo es $2\pi\sqrt{l/g}$ o $2\pi\sqrt{g/l}$? Metros entre metros por segundo al cuadrado son segundos al cuadrado; la raíz son segundos. Es la primera. No has calculado nada, y ya sabes que la otra está mal. Eso es exactamente lo que hace GHC.
- **Ingeniería.** En 1999, la NASA perdió la sonda Mars Climate Orbiter cuando llegaba a Marte. Un programa en tierra daba los datos de los motores en unidades inglesas, y quien los recibía los esperaba en unidades métricas. [Esa fue la causa](https://llis.nasa.gov/llis_lib/pdf/1009464main1_0641-mr.pdf), según la comisión que investigó el accidente. Para el ordenador, los dos eran números.
- **Matemáticas.** Cuando escribes $f:\mathbb{R}\to\mathbb{R}$ estás escribiendo una firma: `f :: Double -> Double`. Y los números del reloj tienen nombre: son las **congruencias**, o aritmética modular.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/expresiones","texto":"También tiene su reloj, un cuentakilómetros, pero allí avisa antes de dar la vuelta."},
{"libro":"python","ruta":"/capitulos/tipos-de-datos","texto":"Los mismos tipos, comprobados en otro momento: cuando el programa ya está en marcha."},
{"libro":"lean","ruta":"/capitulos/calculadora","texto":"Cada expresión tiene su tipo, y el tipo decide la cuenta. Allí, además, los teoremas también son tipos."}
]}
```

## La grieta

El valor absoluto de un número es el propio número, pero sin el signo: el de 5 es 5, y el de −5 también es 5. Intenta escribir la función con lo que sabes:

```text
valorAbsoluto :: Int -> Int
valorAbsoluto x = ¿?
```

Una ecuación dice qué es algo, y lo dice para siempre. Pero aquí la respuesta es **«depende»**: si `x` es positivo, es `x`; si es negativo, es `-x`. ¿Cómo se escribe un «depende» con un signo igual?

## Ejercicios

1. **¿De qué tipo es?** Di el tipo de cada expresión, sin usar GHCi.

   ```text
   (a)  "7"
   (b)  '7'
   (c)  length "siete"
   (d)  length "siete" == 7
   (e)  fromIntegral (length "siete") / 2.0
   ```

2. **Leer firmas.** Para cada función, escribe un ejemplo de cómo se usaría y di de qué tipo es el resultado.

   ```text
   conIva      :: Double -> Double
   esMayor     :: Int -> Bool
   entrada     :: String -> Int -> String
   ```

3. **¿Compila?** Di cuáles de estas líneas no compilan y por qué.

   ```text
   (a)  main = print ("2" + 2)
   (b)  main = print (length "sol" + 2)
   (c)  main = print (length "sol" / 3)
   (d)  main = print (length "sol" `div` 3)
   (e)  main = print (True + 1)
   ```

4. **La nota media.** Escribe `media :: Int -> Int -> Double`, que recibe dos notas enteras y devuelve su media con decimales. Con 7 y 8 tiene que dar 7.5.

5. **Huevos.** Los huevos se venden por docenas. Escribe dos funciones, `docenas` y `sueltos`, que digan cuántas docenas completas se pueden hacer con unos huevos y cuántos sobran. Con 100 huevos, ¿qué sale?

6. **Los granos de trigo.** Cuenta la leyenda que el inventor del ajedrez pidió un grano de trigo por la primera casilla, dos por la segunda, cuatro por la tercera, y así, doblando, hasta la 64. En total son 2⁶⁴ − 1 granos. ¿Qué escribe este programa? ¿Qué cambiarías?

   ```text
   granos :: Int
   granos = 2 ^ 64 - 1

   main :: IO ()
   main = print granos
   ```

::::{div}
:class: afondo
7. **Un valor absoluto negativo.** La función `abs` quita el signo: `abs (-3)` es 3. Pero `abs minBound :: Int`, el valor absoluto del menor `Int` que existe, da un número negativo. ¿Por qué? Una pista: mira en el apartado 5 cuáles son el mayor y el menor.

8. **¿Qué día fue?** Numera los días de la semana desde el lunes, que es el 0, hasta el domingo, que es el 6. Hoy es miércoles, el 2. ¿Qué día era hace diez días? Calcula a mano ``(2 - 10) `mod` 7``, y después prueba en GHCi con `mod` y con `rem`, que es otra forma de dar el resto. ¿Cuál de las dos sirve?
::::

## Solucionario

1. (a) `String`, por las comillas dobles. (b) `Char`, por las simples. (c) `Int`. (d) `Bool`: es una comparación, aunque dé falso. (e) `Double`. (Si se lo preguntas a GHCi, dirá `Fractional a => a`, «cualquier tipo de números con decimales». Lo cuenta el apartado 7.)

2. Por ejemplo:

   ```text
   conIva 10.0            da un Double
   esMayor 17             da un Bool
   entrada "Platea" 12    da un String
   ```

   En la última, primero va el texto y después el número, en el mismo orden que en la firma.

3. No compilan la (a), la (c) y la (e). En la (a), `"2"` es un texto, aunque parezca un número, y no se puede sumar. En la (c), `length` da un entero, y `/` pide números con decimales. En la (e), `True` no es un número. La (b) escribe 5, y la (d), 1.

4. Se suman los enteros, se convierte la suma y se divide:

   ```text
   media :: Int -> Int -> Double
   media a b = fromIntegral (a + b) / 2
   ```

5. Con 100 huevos, 8 docenas y 4 sueltos:

   ```text
   docenas :: Int -> Int
   docenas huevos = huevos `div` 12

   sueltos :: Int -> Int
   sueltos huevos = huevos `mod` 12
   ```

6. Escribe **-1**. El reloj de los `Int` tiene justo 2⁶⁴ horas, así que `2 ^ 64` da una vuelta entera y es 0; al restarle 1, sale −1. ¡El rey le debe al inventor −1 granos! Se arregla cambiando `Int` por `Integer`, y entonces escribe 18446744073709551615.

::::{div}
:class: afondo
7. El menor `Int` es el −9 223 372 036 854 775 808. Sin el signo sería el 9 223 372 036 854 775 808, pero ese número no existe en el reloj: el mayor acaba en 807. Es una hora más, y el reloj ha dado la vuelta. Así que el resultado vuelve a ser el menor de todos.

8. Hace diez días era **domingo**. La resta da −8, y hay que pasarla a un número del 0 al 6. Con `mod` sale 6, el domingo. Con `rem` sale −1, que no es ningún día. `mod` es el resto del reloj: si divides entre 7, siempre da un número del 0 al 6, aunque empieces por un negativo.
::::
