---
title: "Mónadas"
subtitle: La gincana
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En una gincana, cada prueba esconde la pista de la siguiente. Resuelves el acertijo de la fuente y te dice dónde está el banco; en el banco hay un sobre que te manda al quiosco. No puedes ir al quiosco sin haber pasado por el banco: no sabrías que tienes que ir allí.

Y si en una prueba te quedas sin pista, la gincana se acaba para ti. Nadie te deja seguir «por si acaso». No hay nada con lo que seguir.

## La pregunta

En el capítulo 20, `<*>` juntaba dos bolsas, pero cada una se preparaba por su lado. En el 12, `telefonoDe` buscaba un apodo y, **con lo que encontraba**, buscaba un teléfono: el segundo paso necesitaba el resultado del primero. Hacerlo con `case` era una escalera que bajaba un peldaño con cada búsqueda. Y con `fmap` salía una bolsa dentro de otra, `Maybe (Maybe String)`.

¿Cómo se encadenan pasos que pueden fallar, cuando cada uno usa lo que dio el anterior?

## La idea

:::{important} `>>=`: con lo que salga, sigue
`>>=` (se lee «bind», enlazar) recibe un recipiente y una función que, con lo de dentro, fabrica **otro recipiente**:

`(>>=) :: Monad m => m a -> (a -> m b) -> m b`

Para `Maybe` son dos ecuaciones. Si llega `Nothing`, se acabó. Si llega `Just x`, la función recibe la `x` y decide el paso siguiente.

Una **mónada** es un recipiente con `>>=` y con `return`, que mete un valor sin hacer nada más. `Maybe`, `Either e`, las listas e `IO` son mónadas. Y el `do` del capítulo 19 es otra forma de escribir `>>=`: vale para todas.
:::

`>>=` es el `encadena` del ejercicio 8 del capítulo 12, con otro nombre. Allí se escribía a mano para `Maybe`; aquí cada recipiente trae el suyo, como traía su `fmap`.

## Construcción

### 1 · La escalera, sin escalera

:::{tip} Predice
Con `"Lu"`, las dos búsquedas encuentran algo. Con `"Pepe"`, la primera falla. ¿Se llega a mirar la agenda?
:::

```haskell
apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefonoDe :: String -> Maybe String
telefonoDe apodo = lookup apodo apodos >>= \nombre -> lookup nombre agenda

main :: IO ()
main = do
  print (telefonoDe "Lu")
  print (telefonoDe "Pepe")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monadas-1.json","config":{"etiqueta":">>=","idea":"Mira lo que hace >>= con cada respuesta de la primera búsqueda: con un Just, le pasa el nombre a la lambda; con un Nothing, termina.","titulo":"El teléfono de Lu, sin escalera"}}
```

`Just "600 333 444"` y `Nothing`. La narración enseña las dos ecuaciones de la instancia `Monad Maybe`:

```text
Nothing >>= _ = Nothing
Just x  >>= f = f x
```

Con `"Lu"`, la primera búsqueda da `Just "Luis"`, y `>>=` le pasa `"Luis"` a la lambda, que busca en la agenda. Con `"Pepe"`, da `Nothing`, y la lambda **no llega a usarse**: la agenda ni se mira.

Es el `case` del capítulo 12, sacado y con nombre. Ya no hay escalera: una tercera búsqueda sería otro `>>=` a la derecha, sin bajar otro peldaño.

### 2 · La tercera búsqueda, con `do`

En el capítulo 12 quedó pendiente la tercera búsqueda: el prefijo del país. Ahora hay tres pasos que pueden fallar, y se pueden escribir con el mismo `do` de `main`.

:::{tip} Predice
Para `"Anita"`, las dos primeras búsquedas encuentran algo, pero `paises` no sabe nada de Ana. ¿Qué escribe la segunda línea?
:::

```haskell
apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

paises :: [(String, String)]
paises = [("Luis", "+351")]

llamarA :: String -> Maybe (String, String)
llamarA apodo = do
  nombre   <- lookup apodo apodos
  telefono <- lookup nombre agenda
  prefijo  <- lookup nombre paises
  return (prefijo, telefono)

main :: IO ()
main = do
  print (llamarA "Lu")
  print (llamarA "Anita")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monadas-2.json","config":{"etiqueta":"do","idea":"Mira la pizarra en el primer paso: el do ya es una cadena de >>=. Cada <- es una prueba de la gincana.","titulo":"Tres pruebas seguidas"}}
```

`Just ("+351","600 333 444")` y `Nothing`. En el primer paso de cada línea, la pizarra ya no enseña el `do`, sino una cadena de `>>=`. Es lo que hace GHC: cada `x <- e` seguido del resto se convierte en `e >>= \x -> resto`.

