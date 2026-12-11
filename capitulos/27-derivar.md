---
title: "Proyecto: una máquina de derivar"
subtitle: La tabla de derivadas
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Quien empieza a derivar tiene una tabla de derivadas. Tiene una fila para cada forma: un número, la `x`, una suma, un producto, una potencia, el seno, el coseno. Y una nota al pie, la regla de la cadena: si dentro hay algo más que `x`, se multiplica por su derivada.

Para derivar `x² · sen x` no hace falta ingenio. Se mira la forma de fuera, un producto, y se aplica su fila. Cada trozo que queda tiene la suya, y así hasta llegar a las `x` sueltas. Sale `2 · x¹ · 1 · sen x + x² · cos x · 1`: correcto, pero sin pasar a limpio.

Pasar a limpio es otro trabajo: tachar los unos que multiplican, los ceros que suman, la potencia 1. Y después volver a mirar, porque al tachar algo puede aparecer otra cosa que tachar.

## La pregunta

En el capítulo 26 el programa contaba: el texto entraba como datos y salía como números. Las matemáticas de la pizarra son otra cosa: una expresión que se transforma en otra expresión.

¿Puede un programa hacer lo de la pizarra: aplicar la tabla a `x² · sen x`, pasar a limpio y escribir la derivada? ¿Y cómo sabremos que deriva bien?

## La idea

:::{important} Una expresión es un árbol, y derivar es una ecuación por cada fila de la tabla
La expresión es un `data` como los del capítulo 11, y un árbol como los del 13: cada nodo es una forma de la tabla. `deriva` tiene una ecuación por fila, y el ajuste de patrones del capítulo 4 hace lo que hace el ojo: reconocer la forma.

Pasar a limpio es otra función, que se repite hasta que una pasada ya no cambia nada. Y para fiarse, QuickCheck (capítulo 23) compara la derivada con la pendiente de la curva.
:::

## Construcción

### 1 · La expresión, un árbol

El `Expr` del ejercicio 8 del capítulo 11 tenía números, sumas y productos. Para derivar hacen falta más formas:

```text
data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)
```

`x² · sen x` es `Por (Pot X 2) (Sen X)`. Dibujado, es un árbol con el producto arriba:

```text
        Por
       /   \
    Pot     Sen
   /   \      \
  X     2      X
```

No hacen falta paréntesis ni reglas de prioridad: la forma del árbol ya dice qué va dentro de qué. Para saber cuánto vale en un punto, `valor` recorre el árbol, como el del capítulo 11:

```text
valor :: Double -> Expr -> Double
valor _ (Num n)   = fromIntegral n
valor x X         = x
valor x (Mas a b) = valor x a + valor x b
valor x (Por a b) = valor x a * valor x b
valor x (Pot a n) = valor x a ^^ n
valor x (Sen a)   = sin (valor x a)
valor x (Cos a)   = cos (valor x a)
```

`fromIntegral` convierte el `Int` en `Double` (capítulo 3). `^^` eleva a un exponente entero, que puede ser negativo, y da un `Double`. `valor 1 (Por (Pot X 2) (Sen X))` da `0.8414709848078965`, que es sen 1.

### 2 · La tabla de derivadas

Una ecuación por cada fila de la tabla:

```haskell
data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)

deriva :: Expr -> Expr
deriva (Num _)   = Num 0
deriva X         = Num 1
deriva (Mas f g) = Mas (deriva f) (deriva g)
deriva (Por f g) = Mas (Por (deriva f) g) (Por f (deriva g))
deriva (Pot f n) = Por (Por (Num n) (Pot f (n - 1))) (deriva f)
deriva (Sen f)   = Por (Cos f) (deriva f)
deriva (Cos f)   = Por (Por (Num (-1)) (Sen f)) (deriva f)

main :: IO ()
main = print (deriva (Por X X))
```

La regla de la cadena está en las tres últimas filas: el `deriva f` del final multiplica por la derivada de lo de dentro. Y la recursión del capítulo 5 hace el resto: cada fila llama a `deriva` con los trozos más pequeños, hasta llegar a las hojas, `Num` y `X`.

