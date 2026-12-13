---
title: "Maybe y Either"
subtitle: El mostrador de la farmacia
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Pides un jarabe en el mostrador de una farmacia. La farmacéutica va a la trastienda y vuelve. Pueden pasar dos cosas: trae la caja, o vuelve con las manos vacías y te dice «no me queda».

Lo que no hace nunca es darte una caja vacía como si fuera el jarabe. Tampoco cierra la farmacia porque no le queda.

A veces, además, te dice **por qué** no te lo da: «llega mañana» o «sin receta no puedo». Y no es lo mismo. Con la primera respuesta, vuelves mañana; con la segunda, vas al médico.

## La pregunta

Al final del capítulo anterior quedó una función a medias. `telefono` busca un nombre en una agenda, y cuando no lo encuentra no tiene nada que devolver:

```text
telefono _ [] = ???
```

`""` parece un teléfono más. `error` para el programa. ¿Cómo dice una función «no hay respuesta», sin engañar y sin pararse? ¿Y cómo dice por qué?

## La idea

Con un tipo que tiene las dos respuestas de la farmacéutica: **o** no hay nada, **o** hay algo, y lo trae.

```text
data Maybe a = Nothing | Just a
```

:::{important} Una respuesta que puede no estar
Un `Maybe String` es **o** `Nothing` **o** `Just` con un texto dentro. La `a` es un **hueco**: en su lugar va el tipo de lo que se trae. `Maybe String`, `Maybe Int`, `Maybe Figura`.
:::

No hace falta escribirlo: ya está en la biblioteca, igual que `Bool`.

## Construcción

### 1 · Un tipo con un hueco

Hasta ahora, un `data` decía exactamente qué llevaba dentro: `Circulo` llevaba un `Double`. `Maybe` deja un hueco, y el hueco se llena al usarlo.

:::{tip} Predice
¿De qué tipo es `Just` sin su dato? ¿Y `Just "600 111 222"`?
:::

```haskell
hay :: Maybe String
hay = Just "600 111 222"

main :: IO ()
main = print 1
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-1.json","evaluador":{"tipos":"hay"},"config":{"etiqueta":"tipos","idea":"Just es un constructor, como Rectangulo: una función. Con un texto dentro, el hueco se llena con String.","titulo":"Los tipos de una respuesta"}}
```

Pregúntale a GHCi y verás el hueco antes de llenarse:

```text
ghci> :type Just
Just :: a -> Maybe a
ghci> :type Nothing
Nothing :: Maybe a
```

`Just` recibe **cualquier cosa**, `a`, y la envuelve. `Nothing` vale para un `Maybe` de lo que sea: no trae nada, así que da igual qué no trae.

Y aquí se cumple una promesa del capítulo anterior. La `Lista` que escribimos a mano solo valía para enteros. Las listas de Haskell, `[a]`, tienen un hueco, como `Maybe a`. Con un hueco, nuestra lista valdría para todo:

```text
data Lista a = Vacia | Vagon a (Lista a)
```

### 2 · Buscar en la agenda

Ya se puede terminar `telefono`. Si encuentra el nombre, trae el teléfono con `Just`. Si se acaba la agenda, contesta `Nothing`.

:::{tip} Predice
Busca a Eva, que no está. ¿Cuántas veces se compara un nombre?
:::

```haskell
agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefono :: String -> [(String, String)] -> Maybe String
telefono _ [] = Nothing
telefono n ((nombre, tel) : resto)
  | n == nombre = Just tel
  | otherwise   = telefono n resto

main :: IO ()
main = print (telefono "Eva" agenda)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-2.json","evaluador":{"decide":true},"config":{"etiqueta":"buscar","idea":"Dos nombres, dos comparaciones. Al acabarse la agenda, la primera ecuación contesta: no hay nada.","titulo":"Buscar a Eva"}}
```

Escribe `Nothing`. Con `"Luis"`, escribiría `Just "600 333 444"`. Las dos respuestas son del mismo tipo, `Maybe String`, y las dos son honradas: ni un teléfono falso ni un programa parado.

Fíjate en el patrón `((nombre, tel) : resto)`: abre el primer vagón y, a la vez, la tupla que lleva dentro.

### 3 · Abrir la respuesta

Un `Maybe String` **no es** un `String`. Si intentas usarlo como un texto, GHC no te deja:

```text
main = putStrLn (lookup "Ana" agenda ++ "!")
```

```text
error: [GHC-83865]
    • Couldn't match expected type: [Char]
                  with actual type: Maybe String
```

