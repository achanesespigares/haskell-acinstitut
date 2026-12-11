---
title: "Functor y Applicative"
subtitle: La tintorería
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Llevas a la tintorería una bolsa con una camisa. Al día siguiente te dan la misma bolsa, con la misma etiqueta, y dentro la camisa limpia. Nadie te cambia la bolsa por otra ni mete en ella un pantalón: lo que cambia es lo de dentro.

Si el resguardo es de una bolsa que llegó vacía, te la devuelven vacía. La tintorería no se inventa una camisa. Y si llevas un perchero con cinco prendas, recoges un perchero con cinco prendas limpias, colgadas en el mismo orden.

El traje es otra historia. La chaqueta y el pantalón vienen en dos bolsas, y para entregarte el traje hacen falta las dos. Si falta una pieza, no hay traje.

## La pregunta

`map` cambia lo de dentro de una lista y deja la lista como estaba: el mismo número de vagones, en el mismo orden. En el capítulo 13 escribiste lo mismo para los árboles, `mapArbol`. Y en el 12, para doblar el número de un `Just 3` había que abrirlo con un `case` y volver a cerrarlo.

¿Hay que escribir un `map` distinto para cada recipiente? ¿Y qué se hace cuando hay que juntar lo que llevan **dos** recipientes?

## La idea

:::{important} Un `map` para cualquier recipiente
`Functor` es la clase de tipos (capítulo 14) de los recipientes que tienen su `map`. Se llama `fmap`:

`fmap :: Functor f => (a -> b) -> f a -> f b`

Recibe una función y un recipiente, y aplica la función a lo de dentro. El recipiente no cambia: un `Just` sigue siendo un `Just`, un `Nothing` sigue siendo un `Nothing` y un árbol conserva sus ramas.

`Applicative` añade lo de juntar. Con `<*>`, una función que está dentro de un recipiente se aplica a un dato que está dentro de otro. Si falta uno de los dos, no hay resultado.
:::

Como en el capítulo 14, la clase habla del recipiente, no de lo que lleva: hay `instance Functor Maybe`, no `instance Functor (Maybe Int)`. La `f` de la firma es el recipiente, con un hueco: `Maybe`, `[]`, `IO` o tu `Arbol`.

## Construcción

### 1 · La bolsa de un `Maybe`

:::{tip} Predice
`fmap (* 2)` dobla lo que hay dentro. ¿Qué da con `Nothing`: un error, `Just 0` u otra cosa?
:::

```haskell
main :: IO ()
main = do
  print (fmap (* 2) (Just 3))
  print (fmap (* 2) Nothing)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-1.json","config":{"etiqueta":"fmap","idea":"fmap mira el recipiente para saber qué ecuación usar. Con un Just, cambia lo de dentro; con un Nothing, no hay nada que cambiar.","titulo":"Doblar lo que hay en la bolsa"}}
```

`Just 6` y `Nothing`. Mira la narración: las dos ecuaciones son de la instancia `Functor Maybe`, que trae la biblioteca. Son estas:

```text
fmap _ Nothing  = Nothing
fmap f (Just x) = Just (f x)
```

Es el `case` del capítulo 12, escrito una sola vez. En la segunda línea, `(* 2)` ni se usa: con una bolsa vacía no hay nada que lavar.

Ya lo habías visto sin nombre. En el ejercicio 8 del capítulo 15, `fmap fst` sacaba el nombre de la pareja que venía dentro de un `Just`: `fmap fst (Just ("la", 2))` es `Just "la"`, y `fmap fst Nothing` es `Nothing`.

Con un `Either`, `fmap` solo toca el `Right`. `fmap (+ 1) (Right 5)` da `Right 6`, y `fmap (+ 1) (Left "sin datos")` da `Left "sin datos"`: el motivo del fallo pasa intacto. Con las listas, `fmap` es `map`. Y con los mapas del capítulo 15 también funciona: `fmap (* 2)` dobla cada valor y deja las claves.

### 2 · El perchero: el árbol del capítulo 13

En el capítulo 13 escribiste `mapArbol`. Ahora puedes escribirlo como instancia, y el árbol pasa a ser un recipiente más:

:::{tip} Predice
`(> 15)` pregunta si un número pasa de 15. ¿Qué tipo tiene `fmap (> 15) socios`: `Arbol Int` u otro?
:::

```haskell
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
  deriving Show

instance Functor Arbol where
  fmap _ Vacio        = Vacio
  fmap f (Nodo i x d) = Nodo (fmap f i) (f x) (fmap f d)

socios :: Arbol Int
socios = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

main :: IO ()
main = print (fmap (> 15) socios)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-2.json","config":{"etiqueta":"instance","idea":"Las ecuaciones son las de mapArbol. Mira la forma del árbol en la pizarra: no cambia en ningún paso. Cambia lo que cuelga de cada nodo.","titulo":"Un perchero de números"}}
```

`Nodo (Nodo Vacio False Vacio) True (Nodo Vacio True Vacio)`. Las mismas ramas, en el mismo sitio, y en cada nodo la respuesta a la pregunta. El tipo ha cambiado: es un `Arbol Bool`. `fmap` puede cambiar lo de dentro por algo de otro tipo, y por eso la firma dice `f a -> f b`.

La instancia es el `mapArbol` del capítulo 13, con otro nombre. Eso es lo que no era casualidad: `map`, `mapArbol` y el `case` del `Maybe` hacen lo mismo, cada uno con su recipiente. `Functor` le pone un solo nombre a las tres cosas.

### 3 · El resguardo: lo que dará una acción

En el capítulo 19, `length getLine` no compilaba: `getLine` no es un texto, sino la orden de leer uno. Pero una acción también es un recipiente: lleva dentro lo que dará cuando se cumpla.

:::{tip} Predice
`fmap length getLine` no ha leído nada todavía. ¿Qué es: un número, o una acción?
:::

```haskell
main :: IO ()
main = do
  n <- fmap length getLine
  print n
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-3.json","entrada":"Ana\n","evaluador":{"deUnaVez":true},"config":{"etiqueta":"fmap con IO","idea":"fmap no cumple la acción: fabrica otra que, al cumplirse, leerá la línea y dará su longitud.","titulo":"Contar lo que se teclee"}}
```

`3`. `fmap length getLine` es una acción nueva, de tipo `IO Int`: «lee una línea y da cuántas letras tiene». En la pizarra, la instancia `Functor IO` es un `do`: cumple la acción, coge lo que dé y lo entrega con la función aplicada.

Fíjate en la memoria: `n` no es un `3`, sino `length "Ana"`, una caja cerrada. `return` no calcula nada; solo entrega. La cuenta se hace cuando `print` la necesita. Es como el resguardo de una prenda que aún no ha llegado: la orden de lavarla ya está dada, y se cumplirá cuando llegue.

Lo mismo sirve para cualquier transformación: `fmap (map toUpper) getLine` lee una línea y la da en mayúsculas.

### 4 · El traje: juntar dos bolsas

Para sumar lo que hay en dos `Maybe`, `fmap` no basta: solo sabe de un recipiente. Hace falta `<*>`, de la clase `Applicative`. Y para escribirlo cómodo, `<$>`, que es `fmap` puesto en medio, como `div` entre acentos graves.

:::{tip} Predice
`(+) <$> Just 3` es una bolsa con algo dentro. ¿Con qué? Y en la segunda línea, ¿qué sale?
:::

```haskell
main :: IO ()
main = do
  print ((+) <$> Just 3 <*> Just 4)
  print ((+) <$> Just 3 <*> Nothing)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-4.json","config":{"etiqueta":"<*>","idea":"Primero, fmap mete el 3 en la suma: queda una función dentro de una bolsa. Después, <*> la aplica a lo que hay en la otra bolsa.","titulo":"Sumar dos bolsas"}}
```

`Just 7` y `Nothing`. La primera línea va en dos tiempos:

1. `(+) <$> Just 3` es `fmap (+) (Just 3)`, y da `Just (3 +)`: una bolsa con una **función** dentro, la que suma 3. Es la aplicación a medias del capítulo 9, hecha dentro de la bolsa.
2. `<*>` saca la función de la primera bolsa y la aplica a lo de la segunda: `Just (3 + 4)`.

Las ecuaciones de `<*>` para `Maybe` son estas:

```text
Just f  <*> m = fmap f m
Nothing <*> _ = Nothing
```

En la segunda línea del programa, la función sí está, pero la otra bolsa llega vacía: `fmap (3 +) Nothing` es `Nothing`. Falta una pieza, y no hay traje.

La forma `f <$> a <*> b` vale para funciones de cualquier número de datos: con tres, `f <$> a <*> b <*> c`. Y `pure` es lo que mete un valor en el recipiente más sencillo, sin hacer nada más: `Just 5` en un `Maybe`, `[5]` en una lista, `Right 5` en un `Either` y `return 5` en `IO`. Qué recipiente es lo decide el tipo que se espera en ese sitio.

### 5 · Un formulario

`Applicative` brilla al comprobar datos. Un formulario tiene un nombre y una edad, y cada campo se comprueba por su lado. Si todo está bien, se fabrica la ficha; si no, se dice qué falla.

:::{tip} Predice
En la segunda línea fallan los dos campos. ¿Qué error sale: el del nombre, el de la edad o los dos?
:::

```haskell
data Persona = Persona String Int
  deriving Show

nombre :: String -> Either String String
nombre s
  | null s    = Left "falta el nombre"
  | otherwise = Right s

edad :: Int -> Either String Int
edad n
  | n < 0     = Left "edad negativa"
  | otherwise = Right n

main :: IO ()
main = do
  print (Persona <$> nombre "Ana" <*> edad 30)
  print (Persona <$> nombre "" <*> edad (-1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/20-functor-5.json","config":{"etiqueta":"formulario","idea":"Persona es una función de dos datos, y se aplica dentro del Either. En la segunda línea, mira cuándo se calcula edad (-1).","titulo":"Comprobar una ficha"}}
```

`Right (Persona "Ana" 30)`, y después `Left "falta el nombre"`. El constructor `Persona` se usa como una función de dos datos: `Persona <$> nombre "Ana"` da `Right (Persona "Ana")`, una ficha a medio rellenar, y `<*>` le pone la edad.

En la segunda línea, `nombre ""` da un `Left`, y la ecuación `Left e <*> _ = Left e` no mira lo que hay a la derecha. `edad (-1)` **no llega a calcularse**: la pereza del capítulo 16, otra vez. Por eso sale solo el primer error.

`Persona <$> nombre … <*> edad …` se lee casi como `Persona nombre edad`, la línea que escribirías si nada pudiera fallar. Lo único nuevo son los dos operadores, que se encargan de los fallos.

### 6 · Todas las combinaciones

En las listas, `<*>` no empareja: combina cada función con cada dato.

```text
[(+ 1), (* 2)] <*> [10, 20]
```

da `[11,21,20,40]`: primero `(+ 1)` con los dos números, después `(* 2)` con los dos. Una lista se puede ver como varias respuestas posibles a la vez, y `<*>` calcula todas las combinaciones.

::::{div}
:class: afondo
### 7 · Las dos leyes

`fmap` no puede hacer lo que quiera. Toda instancia de `Functor` tiene que cumplir dos **leyes**:

```text
fmap id      = id
fmap (f . g) = fmap f . fmap g
```

La primera dice que, si la función no cambia nada, `fmap` tampoco: la bolsa vuelve como fue. La segunda dice que da igual lavar y luego planchar en dos viajes que hacer las dos cosas en uno. Juntas, dicen que `fmap` **solo** cambia lo de dentro: no reordena, no repite y no se deja nada.

Con lo que viste en el capítulo 10 se pueden demostrar. Para `Maybe` no hace falta inducción: un `Maybe` o es `Nothing` o es `Just x`, y basta con mirar los dos casos.

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/20-functor-1.json","config":{"etiqueta":"primera ley","idea":"Un caso para Nothing y otro para Just x. En los dos, del lado izquierdo se llega a m."}}
```

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/20-functor-2.json","config":{"etiqueta":"segunda ley","idea":"En el caso Just x, la definición de fmap se usa también al revés: para volver a meter g x en su bolsa."}}
```

En el caso `Just x` de la segunda ley, la definición de `fmap` se usa **al revés**: `Just (g x)` se cambia por `fmap g (Just x)`. Una igualdad vale en los dos sentidos.