:::{tip} Predice
¿Qué escribirá `print (deriva (Por X X))`? La derivada de x · x es 2x, pero la máquina no sabe que es 2x: solo sabe la tabla.
:::

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/27-derivar-1.json","config":{"etiqueta":"la fila del producto","idea":"deriva reconoce Por y aplica su fila. Fíjate en que deriva X se calcula dos veces: una en cada lado de la suma.","titulo":"deriva (Por X X)"}}
```

`Mas (Por (Num 1) X) (Por X (Num 1))`, es decir, 1 · x + x · 1. Correcto, y sin pasar a limpio.

Con la tabla escrita así, GHC vigila que no falte ninguna fila. Si añades una forma nueva, por ejemplo `Exp Expr` para eˣ, y compilas con `ghc -W` (de *warnings*, avisos), GHC dice qué funciones se han quedado sin su ecuación:

```text
conexp.hs:22:1: warning: [GHC-62161] [-Wincomplete-patterns]
    In an equation for ‘deriva’:
        Patterns of type ‘Expr’ not matched: Exp _
```

Avisa también en `valor` y en la `m` de `muestra`, que verás en el apartado siguiente. Sin `-W`, compila sin decir nada, y el programa para al llegar a una `Exp`: *Non-exhaustive patterns in function deriva*.

### 3 · Escribirla como en la pizarra

`deriving Show` escribe el árbol tal cual. Para leer derivadas hace falta escribirlas como en la pizarra, con los paréntesis justos:

```text
muestra :: Expr -> String
muestra = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Mas a b) = parentesis (p > 0) (m 0 a ++ " + " ++ m 0 b)
    m p (Por a b) = parentesis (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pot a n) = parentesis (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sen a)   = parentesis (p > 2) ("sen " ++ m 3 a)
    m p (Cos a)   = parentesis (p > 2) ("cos " ++ m 3 a)

parentesis :: Bool -> String -> String
parentesis True s  = "(" ++ s ++ ")"
parentesis False s = s
```

El número `p` dice cuánto aprieta lo que hay alrededor: 0, nada o una suma; 1, un producto; 3, una potencia o un seno. Lo que aprieta menos que su alrededor va entre paréntesis: una suma dentro de un producto los necesita, y un producto dentro de una suma, no. El lado derecho de un producto recibe un 2, para que `x · (x · x)` conserve los suyos. Por ejemplo, `Pot (Mas X (Num 1)) 2` se escribe `(x + 1)^2`, y `Sen (Pot X 2)`, `sen (x^2)`.

La derivada de `x² · sen x`, con la tabla y sin pasar a limpio:

```text
2 · x^1 · 1 · sen x + x^2 · (cos x · 1)
```

Los paréntesis de `(cos x · 1)` no sobran: en el árbol, `cos x · 1` es un nodo, el segundo factor de `x^2 · …`.

### 4 · Pasar a limpio

`paso` da una pasada al árbol. Las primeras ecuaciones son las reglas de tachar; las de después, bajar a los trozos:

```text
paso :: Expr -> Expr
paso (Mas (Num 0) b)       = b
paso (Mas a (Num 0))       = a
paso (Mas (Num m) (Num n)) = Num (m + n)
paso (Por (Num 0) _)       = Num 0
paso (Por _ (Num 0))       = Num 0
paso (Por (Num 1) b)       = b
paso (Por a (Num 1))       = a
paso (Por (Num m) (Num n)) = Num (m * n)
paso (Pot _ 0)             = Num 1
paso (Pot a 1)             = a
paso (Mas a b)             = Mas (paso a) (paso b)
paso (Por a b)             = Por (paso a) (paso b)
paso (Pot a n)             = Pot (paso a) n
paso (Sen a)               = Sen (paso a)
paso (Cos a)               = Cos (paso a)
paso e                     = e
```

Haskell prueba las ecuaciones en orden (capítulo 4). Si un nodo encaja en una regla de tachar, se tacha y no se baja más en esa pasada. Por eso una pasada no basta. Con la derivada de `x² · sen x`, pasada a pasada:

```text
2 · x^1 · 1 · sen x + x^2 · (cos x · 1)
2 · x^1 · sen x + x^2 · cos x
2 · x · sen x + x^2 · cos x
2 · x · sen x + x^2 · cos x
```

Al tachar el `· 1`, el `x^1` se queda a la vista, y hace falta otra pasada. La tercera ya no cambia nada. Pasar a limpio es eso: repetir `paso` hasta que una pasada deje el árbol igual. Para comparar dos árboles sirve el `Eq` de `deriving`:

```haskell
data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)