Esa es la gracia. Antes de usar el teléfono, hay que abrir la respuesta y decidir qué hacer si no hay nada. Se abre con patrones, como una figura:

```haskell
import Data.Maybe (fromMaybe)

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

aviso :: Maybe String -> String
aviso Nothing  = "no está en la agenda"
aviso (Just t) = t

main :: IO ()
main = do
  putStrLn (aviso (lookup "Luis" agenda))
  putStrLn (fromMaybe "no está" (lookup "Eva" agenda))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-3.json","config":{"etiqueta":"abrir","idea":"lookup es telefono, ya hecho en la biblioteca. aviso abre la respuesta con patrones; fromMaybe, con un valor por si no hay nada.","titulo":"Usar la respuesta"}}
```

Tres cosas nuevas:

- **`lookup`** es nuestra `telefono`, en la biblioteca y para cualquier tipo: `lookup :: Eq a => a -> [(a, b)] -> Maybe b`. El `Eq a =>` dice que las claves se tienen que poder comparar; lo leerás bien en el capítulo 14.
- **`fromMaybe`** (de `Data.Maybe`) abre la respuesta con un valor de repuesto: `fromMaybe "no está"`.
- **`maybe`** hace lo mismo y, además, transforma lo que encuentra: `maybe "no está" (\t -> "llama al " ++ t)`.

Si se te olvida el caso `Nothing` y compilas con `-Wall`, GHC avisa, como en el capítulo 11:

```text
warning: [GHC-62161] [-Wincomplete-patterns]
    Patterns of type ‘Maybe String’ not matched: Nothing
```

Hay una salida de emergencia, `fromJust`, que abre sin mirar. Con `Nothing` se para: *Maybe.fromJust: Nothing*. Es una función parcial, como `head`: mejor no usarla.

### 4 · El primero, sin pararse

En el capítulo 6, `primero []` paraba el programa: un tren vacío no tiene primer vagón. Quedó una promesa: dar respuesta cuando no la hay.

:::{tip} Predice
¿Qué escribe `map primero [[3, 1], [], [7]]`?
:::

```haskell
primero :: [Int] -> Maybe Int
primero []      = Nothing
primero (x : _) = Just x

main :: IO ()
main = print (map primero [[3, 1], [], [7]])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-4.json","config":{"etiqueta":"primero","idea":"La lista vacía ya no para nada: contesta Nothing, y map sigue con la siguiente.","titulo":"El primero de cada lista","entera":true}}
```

`[Just 3,Nothing,Just 7]`. La función ya es **total**: tiene respuesta para todas las listas. Lo que cambia es la firma, que ya no promete un `Int`, sino quizá un `Int`. Quien la use lo sabe antes de compilar.

### 5 · Decir por qué: `Either`

`Nothing` dice que no hay respuesta, pero no dice por qué. Es la farmacéutica que vuelve con las manos vacías. Cuando el motivo importa, se usa `Either`:

```text
data Either a b = Left a | Right b
```

Tiene **dos** huecos. `Right` lleva la respuesta buena; `Left`, lo que haya que contar cuando no la hay, casi siempre un texto. Es una costumbre fácil de recordar: en inglés, *right* también quiere decir «correcto».

:::{tip} Predice
`divide 12` sobre `[4, 0, 5]`. ¿Se para con el 0?
:::

```haskell
divide :: Int -> Int -> Either String Int
divide _ 0 = Left "no se divide entre 0"
divide a b = Right (a `div` b)

main :: IO ()
main = print (map (divide 12) [4, 0, 5])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-5.json","config":{"etiqueta":"Either","idea":"El 0 no para nada: da un Left con el motivo, y map sigue con el 5.","titulo":"Dividir 12"}}
```

`[Right 3,Left "no se divide entre 0",Right 2]`. En el capítulo 3, ``7 `div` 0`` paraba el programa con *divide by zero*. Ahora el fallo es un valor más, que viaja por la lista y se puede mirar cuando convenga.

Para abrir un `Either` hay patrones (`Left m` y `Right x`) y la función `either`, que pide qué hacer en cada caso.

### 6 · Contar otra vez

Con lo del capítulo 11 se puede contar cuántos valores tienen:

| Tipo | Valores | Cuántos |
|---|---|---|
| `Maybe Bool` | `Nothing`, `Just False`, `Just True` | 1 + 2 = 3 |
| `Either Bool Semaforo` | `Left False`, `Left True`, `Right Rojo`… | 2 + 3 = 5 |

