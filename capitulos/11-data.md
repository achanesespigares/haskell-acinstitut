---
title: "data: sumas y productos"
subtitle: El pedido de la pizzería
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Llamas a una pizzería. Después de pedir, el dependiente pregunta: «¿Para recoger o a domicilio?».

Si dices «para recoger», solo le falta una cosa: a qué hora pasarás. Si dices «a domicilio», le faltan dos: la dirección y un teléfono. Lo que pregunta después **depende de lo que contestes**.

Fíjate en las dos palabras que organizan la llamada. **O** recoger, **o** a domicilio: una de dos. Y, a domicilio, la dirección **y** el teléfono: las dos cosas a la vez.

## La pregunta

Al final del capítulo anterior quedó un dato que no cabía en ningún tipo: una figura puede ser un círculo, con su radio, o un rectángulo, con su base y su altura. Un `Double` no basta, y una tupla no dice qué figura es.

¿Cómo se inventa un tipo nuevo, que diga «o esto, o aquello», y qué datos lleva cada cosa?

## La idea

Con `data`. Una declaración `data` dice **todas las formas** que puede tener un valor del tipo nuevo, separadas por una barra, `|`, que se lee «o». Y cada forma lleva un nombre, con mayúscula, seguido de **los datos que lleva**, que van juntos: «y».

```text
data Figura = Circulo Double | Rectangulo Double Double
```

:::{important} Un tipo nuevo, en una línea
Una `Figura` es **o** un `Circulo` con un `Double`, **o** un `Rectangulo` con dos. `Circulo` y `Rectangulo` se llaman **constructores**: son las etiquetas que dicen qué forma tiene cada valor.
:::

## Construcción

### 1 · Un tipo nuevo y sus constructores

Con la declaración de `data`, ya se pueden escribir figuras: `Circulo 1`, `Rectangulo 10 20`. Un constructor se usa como una función: recibe los datos de su forma y devuelve una `Figura`.

:::{tip} Predice
¿De qué tipo es `Rectangulo`, sin sus dos números? ¿Y `Rectangulo 10`?
:::

```haskell
data Figura = Circulo Double | Rectangulo Double Double

grande :: Figura
grande = Rectangulo 10 20

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-1.json","evaluador":{"tipos":"grande"},"config":{"etiqueta":"tipos","idea":"Un constructor es una función: Rectangulo recibe dos Double y devuelve una Figura. Y se puede aplicar a medias.","titulo":"Los tipos de un rectángulo"}}
```

`Rectangulo :: Double -> Double -> Figura`. Es una función de dos datos, como las del capítulo 9, y por eso `Rectangulo 10` ya tiene tipo: `Double -> Figura`. Lo único especial de un constructor es que no calcula nada. Solo **envuelve** sus datos con una etiqueta.

Y aquí se cumple una promesa del capítulo 1. Allí viste que `True` y `False` se escriben con mayúscula, y quedó para más adelante el porqué. Son constructores. Pregúntale a GHCi:

```text
ghci> :info Bool
type Bool :: *
data Bool = False | True
```

`Bool` no es nada especial del lenguaje: es un `data` de la biblioteca, con dos constructores que no llevan datos. En Haskell, las mayúsculas marcan los constructores y los tipos. Las minúsculas, las funciones y los nombres.

### 2 · Abrir una figura con patrones

Para calcular el área, hay que saber qué figura es. Y eso se pregunta con patrones, como con las listas: un patrón por constructor.

:::{tip} Predice
`area (Rectangulo 3 4)`. ¿Qué ecuación se prueba primero? ¿Qué pasa con ella?
:::

```haskell
data Figura = Circulo Double | Rectangulo Double Double

area :: Figura -> Double
area (Circulo r)      = pi * r * r
area (Rectangulo b h) = b * h

main :: IO ()
main = print (area (Rectangulo 3 4))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-2.json","evaluador":{"decide":true},"config":{"etiqueta":"patrones","idea":"Mira la caja de preguntas: un rectángulo no encaja en el patrón del círculo. Al encajar, b y h reciben los dos números.","titulo":"El área de un rectángulo"}}
```