paso :: Expr -> Expr
paso (Mas (Num 0) b)       = b
paso (Mas a (Num 0))       = a
paso (Mas (Num m) (Num n)) = Num (m + n)
paso (Por (Num 0) _)       = Num 0
paso (Por _ (Num 0))       = Num 0
paso (Por (Num 1) b)       = b
paso (Por a (Num 1))       = a
paso (Por (Num m) (Num n)) = Num (m * n)
paso (Pot _ 0)             = Num 1
paso (Pot a 1)             = a
paso (Mas a b)             = Mas (paso a) (paso b)
paso (Por a b)             = Por (paso a) (paso b)
paso (Pot a n)             = Pot (paso a) n
paso (Sen a)               = Sen (paso a)
paso (Cos a)               = Cos (paso a)
paso e                     = e

simplifica :: Expr -> Expr
simplifica e
  | e' == e   = e
  | otherwise = simplifica e'
  where
    e' = paso e

main :: IO ()
main = print (simplifica (Por (Num 1) (Pot X 1)))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/27-derivar-2.json","config":{"etiqueta":"hasta que no cambie","idea":"Cada vuelta da una pasada y compara con lo que había. 1 · x^1 necesita dos pasadas, y la tercera comprueba que ya no cambia nada.","titulo":"simplifica (1 · x^1)"}}
```

`X`. ¿Seguro que `simplifica` termina? Cada regla de tachar deja el árbol más pequeño, y un árbol no puede hacerse más pequeño para siempre. En algún momento, una pasada no cambia nada.

La máquina entera, `muestra (simplifica (deriva e))`, con la expresión del principio y otras tres:

| `e` | la derivada, pasada a limpio |
|---|---|
| `x^2 · sen x` | `2 · x · sen x + x^2 · cos x` |
| `cos x` | `(-1) · sen x` |
| `sen (x^2)` | `cos (x^2) · (2 · x)` |
| `x · x` | `x + x` |

En `sen (x^2)` se ve la regla de la cadena: el `(2 · x)` es la derivada de lo de dentro. Y `x + x` muestra el límite de `paso`: solo tacha lo evidente. No sabe que `x + x` es `2 · x` ni que `x · x` es `x^2`. Simplificar del todo es un problema difícil; aquí solo se pasa a limpio.

### 5 · ¿Deriva bien?

La tabla está copiada de la pizarra, pero ¿está bien copiada? La comprobación de bolsillo de una derivada es la pendiente: con un `h` pequeño, `(f(x + h) − f(x − h)) / 2h` se parece mucho a `f'(x)`.

```text
pendiente :: Expr -> Double -> Double
pendiente e x = (valor (x + h) e - valor (x - h) e) / (2 * h)
  where
    h = 1e-6

parecidos :: Double -> Double -> Bool
parecidos a b = abs (a - b) <= 1e-4 * (1 + abs a + abs b)
```

`parecidos` admite una diferencia de una diezmilésima, contada a la escala de los números: con números grandes, los decimales no son exactos (capítulo 3).

Para que QuickCheck fabrique expresiones al azar, `Expr` necesita una instancia de `Arbitrary` (capítulo 23):

```text
instance Arbitrary Expr where
  arbitrary = sized (\n -> expr (min n 10))
  shrink    = hijos

expr :: Int -> Gen Expr
expr 0 = oneof [Num <$> choose (0, 3), pure X]
expr n = oneof
  [ Num <$> choose (0, 3)
  , pure X
  , Mas <$> sub <*> sub
  , Por <$> sub <*> sub
  , Pot <$> sub <*> choose (1, 3)
  , Sen <$> sub
  , Cos <$> sub
  ]
  where
    sub = expr (n `div` 2)
```

- `choose (0, 3)` saca un número entre 0 y 3, y `oneof` elige una de las formas de la lista.
- `sized` le pasa a `expr` el tamaño con que QuickCheck está probando, que va creciendo. Cada nivel del árbol recibe la mitad, y con el tope de 10 los árboles no pasan de cinco pisos, contando las hojas.
- `hijos` da los trozos de una expresión: para encoger un contraejemplo, QuickCheck prueba con ellos.

Dos propiedades: la derivada se parece a la pendiente, y pasar a limpio no cambia el valor.