```text
lookup apodo apodos >>= \nombre ->
  lookup nombre agenda >>= \telefono ->
    lookup nombre paises >>= \prefijo ->
      return (prefijo, telefono)
```

Con Anita, las dos primeras pruebas salen bien y la tercera no: un solo `Nothing` en cualquier paso, y el resultado entero es `Nothing`. Y `return`, en `Maybe`, es `Just`: la narración lo dice al usar la ecuación `return x = Just x` de la instancia.

Fíjate en que `nombre` se usa dos veces, en la segunda y en la tercera búsqueda. Con `<*>` no se podría: allí cada bolsa iba por su lado, sin ver lo de las otras.

### 3 · Con el motivo: `Either`

Con `Either`, el `do` es el mismo, pero un fallo lleva su motivo. Este programa saca dinero tres veces seguidas, y cada retirada parte del saldo que dejó la anterior.

:::{tip} Predice
Con 120 euros alcanza para las tres retiradas. Con 100, ¿en cuál se para?
:::

```haskell
retira :: Int -> Int -> Either String Int
retira saldo c
  | c > saldo = Left "no llega"
  | otherwise = Right (saldo - c)

tres :: Int -> Either String Int
tres saldo = do
  s1 <- retira saldo 30
  s2 <- retira s1 50
  retira s2 40

main :: IO ()
main = do
  print (tres 120)
  print (tres 100)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monadas-3.json","config":{"etiqueta":"Either","idea":"Cada retirada recibe el saldo que dejó la anterior. Con un Left, >>= no sigue: el motivo pasa hasta el final.","titulo":"Tres retiradas"}}
```

`Right 0` y `Left "no llega"`. Con 100 euros, las dos primeras retiradas dejan 20, y la tercera pide 40. Las ecuaciones de `>>=` para `Either` son las de `Maybe` con el motivo dentro:

```text
Left e  >>= _ = Left e
Right x >>= f = f x
```

Compáralo con el formulario del capítulo 20. Allí el nombre y la edad se comprobaban por separado, y `<*>` bastaba. Aquí cada paso necesita el saldo del anterior, y hace falta `>>=`. Esa es la diferencia entre `Applicative` y `Monad`: con `>>=`, lo que sale de un paso decide el siguiente.

### 4 · `IO` era una mónada

El `do` de `main` también es `>>=`. Desde el capítulo 19 has estado usando una mónada sin decirlo.

:::{tip} Predice
`getLine >>= putStrLn` no tiene ningún `do`. ¿Qué hace si alguien teclea `eco`?
:::

```haskell
main :: IO ()
main = getLine >>= putStrLn
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/21-monadas-4.json","entrada":"eco\n","config":{"etiqueta":"IO","idea":">>= cumple la primera acción y le pasa lo que dé a la función, que fabrica la siguiente acción.","titulo":"Leer y repetir"}}
```

Escribe `eco`. `>>=` cumple `getLine`, coge el texto y se lo da a `putStrLn`, que con él fabrica la acción siguiente. Es el `x <- getLine` del capítulo 19, sin escribir la `x`.

La gincana sirve igual: cada prueba es una acción, y la pista es lo que da. En `Maybe` la gincana se acaba con un `Nothing`; en `IO`, con un error, como el `divide by zero` del capítulo 19.

### 5 · La bolsa dentro de la bolsa

La grieta del capítulo 20 era esta: con `fmap`, una función que devuelve otro `Maybe` deja una bolsa dentro de otra.

```text
fmap (\nombre -> lookup nombre agenda) (lookup "Lu" apodos)
```

da `Just (Just "600 333 444")`. Para quitar una bolsa está `join`, del módulo `Control.Monad`: `join (Just (Just 5))` es `Just 5`, y `join (Just Nothing)` es `Nothing`. Con eso, `>>=` es justo «`fmap` y luego `join`»:

```text
m >>= f  =  join (fmap f m)
```

Y al revés, `fmap` sale de `>>=` y `return`: `fmap f m = m >>= \x -> return (f x)`. Toda mónada es un funtor, y por eso GHC pide que una instancia de `Monad` tenga también las de `Functor` y `Applicative`.

### 6 · Las listas: todas las combinaciones

En una lista, `>>=` aplica la función a cada elemento y junta todas las listas que salen. El `do` da entonces todas las combinaciones:

```text
do
  n <- [1, 2]
  c <- "ab"
  return (n, c)
```

da `[(1,'a'),(1,'b'),(2,'a'),(2,'b')]`. Es lo mismo que la comprensión `[(n, c) | n <- [1, 2], c <- "ab"]`. No por casualidad: en 1990, Philip Wadler mostró que las comprensiones de listas se pueden generalizar a cualquier mónada. Una lista es una gincana en la que cada prueba da varias pistas, y se siguen todas.