El patrón `(Rectangulo b h)` hace dos cosas a la vez. Pregunta: ¿es un rectángulo? Y, si lo es, **saca** sus dos datos y les pone nombre, `b` y `h`. Es lo mismo que hacía `(x : xs)` con las listas: preguntar qué forma tiene y abrirla.

### 3 · Una lista de figuras

Todas las figuras son del mismo tipo, `Figura`, aunque tengan formas distintas. Así que caben en la misma lista, y se les puede aplicar `map`.

```haskell
data Figura = Circulo Double | Rectangulo Double Double

area :: Figura -> Double
area (Circulo r)      = pi * r * r
area (Rectangulo b h) = b * h

main :: IO ()
main = print (map area [Circulo 1, Rectangulo 2 3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-3.json","config":{"etiqueta":"en una lista","idea":"Cada vagón usa la ecuación de su forma: el círculo, la primera; el rectángulo, la segunda.","titulo":"Las áreas de dos figuras","entera":true}}
```

Una lista no puede mezclar números y textos, como viste en el capítulo 6. Pero un círculo y un rectángulo **son del mismo tipo**. Es la ventaja de inventarse un tipo: se agrupa lo que tiene que ir junto, y el resto se queda fuera.

`pi` es un nombre de la biblioteca, como cualquier otro: vale 3.141592653589793.

### 4 · Escribir y comparar: `deriving`

¿Qué pasa si intentas escribir una figura con `print`? Que GHC no sabe cómo:

```text
error: [GHC-39999]
    • No instance for ‘Show Figura’ arising from a use of ‘print’
```

Un tipo nuevo no sabe hacer nada que no le digas. Pero escribirlo, o comparar dos valores, es tan normal que Haskell puede hacerlo él solo, si se lo pides con `deriving`:

```haskell
data Punto = Punto Double Double
  deriving (Show, Eq)

mueve :: Double -> Punto -> Punto
mueve d (Punto x y) = Punto (x + d) y

main :: IO ()
main = do
  print (mueve 1 (Punto 2 3))
  print (Punto 1 2 == Punto 2 1)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-4.json","config":{"etiqueta":"deriving","idea":"mueve no cambia el punto: fabrica uno nuevo. Y == compara los datos en orden.","titulo":"Mover un punto"}}
```

`Show` escribe el valor tal como se escribiría en el programa: `Punto 3.0 3.0`. `Eq` compara dos valores: son iguales si tienen el mismo constructor y los mismos datos, en el mismo orden. Por eso `Punto 1 2` y `Punto 2 1` son distintos.

Fíjate en que el tipo y su constructor se llaman igual, `Punto`. Se puede, porque viven en sitios distintos: uno se escribe en las firmas y el otro en las expresiones. Cuando un tipo tiene una sola forma, es lo habitual.

Y `mueve` no cambia el punto que recibe. Como todo en Haskell, fabrica uno nuevo.

### 5 · Solo etiquetas, y `case`

Hay tipos cuyas formas no llevan datos: son solo etiquetas, como `Bool`. Un semáforo, por ejemplo:

```text
data Semaforo = Rojo | Ambar | Verde
```

Para preguntar por la forma de un valor en medio de una expresión, sin escribir una ecuación por patrón, existe `case … of`. Es lo mismo que los patrones de una función, escrito dentro:

```haskell
data Semaforo = Rojo | Ambar | Verde

siguiente :: Semaforo -> Semaforo
siguiente s = case s of
  Rojo  -> Verde
  Verde -> Ambar
  Ambar -> Rojo

nombre :: Semaforo -> String
nombre Rojo  = "rojo"
nombre Ambar = "ámbar"
nombre Verde = "verde"

main :: IO ()
main = putStrLn (nombre (siguiente Rojo))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-5.json","config":{"etiqueta":"case","idea":"case prueba las formas de arriba abajo, como las ecuaciones de nombre.","titulo":"Después del rojo"}}
```