```text
prop_deriva :: Expr -> Property
prop_deriva e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (deriva e)) (pendiente e x))

prop_simplifica :: Expr -> Property
prop_simplifica e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (simplifica e)) (valor x e))
```

```text
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
```

Y lo mismo con 50 semillas. Para ver que la comprobación pilla errores, se le da una tabla con el error clásico de quien empieza, (f · g)' = f' · g':

```text
derivaMal :: Expr -> Expr
derivaMal (Por f g) = Por (derivaMal f) (derivaMal g)
derivaMal (Mas f g) = Mas (derivaMal f) (derivaMal g)
derivaMal e         = deriva e
```

```text
*** Failed! Falsified (after 5 tests and 1 shrink):
Por (Pot X 1) (Pot (Num 3) 2)
0.6998110605998294
```

`x^1 · 3^2`: es 9x, y su derivada es 9. Con el producto mal, sale 1 · 0 = 0. Falla con las 50 semillas.

La pendiente también tiene sus límites. Con 10 000 pruebas por semilla en lugar de 100, `prop_deriva` falla con 17 semillas de 50. No es `deriva` la que falla, es la pendiente. Uno de esos casos es `sen (x^2 · (3^3)^3)`, que oscila tan deprisa que la pendiente se separa de la derivada. En x = 0,9, la derivada da −33 248,28 y la pendiente, −33 241,33. El ejercicio 8 lo comprueba de otra manera, sin aproximar.

::::{div}
:class: afondo
### 6 · Leer la expresión

Falta que la máquina lea `x^2 * sen x` escrito a mano. El módulo `Text.ParserCombinators.ReadP`, que viene con GHC, sirve para escribir un **analizador**: una función que convierte un texto en un dato. Un analizador de `ReadP` es una mónada (capítulo 21): se encadenan con `do`, y cada paso se come un trozo del texto.

La gramática es la de la pizarra, de lo que menos aprieta a lo que más: una suma es una lista de productos separados por `+`; un producto, una lista de potencias separadas por `*`; una potencia, un átomo con un `^` y un número detrás o sin él; y un átomo es un número, la `x`, un seno, un coseno o una suma entre paréntesis.

```text
suma, producto, potencia, atomo :: ReadP Expr
suma     = chainl1 producto (Mas <$ simbolo "+")
producto = chainl1 potencia (Por <$ (simbolo "*" +++ simbolo "·"))
potencia = do
  a <- atomo
  option a (Pot a <$> (simbolo "^" *> numero))
atomo = choice
  [ Num <$> numero
  , X <$ simbolo "x"
  , Sen <$> (simbolo "sen" *> atomo)
  , Cos <$> (simbolo "cos" *> atomo)
  , between (simbolo "(") (simbolo ")") suma
  ]

simbolo :: String -> ReadP String
simbolo s = skipSpaces *> string s

numero :: ReadP Int
numero = skipSpaces *> (read <$> munch1 isDigit)

leer :: String -> Maybe Expr
leer s = case [ e | (e, "") <- readP_to_S (suma <* skipSpaces <* eof) s ] of
  [e] -> Just e
  _   -> Nothing
```

- `chainl1 p op` lee `p op p op p…` y junta los resultados por la izquierda: `x + x + x` es `Mas (Mas X X) X`.
- `Mas <$ simbolo "+"` lee un `+` y da `Mas`. `a *> b` lee `a`, después `b`, y se queda con lo de `b`; `a <* b`, con lo de `a`.
- `option a p` prueba `p`, y si no puede, da `a`. `choice` prueba las formas de la lista, y `+++` acepta las dos maneras de escribir el producto.
- `readP_to_S` da todas las maneras de leer el texto. `leer` se queda con la que se come el texto entero, si es una sola.

`leer "x^2 * sen x"` da `Just (Por (Pot X 2) (Sen X))`, y `leer "x^2 *"`, `Nothing`.

¿Lee `leer` lo que escribe `muestra`? QuickCheck lo prueba con `leer (muestra e) == Just e`, y la propiedad falla:

```text
*** Failed! Falsified (after 18 tests):
Mas (Sen (Por X (Sen (Num 2)))) (Mas (Cos (Sen X)) (Pot (Pot X 3) 2))
```