`Maybe a` es **una suma**: un valor más, `Nothing`, además de los de `a`. `Either a b` también: los de `a` más los de `b`. Son los `data` del capítulo 11, con huecos.

::::{div}
:class: afondo
### 7 · Encadenar búsquedas

Ahora la agenda guarda nombres, y otra lista guarda apodos. Para llamar a «Lu» hay que buscar dos veces: primero su nombre, y luego su teléfono. Y cualquiera de las dos búsquedas puede fallar.

```haskell
apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefonoDe :: String -> Maybe String
telefonoDe apodo = case lookup apodo apodos of
  Nothing     -> Nothing
  Just nombre -> lookup nombre agenda

main :: IO ()
main = print (telefonoDe "Lu")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/12-maybe-either-6.json","config":{"etiqueta":"a fondo","idea":"Si la primera búsqueda trae algo, se busca con ello. Si no, Nothing pasa de largo.","titulo":"El teléfono de Lu"}}
```

Funciona, pero mira la forma. Con una tercera búsqueda (el prefijo del país, por ejemplo), habría otro `case` dentro del `Just`, con otro `Nothing -> Nothing`. Una escalera que baja un peldaño con cada búsqueda, y en cada peldaño la misma línea: si no hay nada, no hay nada.

Cuando un trozo se repite así, ya sabes qué pasa en este libro: se saca y se le pone nombre. El ejercicio 8 lo empieza. El capítulo 21 lo termina, y ese nombre es el de la palabra más temida de Haskell: mónada.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| No hay respuesta | `Nothing` | `None` | `none` |
| Sí la hay | `Just "600 333 444"` | `"600 333 444"`, sin envolver | `some "600 333 444"` |
| Buscar a Eva | `lookup "Eva" agenda` da `Nothing` | `agenda.get("Eva")` da `None`; `agenda["Eva"]` lanza `KeyError` | `agenda.lookup "Eva"` da `none` |
| Usarlo como un texto | No compila (GHC-83865) | `None + "!"` falla al ejecutar: *TypeError* | No compila |
| Olvidar el caso vacío | Aviso con `-Wall` | Nadie avisa | No compila: *Missing cases* |
| Con el motivo | `Either String Int` | Una excepción | `Except String Nat` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, un texto y un `None` viajan por el mismo sitio, y la diferencia se descubre cuando ya es tarde.
:::

## Conexiones