Escribe `verde`. `siguiente` y `nombre` hacen lo mismo de dos maneras: con `case`, dentro de una sola ecuación; y con una ecuación por forma. Elige la que se lea mejor.

### 6 · Sumas y productos

¿Por qué este capítulo se llama así? Cuenta cuántos valores distintos hay de cada tipo:

| Tipo | Valores | Cuántos |
|---|---|---|
| `Bool` | `False`, `True` | 2 |
| `Semaforo` | `Rojo`, `Ambar`, `Verde` | 3 |
| `(Bool, Semaforo)` | `(False, Rojo)`, `(False, Ambar)`… | 2 × 3 = 6 |
| `data Luz = Apagada \| Encendida Semaforo` | `Apagada`, `Encendida Rojo`… | 1 + 3 = 4 |

Una forma con varios datos **multiplica**: para cada valor del primero, todos los del segundo. Por eso se llama **producto**, como el producto cartesiano. Y la barra `|` **suma**: los valores de una forma, más los de la otra. Por eso se llama **suma**. Los tipos hechos con `data` se llaman **tipos algebraicos**: se construyen sumando y multiplicando.

Y aquí se cumple otra promesa, la del libro de Rust. Allí un `enum` era una suma y un `struct` un producto, y eran dos cosas distintas. En Haskell es una sola: `data`, que puede ser las dos a la vez.

Las sumas tienen otra ventaja. Si mañana añades `Triangulo Double Double` a `Figura`, y compilas con `-Wall`, GHC te avisa de **cada** función que se ha quedado sin el caso nuevo:

```text
warning: [GHC-62161] [-Wincomplete-patterns]
    Pattern match(es) are non-exhaustive
    In an equation for ‘area’:
        Patterns of type ‘Figura’ not matched: Triangulo _ _
```

Si no haces caso y le pides el área a un triángulo, el programa se para: *Non-exhaustive patterns in function area*. Es el cubo de la máquina de monedas del capítulo 4.

::::{div}
:class: afondo
### 7 · Tu propia lista

Un tipo puede usarse a sí mismo. Así se puede escribir una lista de enteros desde cero:

```haskell
data Lista = Vacia | Vagon Int Lista

longitud :: Lista -> Int
longitud Vacia           = 0
longitud (Vagon _ resto) = 1 + longitud resto

main :: IO ()
main = print (longitud (Vagon 12 (Vagon 7 Vacia)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/11-data-6.json","config":{"etiqueta":"a fondo","idea":"La misma montaña del capítulo 6, con Vacia en lugar de [] y Vagon en lugar de :.","titulo":"Una lista hecha a mano","entera":true}}
```

Una `Lista` es **o** `Vacia`, **o** un `Vagon` con un número y otra `Lista`. Es la definición inductiva del capítulo 6, escrita como `data`. Las listas de Haskell son exactamente esto, con dos diferencias: el constructor vacío se escribe `[]` y el otro se escribe `:`, entre sus dos datos. Y no son solo de enteros: valen para cualquier tipo de dato. Para eso hace falta un tipo con un hueco, `[a]`. Lo verás en el capítulo 12.