Lo que falla es la suma de la derecha. `Mas X (Mas X X)` se escribe `x + x + x`, que `leer` agrupa por la izquierda: `Mas (Mas X X) X`. Vale lo mismo, pero es otro árbol. `muestra` perdía la forma del árbol, y QuickCheck lo ha encontrado. El arreglo es tratar la suma de la derecha como si estuviera dentro de un producto, con `m 1 b` en lugar de `m 0 b`: entonces escribe `x + (x + x)`. Con ese cambio, la propiedad pasa con las 50 semillas.

La máquina entera, que lee una línea y escribe su derivada:

```text
main :: IO ()
main = do
  linea <- getLine
  case leer linea of
    Nothing -> putStrLn "No entiendo la expresión"
    Just e  -> putStrLn (muestra (simplifica (deriva e)))
```

```text
$ echo "x^2 * sen x" | ./deriva
2 · x · sen x + x^2 · cos x
$ echo "sen (x^2) + cos x" | ./deriva
cos (x^2) · (2 · x) + (-1) · sen x
$ echo "x^2 *" | ./deriva
No entiendo la expresión
```
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| La expresión | `data Expr` | una clase por forma (`@dataclass`) | `inductive Expr` |
| Una regla por forma | ecuaciones con patrones | `match`, con `case Por(f, g):` | `match`, con `\| .por f g =>` |
| Si falta una forma | avisa con `ghc -W` | nada: la función devuelve `None` | no compila: *Missing cases* |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `deriva` sin la fila de `Exp` da `None` con `Exp(X())`, sin ningún error. En Lean, la definición no se acepta hasta que tiene todas las filas: *Missing cases: (Expr.exp _)*.
:::

## Conexiones