- **Historia.** En 1965, al diseñar ALGOL W, Tony Hoare dejó que cualquier referencia pudiera apuntar a «nada», porque era muy fácil de programar. En 2009 dio una charla para lamentarlo, [*Null References: The Billion Dollar Mistake*](https://www.infoq.com/presentations/Null-References-The-Billion-Dollar-Mistake-Tony-Hoare/), su error de los mil millones. En Haskell, «nada» no es un valor que se cuela en cualquier tipo: tiene su propio tipo, y se ve en la firma.
- **Matemáticas.** La raíz cuadrada en los reales o 1/x no están definidas en todas partes: son **funciones parciales**. Se pueden convertir en totales añadiendo al conjunto de llegada un elemento «sin valor»: B ∪ {⊥}, que es `Maybe B`. El cardinal sube en uno, como en el apartado 6.
- **Encuestas.** Las respuestas «no sabe / no contesta» van en una casilla aparte. Si se apuntaran como un 0, la media saldría falsa. Un `""` en lugar de `Nothing` es el mismo error.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/option","texto":"El paquete cerrado de la biblioteca, que a veces trae una nota con el motivo: allí se llaman Option y Result."},
{"libro":"sql","ruta":"/capitulos/where","texto":"Nora no tiene nota: allí la falta de dato es NULL, y compararla con algo no da ni verdadero ni falso."},
{"libro":"python","ruta":"/capitulos/excepciones","texto":"La estación de metro cerrada y el plan B: allí el motivo viaja en una excepción."},
{"libro":"cpp","ruta":"/capitulos/opcional","texto":"La casilla del suplente en blanco: allí Maybe se llama std::optional, y Either se parece a std::expected. Abrir uno vacío sin mirar compila igual."}
]}
```

## La grieta

`lookup` mira la agenda nombre a nombre, desde el principio. Con dos nombres, da igual. Con mil, buscar a alguien que no está cuesta mil preguntas.

Nadie busca así en un listín de teléfonos. Se abre por la mitad, se mira si el nombre va antes o después, y se descarta la mitad que sobra. Con mil nombres, unas diez preguntas bastan.

Pero una lista no se puede abrir por la mitad: el tren solo se recorre desde la locomotora. ¿Qué forma tendrían que tener los datos para descartar la mitad en cada pregunta?

## Ejercicios

1. **El último.** Escribe `ultimo :: [Int] -> Maybe Int`. Con `[3, 1, 7]` tiene que dar `Just 7`, y con `[]`, `Nothing`.

2. **Raíz segura.** Escribe `raiz :: Double -> Maybe Double`, que dé `Nothing` con los negativos. Te servirá `sqrt`.

3. **Dónde está.** Escribe `posicion :: Char -> String -> Maybe Int`, la posición de la primera vez que aparece una letra, contando desde 0. `posicion 'l' "hola"` da `Just 2`.

4. **Saludar.** Con `maybe`, escribe `saludo :: Maybe String -> String`: con `Just "Ana"` da `"Hola, Ana"`, y con `Nothing`, `"Hola, desconocido"`.

5. **Una edad válida.** Escribe `edad :: Int -> Either String Int`: con un número negativo da `Left "negativa"`; con más de 130, `Left "demasiado grande"`; si no, `Right` con el número.

6. **Contar valores.** ¿Cuántos valores hay de `Maybe (Maybe Bool)`? ¿Y de `Either Bool Bool`? ¿Y de `Maybe ()`, si `()` tiene un solo valor?

::::{div}
:class: afondo
7. **Solo los que hay.** Escribe `soloJust :: [Maybe Int] -> [Int]`, que se quede con lo que hay dentro de los `Just`. Con `[Just 3, Nothing, Just 7]` da `[3,7]`.

8. **La escalera, una vez.** Escribe `encadena :: Maybe a -> (a -> Maybe b) -> Maybe b`: si llega `Nothing`, da `Nothing`; si llega `Just x`, aplica la función a `x`. Reescribe `telefonoDe` con ella, sin `case`.
::::

## Solucionario

1. Hay que llegar al último vagón:

   ```text
   ultimo :: [Int] -> Maybe Int
   ultimo []       = Nothing
   ultimo [x]      = Just x
   ultimo (_ : xs) = ultimo xs
   ```

2. Una guarda decide:

   ```text
   raiz :: Double -> Maybe Double
   raiz x
     | x < 0     = Nothing
     | otherwise = Just (sqrt x)
   ```

3. Si la encuentras en el resto, está una posición más allá. Por eso hay que abrir la respuesta del resto antes de sumar:

   ```text
   posicion :: Char -> String -> Maybe Int
   posicion _ [] = Nothing
   posicion c (x : xs)
     | c == x    = Just 0
     | otherwise = case posicion c xs of
         Nothing -> Nothing
         Just p  -> Just (p + 1)
   ```

   Otra vez la escalera del apartado 7.

4. `maybe` pide el valor de repuesto y qué hacer con lo que encuentre:

   ```text
   saludo :: Maybe String -> String
   saludo = maybe "Hola, desconocido" (\n -> "Hola, " ++ n)
   ```

5. Las guardas, en orden:

   ```text
   edad :: Int -> Either String Int
   edad n
     | n < 0     = Left "negativa"
     | n > 130   = Left "demasiado grande"
     | otherwise = Right n
   ```

6. `Maybe (Maybe Bool)` tiene 1 + (1 + 2) = 4: `Nothing`, `Just Nothing`, `Just (Just False)` y `Just (Just True)`. `Either Bool Bool` tiene 2 + 2 = 4. `Maybe ()` tiene 1 + 1 = 2: es como un `Bool`.

::::{div}
:class: afondo
7. Un patrón para cada forma:

   ```text
   soloJust :: [Maybe Int] -> [Int]
   soloJust []             = []
   soloJust (Nothing : ms) = soloJust ms
   soloJust (Just x : ms)  = x : soloJust ms
   ```

   En la biblioteca se llama `catMaybes`, en `Data.Maybe`.

8. El peldaño de la escalera, escrito una sola vez:

   ```text
   encadena :: Maybe a -> (a -> Maybe b) -> Maybe b
   encadena Nothing  _ = Nothing
   encadena (Just x) f = f x

   telefonoDe :: String -> Maybe String
   telefonoDe apodo =
     encadena (lookup apodo apodos) (\nombre -> lookup nombre agenda)
   ```

   Con una tercera búsqueda solo haría falta otro `encadena`, sin bajar otro peldaño. En la biblioteca, esta función es un operador, `>>=`. Lo verás en el capítulo 21.
::::