Y como la `Lista` se define por casos, una vacía y otra con un vagón más, sus funciones se escriben por recursión y sus propiedades se demuestran por inducción, como en el capítulo 10.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| El tipo | `data Figura = Circulo Double \| Rectangulo Double Double` | Dos clases con `@dataclass`, y `Figura = Circulo \| Rectangulo` | `inductive Figura` con `circulo` y `rectangulo` |
| Abrir una figura | Patrones o `case` | `match`, desde Python 3.10 | Patrones |
| `area (Rectangulo 3 4)` | 12.0 | 12 | 12.000000 |
| Si falta un caso | Aviso con `-Wall`; se para al ejecutar | `area("hola")` devuelve `None`, sin avisar | No compila: *Missing cases* |
| Escribir y comparar | `deriving (Show, Eq)` | `@dataclass` los trae | `deriving Repr, BEq` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `Figura = Circulo | Rectangulo` es solo una nota para quien lee: nadie comprueba que una figura sea una de las dos.
:::

## Conexiones

- **Historia.** Los tipos algebraicos y las funciones definidas por patrones vienen de Hope, un lenguaje que Rod Burstall, David MacQueen y Don Sannella presentaron en 1980 en la Universidad de Edimburgo, en el artículo [*HOPE: an experimental applicative language*](https://doi.org/10.1145/800087.802799). Allí defendían que cada uno pudiera inventarse sus tipos en lugar de disfrazar los datos de números. De Hope pasaron a ML, a Miranda y a Haskell.
- **Matemáticas.** Un producto de tipos es el producto cartesiano de conjuntos, y una suma es la unión disjunta: |A × B| = |A| · |B| y |A ⊔ B| = |A| + |B|. Con el capítulo 9, que daba la potencia para las funciones, ya tienes las tres operaciones del «álgebra de tipos».
- **Formularios.** «Marque una sola opción», y debajo de algunas opciones, «si ha marcado esta, rellene estos campos». Un formulario así es un `data`: las casillas excluyentes son la suma, y los campos de cada opción, el producto. Los formularios que no lo hacen bien acaban con casillas que no se sabe si hay que rellenar.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/enum","texto":"La máquina de Correos que lee la etiqueta de cada paquete: allí la suma se llama enum, y un caso olvidado no compila. Hasta el semáforo apagado sale allí."},
{"libro":"c","ruta":"/capitulos/struct","texto":"La ficha de cartulina de cada alumno: allí el producto se llama struct, y la suma hay que fabricarla a mano."},
{"libro":"python","ruta":"/capitulos/clases","texto":"El molde de galletas: allí un tipo nuevo es una clase, con datos y con funciones dentro."}
]}
```

## La grieta

En el capítulo 6, `primero []` se paraba: no hay primer vagón en un tren vacío. Y mira esta búsqueda, que recorre una agenda de pares nombre y teléfono:

```text
telefono :: String -> [(String, String)] -> String
telefono _ [] = ???
telefono n ((nombre, tel) : resto)
  | n == nombre = tel
  | otherwise   = telefono n resto