- **McCarthy, 1960.** El artículo con el que John McCarthy presentó LISP, *Recursive Functions of Symbolic Expressions and Their Computation by Machine* (abril de 1960), pone como ejemplo las derivadas de expresiones hechas con sumas y productos. Entre los usos previstos del lenguaje estaba escribir programas de derivación e integración.
- **SICP.** *Structure and Interpretation of Computer Programs*, de Abelson y Sussman, tiene un apartado, el 2.3.2, con una máquina de derivar que tampoco pasa a limpio. Allí la solución es que los constructores de sumas y productos tachen los ceros y los unos al construir, en lugar de dar pasadas después.
- **Macsyma.** Uno de los primeros sistemas de álgebra por ordenador de uso general empezó en el MIT en 1968. Su versión de 1982 sigue viva hoy, con licencia libre, como Maxima.
- **La derivación automática.** Los números duales del ejercicio 8 calculan el valor y la derivada a la vez, sin construir ninguna expresión. Es la forma más sencilla de la derivación automática; otra forma de la misma idea es la que usan hoy las bibliotecas que entrenan redes neuronales.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"julia","ruta":"/capitulos/proyecto-derivadas","texto":"El mismo proyecto en Julia: las expresiones de Julia ya son árboles, y deriva tiene un método por cada tipo de pieza. Allí la máquina corrige la derivada de un alumno, evaluando en puntos."},
{"libro":"sage","ruta":"/capitulos/derivadas","texto":"SageMath ya sabe derivar: diff aplica las reglas de la pizarra a la expresión, como esta máquina, y no se acerca con números."}
]}
```

## Y ahora

Aquí acaba el libro. Has empezado con `2 + 3 * 4` en GHCi y has terminado con una máquina que lee, deriva y pasa a limpio, y que QuickCheck vigila. Por el camino, la idea de todo el libro: un programa son ecuaciones, y lo que se calcula se puede seguir, paso a paso, en la pizarra.

Queda mucho fuera. Los registros (`data Punto = Punto { x :: Double, … }`), las clases con más de un tipo, las bibliotecas que generalizan las mónadas, los hilos con `async`, demostrar cosas de las listas infinitas. Con lo que sabes, puedes leer sobre todo ello. Y cuando algo no se entienda, haz lo de siempre: escríbelo pequeño, ejecútalo y mira qué hace paso a paso.

## Ejercicios

1. **Predice.** ¿Qué da `deriva (Mas X (Num 7))` sin pasar a limpio? ¿Y pasado a limpio?

2. **La cadena.** En la derivada de `sen (x^2)`, ¿qué trozo de `cos (x^2) · (2 · x)` pone la regla de la cadena? ¿Qué ecuación de `deriva` lo pone?

3. **Una regla más.** Añade a `paso` una ecuación para que `a + a` se convierta en `2 · a`. ¿Dónde tiene que ir? ¿Qué da entonces la derivada de `x · x`?

4. **Una fila nueva.** Añade la forma `Exp Expr`, para eˣ. ¿Qué ecuaciones hay que añadir? `ghc -W` avisa en `valor`, `deriva` y `muestra`, pero no en `paso`: ¿por qué? ¿Qué le falta a `paso` con `Exp`?

5. **Potencias.** ¿Qué da `muestra (simplifica (deriva (Pot X 3)))`?

6. **Cuenta de bolsillo.** ¿Cuánto vale la derivada de `x² · sen x` en x = 1? Calcúlalo con `valor` y con la calculadora.

::::{div}
:class: afondo
7. **`sen x^2`.** ¿Qué árbol da `leer "sen x^2"`? ¿Es lo mismo que `sen (x^2)`?

8. **Números duales.** Escribe `duales :: Double -> Expr -> (Double, Double)`, que dé a la vez el valor y la derivada en un punto, aplicando la tabla a los números en lugar de a la expresión: por ejemplo, el producto de `(u, u')` y `(v, v')` es `(u * v, u' * v + u * v')`. Compara `valor x (deriva e)` con `snd (duales x e)` usando QuickCheck. ¿Qué error de `deriva` no podría encontrar esta comprobación?
::::

## Solucionario

1. Sin pasar a limpio, `Mas (Num 1) (Num 0)`: 1 + 0. Pasado a limpio, `Num 1`.

2. El `(2 · x)` del final, la derivada de lo de dentro. Lo pone el `deriva f` de la ecuación `deriva (Sen f) = Por (Cos f) (deriva f)`, con `f = Pot X 2`.

3. Antes de `paso (Mas a b) = Mas (paso a) (paso b)`, porque Haskell prueba las ecuaciones en orden, y esa encaja con todas las sumas:

   ```text
   paso (Mas a b) | a == b = Por (Num 2) a
   ```

   Con ella, la derivada de `x · x` sale `2 · x`.

4. Una ecuación en `valor` (`exp (valor x a)`), una en `deriva` (`deriva (Exp f) = Por (Exp f) (deriva f)`) y una en `muestra`. `paso` termina con `paso e = e`, que encaja con todo, también con `Exp`, y GHC no tiene nada que avisar. Pero `paso` no baja dentro de una `Exp`: `Exp (Por (Num 1) X)` se queda así. Hace falta `paso (Exp a) = Exp (paso a)`. Una ecuación que encaja con todo le quita a GHC la ocasión de avisar.

5. `3 · x^2`.

6. 2 · sen 1 + cos 1 = 2,2232442754839328. `valor 1` da lo mismo, con la derivada sin pasar a limpio y pasada a limpio.

::::{div}
:class: afondo
7. `Pot (Sen X) 2`, es decir, `(sen x)^2`: en la gramática, el `^` se aplica al átomo que tiene delante, y `sen x` es un átomo. Para el seno de x², hay que escribir `sen (x^2)`.

8. Por ejemplo:

   ```text
   duales :: Double -> Expr -> (Double, Double)
   duales _ (Num n)   = (fromIntegral n, 0)
   duales x X         = (x, 1)
   duales x (Mas a b) = (u + v, u' + v')
     where (u, u') = duales x a
           (v, v') = duales x b
   duales x (Por a b) = (u * v, u' * v + u * v')
     where (u, u') = duales x a
           (v, v') = duales x b
   duales x (Pot a n) = (u ^^ n, fromIntegral n * u ^^ (n - 1) * u')
     where (u, u') = duales x a
   duales x (Sen a)   = (sin u, cos u * u')
     where (u, u') = duales x a
   duales x (Cos a)   = (cos u, negate (sin u) * u')
     where (u, u') = duales x a
   ```

   La propiedad pasa con las 50 semillas, también con 10 000 pruebas por semilla, donde la pendiente fallaba en 17. En `sen (x^2 · (3^3)^3)`, en x = 0,9, las dos dan −33 248,28. Pero `duales` aplica la misma tabla: si una fila estuviera mal en las dos funciones, por ejemplo el producto, las dos se equivocarían igual y la propiedad pasaría. La pendiente no sabe nada de la tabla, y por eso pilla esos errores.
::::