Como en el capítulo 14, GHC no comprueba las leyes. Una instancia que las rompe compila igual (ejercicio 7). El capítulo 23 las pondrá a prueba con casos al azar.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Doblar lo que hay | `fmap (* 2) (Just 3)` da `Just 6` | No hay `fmap`: `x * 2 if x is not None else None` | `(· * 2) <$> some 3` da `some 6` |
| En una lista | `fmap (* 2) [1, 2, 3]` | `list(map(lambda x: x * 2, [1, 2, 3]))` | `(· * 2) <$> [1, 2, 3]` |
| Con «nada» | `fmap (* 2) Nothing` da `Nothing` | `map(f, None)`: *TypeError* | `(· * 2) <$> none` da `none` |
| Juntar dos | `(+) <$> Just 3 <*> Just 4` da `Just 7` | Un `if` para cada dato | `(· + ·) <$> some 3 <*> some 4` da `some 7` |
| La clase | `class Functor f` | No existe | `class Functor (f : Type u → Type v)` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `map` solo sabe recorrer, y cada recipiente se trata a mano. En Lean, `Functor` y `Applicative` son casi los de Haskell, con los mismos operadores.
:::

## Conexiones

- **Historia.** La palabra viene de las matemáticas. Samuel Eilenberg y Saunders Mac Lane definieron las categorías y los **funtores** en *General theory of natural equivalences* (1945), el artículo que dio origen a la teoría de categorías. Mac Lane contó que había tomado «categoría» de Aristóteles y de Kant, y «funtor» del filósofo Rudolf Carnap. A la programación llegó con las clases de constructores de Mark P. Jones (1993), que permitían clases de recipientes, como `Functor`. Haskell 1.3 las incorporó. `Applicative` es mucho más joven: Conor McBride y Ross Paterson la presentaron en *Applicative programming with effects* (Journal of Functional Programming, 2008), a partir de un patrón que les aparecía una y otra vez. Desde GHC 7.10, de 2015, está en el `Prelude`, y `<$>` también.
- **Matemáticas.** Un funtor lleva cada objeto de un mundo a otro, y cada flecha también, respetando dos cosas: la flecha que no hace nada y la composición de flechas. Son las dos leyes del apartado 7. En Haskell, `Maybe` lleva cada tipo `a` a `Maybe a`, y `fmap` lleva cada función `a -> b` a una función `Maybe a -> Maybe b`.
- **Separar el qué del dónde.** `fmap` permite escribir la transformación una sola vez, sin saber en qué recipiente va a ir: la misma `(* 2)` sirve para un `Maybe`, una lista, un árbol o lo que dará una acción. El recipiente decide cómo se llega a lo de dentro.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"go","ruta":"/capitulos/genericos","texto":"Allí, aplicar[T any] es el mismo aplicar para cualquier tipo de dato, pero siempre sobre un slice. fmap generaliza el otro lado: el recipiente."},
{"libro":"rust","ruta":"/capitulos/option","texto":"El paquete cerrado y el ?: en cuanto un Result trae un Err, el ? sale con él. Es el mismo corte que el <*> de Either en el primer Left."},
{"libro":"julia","ruta":"/capitulos/vectores","texto":"El punto se lee «a cada elemento»: sqrt.(notas) aplica la función a cada casilla y devuelve un vector del mismo tamaño."}
]}
```

## La grieta

Con `<*>`, cada bolsa se prepara por su lado: la edad no puede depender del nombre. Pero en el capítulo 12, `telefonoDe` buscaba un apodo y, **con lo que encontraba**, buscaba un teléfono. El segundo paso necesitaba el resultado del primero.

Con `fmap` sale algo raro:

```text
fmap (\nombre -> lookup nombre agenda) (lookup apodo apodos)
```

tiene tipo `Maybe (Maybe String)`: una bolsa dentro de otra bolsa, que habría que abrir dos veces. ¿Cómo se encadenan pasos que pueden fallar, cuando cada uno usa lo que dio el anterior?

## Ejercicios

1. **El motivo pasa intacto.** ¿Qué dan `fmap (+ 1) (Right 5)` y `fmap (+ 1) (Left "sin datos")`? ¿Por qué no se suma nada en el segundo?

2. **Sin `case`.** Esta función del estilo del capítulo 12 dobla lo que haya. Escríbela en una línea, con `fmap`.

   ```text
   doblaSiHay :: Maybe Int -> Maybe Int
   doblaSiHay m = case m of
     Nothing -> Nothing
     Just x  -> Just (x * 2)
   ```

3. **Una bolsa que no se ve.** ¿Por qué no compila `main = print ((+) <$> Just 3)`? Arréglalo para que escriba `Just 7`.

4. **Gritar lo que llega.** Escribe un programa que lea una línea y la escriba en mayúsculas, con `fmap` y sin dar nombre a la línea original.

5. **Todas las parejas.** Predice qué da `(,) <$> "ab" <*> [1, 2]`. ¿Cuántos elementos tiene?

6. **Un campo más.** Añade al formulario del apartado 5 un correo, que debe llevar una `@`: `correo :: String -> Either String String`. Con `Ficha <$> nombre "Ana" <*> edad 30 <*> correo "ana.es"`, ¿qué sale?

::::{div}
:class: afondo
7. **Una instancia tramposa.** ¿Compila esto? ¿Qué ley rompe? Pruébalo con `fmap id (Par 1 2)`.

   ```text
   data Par a = Par a a
     deriving Show

   instance Functor Par where
     fmap f (Par x y) = Par (f y) (f x)
   ```

8. **Una función también es un recipiente.** `fmap (+ 1) (* 2)` es una función. ¿Qué da con `5`? ¿Con qué operación del capítulo 9 coincide `fmap` cuando el recipiente es una función?
::::

## Solucionario

1. `Right 6` y `Left "sin datos"`. Para `Either e`, el recipiente es el `Right`: el `Left` lleva el motivo de un fallo, y `fmap f (Left e) = Left e` lo deja pasar sin tocarlo. No hay ningún número al que sumarle uno.

2. `doblaSiHay = fmap (* 2)`. Ni siquiera hace falta nombrar `m`: es la aplicación a medias del capítulo 9. Con `Just 4` da `Just 8`, y con `Nothing`, `Nothing`.

3. `(+) <$> Just 3` es `Just (3 +)`, una bolsa con una función dentro, y las funciones no se pueden escribir. GHC lo dice: *No instance for ‘Show (a0 -> a0)’* (error GHC-39999), y añade que quizá falte un dato. Con `print ((+) <$> Just 3 <*> Just 4)`, escribe `Just 7`.

4. Con `fmap` sobre la acción:

   ```text
   import Data.Char (toUpper)

   main :: IO ()
   main = do
     linea <- fmap (map toUpper) getLine
     putStrLn linea
   ```

   Con `hola`, escribe `HOLA`. También vale `fmap (map toUpper) getLine >>= putStrLn`, pero `>>=` es del capítulo 21.

5. `[('a',1),('a',2),('b',1),('b',2)]`: cuatro parejas, cada letra con cada número. Un texto es una lista de letras, y `<*>` en las listas da todas las combinaciones.

6. Con un tipo de tres campos y otra comprobación:

   ```text
   data Ficha = Ficha String Int String
     deriving Show

   correo :: String -> Either String String
   correo s
     | '@' `elem` s = Right s
     | otherwise    = Left "correo sin @"
   ```

   Sale `Left "correo sin @"`: el nombre y la edad pasan, y el correo falla. Con `"ana@mail.es"` saldría `Right (Ficha "Ana" 30 "ana@mail.es")`.

::::{div}
:class: afondo
7. Compila sin ningún aviso, y rompe la primera ley: `fmap id (Par 1 2)` da `Par 2 1`, y `id (Par 1 2)` es `Par 1 2`. `fmap` tiene que cambiar solo lo de dentro, y esta instancia, además, cambia el orden. GHC no lo puede saber: las leyes son una promesa de quien escribe la instancia.

8. `11`: primero `(* 2)` da `10`, y luego `(+ 1)` da `11`. Cuando el recipiente es una función, «lo de dentro» es lo que dará, y `fmap` le aplica otra función después. Es la composición: `fmap (+ 1) (* 2)` es `(+ 1) . (* 2)`.
::::