```

¿Qué se pone en `???` cuando el nombre no está? Un texto vacío, `""`, parece un teléfono más. Un `error` para el programa. Lo que hace falta es un tipo que diga: **o hay un teléfono, o no hay nada**. Con `data` se puede escribir. ¿Cómo, para que sirva con teléfonos, con números y con lo que sea?

## Ejercicios

1. **Contar valores.** ¿Cuántos valores hay de `(Bool, Bool)`? ¿Y de `(Semaforo, Semaforo)`? ¿Y de `data Moneda = Cara | Cruz | Canto`? Escríbelos todos en el primer caso.

2. **El perímetro.** Escribe `perimetro :: Figura -> Double`. Con `Rectangulo 2 3` tiene que dar 10.

3. **¿Es un círculo?** Escribe `esCirculo :: Figura -> Bool` con dos ecuaciones. La segunda puede usar `_` en lugar de un constructor: ¿por qué?

4. **El pedido.** Escribe un `data Pedido` para la pizzería del principio: para recoger, con la hora (un `Int`), o a domicilio, con la dirección y el teléfono (dos `String`). Escribe `gastos :: Pedido -> Double`: 0 para recoger y 2.5 a domicilio.

5. **El semáforo, al revés.** Escribe `anterior :: Semaforo -> Semaforo` con `case`. ¿Qué da `anterior (siguiente s)` con cada `s`?

6. **Dos puntos.** Con el `Punto` del apartado 4, escribe `distancia :: Punto -> Punto -> Double`. Con `Punto 0 0` y `Punto 3 4` tiene que dar 5. Te servirá `sqrt`.

::::{div}
:class: afondo
7. **Sumar tu lista.** Con la `Lista` del apartado 7, escribe `suma :: Lista -> Int` y `aLista :: Lista -> [Int]`, que la convierta en una lista de Haskell. ¿Qué da `aLista (Vagon 12 (Vagon 7 Vacia))`?

8. **Expresiones.** Escribe un `data Expr` que sea **o** un número (`Num Int`), **o** la suma de dos expresiones (`Mas Expr Expr`), **o** su producto (`Por Expr Expr`). Escribe `valor :: Expr -> Int`. ¿Cuánto vale `Mas (Num 2) (Por (Num 3) (Num 4))`? Así empieza la máquina de derivar del capítulo 27.
::::

## Solucionario

1. `(Bool, Bool)` tiene 2 × 2 = 4: `(False, False)`, `(False, True)`, `(True, False)` y `(True, True)`. `(Semaforo, Semaforo)` tiene 3 × 3 = 9. `Moneda` tiene 1 + 1 + 1 = 3.

2. Una ecuación por forma:

   ```text
   perimetro :: Figura -> Double
   perimetro (Circulo r)      = 2 * pi * r
   perimetro (Rectangulo b h) = 2 * (b + h)
   ```

3. Si no es un círculo, es cualquier otra cosa, y lo que lleve dentro da igual:

   ```text
   esCirculo :: Figura -> Bool
   esCirculo (Circulo _) = True
   esCirculo _           = False
   ```

   Ojo: si mañana añades `Triangulo`, esta función no protestará. Con `_`, GHC ya no puede avisarte de que falta un caso.

4. Dos formas, cada una con sus datos:

   ```text
   data Pedido = Recoger Int | Domicilio String String

   gastos :: Pedido -> Double
   gastos (Recoger _)     = 0
   gastos (Domicilio _ _) = 2.5
   ```

5. Al revés que `siguiente`:

   ```text
   anterior :: Semaforo -> Semaforo
   anterior s = case s of
     Rojo  -> Ambar
     Ambar -> Verde
     Verde -> Rojo
   ```

   `anterior (siguiente s)` da siempre `s`: una deshace lo que hace la otra.

6. El teorema de Pitágoras:

   ```text
   distancia :: Punto -> Punto -> Double
   distancia (Punto x1 y1) (Punto x2 y2) = sqrt ((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
   ```

   Con los dos puntos, `sqrt (9 + 16)`, que es 5.0.

::::{div}
:class: afondo
7. Las dos, con la misma forma que `longitud`:

   ```text
   suma :: Lista -> Int
   suma Vacia           = 0
   suma (Vagon x resto) = x + suma resto

   aLista :: Lista -> [Int]
   aLista Vacia           = []
   aLista (Vagon x resto) = x : aLista resto
   ```

   `aLista (Vagon 12 (Vagon 7 Vacia))` da `[12,7]`: cada `Vagon` se cambia por `:`, y `Vacia` por `[]`. Es un pliegue, como los del capítulo 8.

8. Una expresión se define con expresiones más pequeñas:

   ```text
   data Expr = Num Int | Mas Expr Expr | Por Expr Expr

   valor :: Expr -> Int
   valor (Num n)   = n
   valor (Mas a b) = valor a + valor b
   valor (Por a b) = valor a * valor b
   ```

   `Mas (Num 2) (Por (Num 3) (Num 4))` vale 2 + 3 · 4 = 14. Fíjate en que no hacen falta paréntesis ni reglas de prioridad: la forma del dato ya dice qué va dentro de qué.
::::