::::{div}
:class: afondo
### 7 · Las tres leyes

Como `fmap`, `>>=` y `return` tienen que cumplir unas leyes. Son tres:

```text
return x >>= f   =  f x
m >>= return     =  m
(m >>= f) >>= g  =  m >>= (\x -> f x >>= g)
```

Las dos primeras dicen que `return` no hace nada: ni al principio de una cadena ni al final. La tercera dice que da igual cómo se agrupen los pasos, como en una suma. Es lo que permite escribir un `do` largo sin pensar en paréntesis.

La primera, para `Maybe`, son dos renglones: `return x >>= f` es `Just x >>= f`, por la definición de `return`, y eso es `f x`, por la de `>>=`. Las otras dos se demuestran por casos, como las del capítulo 20:

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/21-monadas-1.json","config":{"etiqueta":"segunda ley","idea":"return al final de la cadena no cambia nada. Un caso para Nothing y otro para Just x."}}
```

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/21-monadas-2.json","config":{"etiqueta":"tercera ley","idea":"En el caso Just x, los dos lados llegan a f x >>= g. En el lado derecho hace falta aplicar una lambda al revés."}}
```

En matemáticas, una mónada es una estructura de la teoría de categorías que cumple estas mismas leyes, escritas de otra manera. Saunders Mac Lane la resumió con una frase que en Haskell se ha hecho famosa: una mónada es un monoide en la categoría de los endofuntores. El monoide es lo de la suma de antes: una operación asociativa con un elemento que no hace nada.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Dos búsquedas seguidas | `lookup a apodos >>= \n -> lookup n agenda` | `n = apodos.get(a)`, y luego `if n is None: …` | `apodos.lookup a >>= fun n => agenda.lookup n` |
| Con `do` | `do { n <- lookup a apodos; lookup n agenda }` | No hay | `do let n ← apodos.lookup a; agenda.lookup n` |
| Fallar con motivo | `Either String` con `do` | Excepciones: `raise` y `try` | `Except String` con `do` |
| Todas las combinaciones | `do` con listas | `[(n, c) for n in [1, 2] for c in "ab"]` | `List` no tiene `>>=`: *failed to synthesize instance of type class Bind List* |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. Python no encadena: cada `None` se comprueba a mano, o se deja que una excepción salte fuera. Lean tiene `do` para cualquier mónada, como Haskell, pero no le da `>>=` a las listas.
:::

## Conexiones

- **Historia.** Las mónadas nacieron en la topología algebraica: Roger Godement las usó en 1958 con el nombre de «construcción estándar», y más tarde se llamaron «triples». El nombre «mónada» lo propuso Jean Bénabou en 1967, tras una reunión de especialistas en categorías en Oberwolfach. Eugenio Moggi las llevó a los lenguajes de programación en *Computational lambda-calculus and monads* (LICS, 1989), como una forma de describir los efectos: fallar, guardar un estado, hablar con el mundo. Philip Wadler las trajo a la programación funcional, con *Comprehending monads* (1990) y *The essence of functional programming* (POPL, 1992). Haskell 1.3, en 1996, hizo oficiales la entrada y salida con mónadas y la notación `do`.
- **Matemáticas.** La frase de Mac Lane está en su libro *Categories for the Working Mathematician* (1971). El chiste de «¿cuál es el problema?» que suele acompañarla no es suyo: es de una historia en broma de los lenguajes de programación. Lo serio es la idea: un monoide es una operación asociativa con un neutro, como la suma con el 0 o la concatenación de listas con `[]`, y una mónada es lo mismo, pero con pasos de cálculo en lugar de números.
- **Componer pasos.** Las tres leyes dicen que encadenar pasos con `>>=` se comporta como componer funciones con el punto del capítulo 9: hay un paso que no hace nada (`return`, como `id`) y la forma de agruparlos da igual. Una mónada es una forma de componer funciones que, además de dar un resultado, pueden fallar, dar varios o tocar el mundo.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/errores","texto":"La comanda con la nota «no queda pulpo»: allí, cada paso que puede fallar va seguido de un if err != nil. La escalera del capítulo 12, escrita a mano en cada peldaño."},
{"libro":"python","ruta":"/capitulos/excepciones","texto":"El metro cerrado y el plan B: allí un fallo salta fuera con una excepción y deja sin hacer lo que venía detrás, como un Nothing en una cadena de >>=."},
{"libro":"rust","ruta":"/capitulos/option","texto":"El ? de Rust hace lo que el <- de un do con Either: si llega un Err, la función sale con él; si llega un Ok, sigue con lo de dentro."}
]}
```

## La grieta

Los programas de este libro son pequeños: caben en un archivo. Uno de verdad, como el contador de palabras del capítulo 26, tiene partes que conviene separar: leer el texto, partirlo en palabras, contarlas, escribir el resultado. Y tiene partes que ya escribió otra persona, como `Data.Map`.

¿Cómo se parte un programa de Haskell en piezas, cada una en su archivo, y cómo se usan las bibliotecas que no vienen con GHC?

## Ejercicios

1. **Predice.** ¿Qué dan `Just 3 >>= \x -> Just (x + 1)` y `Nothing >>= \x -> Just (x + 1)`? ¿Se usa la lambda en el segundo?

2. **Mitades.** `mitad n` da `Just (n `div` 2)` si `n` es par y `Nothing` si es impar. ¿Qué da `Just 20 >>= mitad >>= mitad >>= mitad`? ¿En qué paso se acaba la gincana?

3. **Traducir un `do`.** Escribe sin `do`, con `>>=`, esta expresión, y di qué da:

   ```text
   do
     x <- Just 2
     y <- Just 3
     return (x * y)
   ```

4. **No se mezclan.** ¿Por qué no compila esto?

   ```text
   main :: IO ()
   main = do
     nombre <- lookup "Lu" apodos
     putStrLn nombre
   ```

5. **Combinaciones.** ¿Qué da este `do`? Escríbelo también como comprensión de listas.

   ```text
   do
     x <- [1, 2, 3]
     y <- [x, 10 * x]
     return y
   ```

6. **Quitar una bolsa.** Con `join` de `Control.Monad`, arregla la grieta del capítulo 20: escribe `telefonoDe` con `fmap` y `join`, sin `>>=` ni `do`. ¿Qué dan `join (Just Nothing)` y `join [[1, 2], [3]]`?

::::{div}
:class: afondo
7. **La primera ley con `Either`.** Demuestra, con la definición de `>>=` para `Either` y `return x = Right x`, que `return x >>= f = f x`. ¿Hacen falta casos?

8. **Una comprobación por elemento.** `mapM` es el `map` de las mónadas: aplica una función que devuelve una mónada a cada elemento y junta los resultados. ¿Qué dan `mapM positivo [3, 1, 2]` y `mapM positivo [3, -1, 2]`, con `positivo x = if x > 0 then Just x else Nothing`? ¿Qué tiene que ver con el `mapM_` del capítulo 19?
::::

## Solucionario

1. `Just 4` y `Nothing`. En el segundo, `Nothing >>= _ = Nothing` no mira la función: la lambda no se usa.

2. `Nothing`. 20 da `Just 10`, 10 da `Just 5`, y 5 es impar: la tercera prueba falla. Con `mitad`:

   ```text
   mitad :: Int -> Maybe Int
   mitad n
     | even n    = Just (n `div` 2)
     | otherwise = Nothing
   ```

3. `Just 2 >>= \x -> Just 3 >>= \y -> return (x * y)`, que da `Just 6`. Cada `<-` se convierte en un `>>=` con una lambda, y la última línea queda tal cual.

4. Las líneas de un `do` tienen que ser todas de la misma mónada. `main` es una acción de `IO`, y `lookup "Lu" apodos` es un `Maybe String`. GHC lo dice: *Couldn't match type ‘Maybe’ with ‘IO’* (error GHC-83865). Para usar el resultado de la búsqueda en `main`, se abre con un `case` o con `maybe`:

   ```text
   main :: IO ()
   main = case lookup "Lu" apodos of
     Nothing     -> putStrLn "no está"
     Just nombre -> putStrLn nombre
   ```

5. `[1,10,2,20,3,30]`. Para cada `x`, dos respuestas: `x` y `10 * x`. Como comprensión: `[y | x <- [1, 2, 3], y <- [x, 10 * x]]`.

6. Con `fmap` queda una bolsa dentro de otra, y `join` quita una:

   ```text
   import Control.Monad (join)

   telefonoDe :: String -> Maybe String
   telefonoDe apodo = join (fmap (\nombre -> lookup nombre agenda) (lookup apodo apodos))
   ```

   Con `"Lu"` da `Just "600 333 444"`. `join (Just Nothing)` es `Nothing`, y `join [[1, 2], [3]]` es `[1,2,3]`: en las listas, `join` es el `concat` del capítulo 8.

::::{div}
:class: afondo
7. No hacen falta casos, porque el valor de la izquierda se sabe: es `Right x`.

   ```text
   return x >>= f
   = Right x >>= f      { definición de return }
   = f x                { definición de >>= }
   ```

8. `Just [3,1,2]` y `Nothing`. `mapM` hace una comprobación por elemento y, si todas salen bien, junta los resultados en una lista dentro del `Just`; con una que falle, todo es `Nothing`. `mapM_` es lo mismo, pero se queda sin los resultados: por eso, en el capítulo 19, servía para cumplir acciones de las que solo importaba lo que hacían.
::::
