---
title: "La pereza"
subtitle: Las cajas de la mudanza
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Llegas a la casa nueva con cuarenta cajas cerradas. Cada una lleva su etiqueta: «cocina», «libros», «ropa de invierno».

La primera noche no las abres todas. Abres la de la cocina cuando hace falta una sartén. La de la ropa de invierno espera hasta noviembre, y alguna se queda cerrada años, hasta la mudanza siguiente.

Una caja abierta se queda abierta: la segunda vez que buscas la sartén, ya no hay que abrir nada. Y a veces, al abrir una caja grande, aparecen dentro otras más pequeñas, también cerradas. Para saber qué hay en la grande basta con abrirla; las de dentro pueden esperar.

## La pregunta

El capítulo anterior terminó con una lista de sitios donde Haskell esperó. Un `1 + 1` que se quedó sin sumar dentro de un mapa. Un `roto` que no paraba nada mientras nadie lo usara. Un `foldl` que llenó cientos de megas de cuentas apuntadas.

¿Quién decide cuándo se calcula algo? ¿Y qué se gana, y qué se pierde, con esperar?

## La idea

:::{important} Cajas cerradas
Una expresión que todavía no se ha calculado es una **caja cerrada**: dentro está la cuenta que habría que hacer. En inglés se llama *thunk*. Haskell abre una caja **cuando alguien la necesita** para seguir, la abre **lo justo** y la abre **una vez**: después, lo que había dentro se queda a la vista.
:::

Eso es la **pereza**. No es un truco que se activa: es la forma normal de calcular en Haskell. Todo lo que has visto en este libro se ha calculado así.

En la memoria del visualizador, una caja cerrada es una casilla **pendiente**, con la cuenta escrita dentro. Cuando se abre, la casilla pasa a tener un valor.

## Construcción

### 1 · Lo que nadie pide

:::{tip} Predice
`roto` es la división entre cero del capítulo 1. Ahora va dentro de una pareja. ¿Se parará el programa?
:::

```haskell
main :: IO ()
main = print (fst (3, roto))

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-1.json","config":{"etiqueta":"nadie la pide","idea":"fst se queda con lo primero de la pareja. Mira la casilla de roto en la memoria.","titulo":"Una caja que nadie abre"}}
```

Escribe `3` y termina. `fst` solo mira la primera mitad de la pareja, y la caja de `roto` no se abre nunca.

En el capítulo 1, `roto` estaba definido y nadie lo usaba. Aquí está **dentro** del cálculo, en medio de una pareja que sí se usa, y tampoco se abre. Estar en el programa no basta: hace falta que alguien lo **necesite**.

### 2 · Por fuera

:::{tip} Predice
Una lista de dos vagones: el primero es `roto`. ¿Puede `length` contarlos?
:::

```haskell
main :: IO ()
main = print (length [roto, 2])

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-2.json","config":{"etiqueta":"por fuera","idea":"length mira cuántos vagones hay. ¿Mira alguna vez lo que lleva cada uno?","titulo":"Contar sin abrir"}}
```

`2`. Para contar vagones no hace falta saber qué llevan. La ecuación `length (_:xs) = 1 + length xs` lo dice con su guion bajo: el vagón se cuenta, pero no se mira.

Saber de un dato **qué forma tiene por fuera**, sin saber lo de dentro, es abrir solo la caja grande: ver si una lista es `[]` o `x : xs`, si un `Maybe` es `Just` o `Nothing`. Es lo mínimo que hace falta para elegir ecuación. Tiene un nombre técnico, largo, que aparece en todos los libros de Haskell: *weak head normal form*, **forma normal débil de cabeza**. Aquí lo diremos más corto: **por fuera**.

GHCi deja mirar las cajas sin abrirlas. La orden `:sprint` enseña un nombre tal como está en la memoria, y escribe `_` donde hay una caja cerrada:

```text
ghci> let xs = map (* 2) [1 .. 5] :: [Int]
ghci> :sprint xs
xs = _
ghci> length xs
5
ghci> :sprint xs
xs = [_,_,_,_,_]
ghci> sum xs
30
ghci> :sprint xs
xs = [2,4,6,8,10]
```

Antes de usarla, `xs` es una sola caja. `length` la abre por fuera: ahora hay cinco vagones, y cada uno sigue cerrado. Solo `sum`, que tiene que sumar los números, abre los cinco.

### 3 · ¿Quién abre las cajas?

:::{tip} Predice
`map doble` tiene tres números para doblar, y `primero` se queda con uno. ¿Cuántas veces se calcula `doble`?
:::

```haskell
doble :: Int -> Int
doble x = 2 * x

primero :: [Int] -> Int
primero (x : _) = x

main :: IO ()
main = print (primero (map doble [1, 2, 3]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-3.json","config":{"etiqueta":"la cadena","idea":"primero necesita saber si la lista tiene un primer vagón. ¿Qué tiene que hacer map para contestar?","titulo":"La cadena de las preguntas"}}
```

Una sola. `doble 2` y `doble 3` ni siquiera llegan a escribirse: `map doble [2, 3]` desaparece sin abrir.

Mira la cadena, de fuera adentro:

1. Para escribir, `print` necesita el número.
2. Para dar el número, `primero` tiene que elegir ecuación: necesita saber si su lista es `x : _`.
3. Para contestar, `map` tiene que mirar si `[1, 2, 3]` está vacía. No lo está: da `doble 1 : map doble [2, 3]`, y se para ahí.
4. `primero` ya puede elegir, y se queda con `doble 1`.
5. `print` sigue necesitando un número: ahora se abre `doble 1`.

En el capítulo 4 viste la mitad del secreto: **los patrones obligan a calcular**. Esta es la otra mitad: a los patrones los pone en marcha alguien de fuera. Al principio de la cadena siempre está `main`. Escribir algo obliga a calcularlo, y esa pregunta baja de función en función hasta la caja que hace falta. Lo que no está en la cadena no se abre.

Abren cajas:

- un **patrón** que tiene que elegir ecuación, y `case`, que es lo mismo escrito de otra forma;
- una **cuenta entre números**: `+` necesita los dos números para sumar;
- **escribir** el resultado, con `print`;
- y `seq`, que se usa justo para eso (apartado 5).

### 4 · Un `if` hecho en casa

En casi todos los lenguajes, `if` no puede ser una función como las demás. Una función calcula todos sus datos antes de empezar, así que un `if` hecho como función calcularía las dos ramas, también la que no sirve.

En Haskell, sí puede:

:::{tip} Predice
`si` es una función normal, con dos ecuaciones. Una de sus ramas es `roto`. ¿Se parará?
:::

```haskell
si :: Bool -> a -> a -> a
si True  a _ = a
si False _ b = b

main :: IO ()
main = print (si (3 > 2) 10 roto)

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-4.json","config":{"etiqueta":"si","idea":"Para elegir ecuación, si necesita su primer dato. ¿Necesita alguna vez el tercero?","titulo":"Un if que es una función"}}
```

`10`. Para elegir ecuación hace falta saber si `3 > 2` es verdad, y eso se calcula. Las ramas se pasan cerradas, y solo se abre la elegida.

`&&` y `||` están escritos así en la biblioteca, como funciones normales: `False && _ = False`. Por eso no miran lo segundo cuando lo primero ya decide. En Python, `and`, `or` e `if` son **palabras especiales** del lenguaje, justo para poder hacer eso; una función propia de Python no podría.

### 5 · Abrir a mano: `seq`

En el capítulo 8, `seq a b` obligaba a calcular `a` antes de dar `b`. Pero ¿cuánto calcula?

:::{tip} Predice
`caja` es un `Just` con `roto` dentro. ¿Se parará `seq caja 5`?
:::

```haskell
caja :: Maybe Int
caja = if 3 > 2 then Just roto else Nothing

main :: IO ()
main = print (seq caja 5)

roto :: Int
roto = 7 `div` 0
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-5.json","config":{"etiqueta":"seq","idea":"seq abre la caja de caja. Mira en la memoria qué queda cerrado dentro.","titulo":"Abrir solo por fuera","notas":{"5":"Calculado por fuera: es un <code>Just</code>. Lo de dentro, <code>roto</code>, sigue cerrado."}}}
```

`5`. `seq` abrió la caja de `caja`: hizo el `if` y vio que es un `Just`. Y ahí paró. `roto`, dentro del `Just`, sigue cerrada.

`seq` calcula **por fuera**, como `length`. Con `seq roto 5`, en cambio, el programa se para con `divide by zero`: lo de fuera de `roto` es la división misma.

Por eso `foldl'` arreglaba la calculadora del capítulo 8, que llevaba un número, pero no arregla una que lleve una pareja: abre la pareja y deja cerradas las cuentas de dentro. Lo verás en el ejercicio 7.

### 6 · Lo que se gana y lo que se pierde

| Se gana | Se pierde |
|---|---|
| No se hace trabajo que nadie usa (apartados 1 y 3). | Cada caja cerrada ocupa memoria mientras espera: los 600 MB del `foldl` del capítulo 8. |
| `si`, `&&` y `||` son funciones normales, que cualquiera puede escribir. | Es más difícil saber **cuándo** pasa cada cosa: el orden de las cuentas no es el orden del texto. |
| Se puede separar quien **produce** los datos de quien **decide cuántos** usa. | Un error salta donde se abre la caja, no donde se escribió la cuenta. |

La primera columna llega a su extremo en el capítulo 17, con listas que no se acaban nunca. La segunda tiene su capítulo, el 18.

::::{div}
:class: afondo
### 7 · Una caja se abre una vez

La tercera regla de la idea dice que una caja se abre **una vez**. Se ve con un nombre que se usa dos veces:

```haskell
doble :: Int -> Int
doble x = 2 * x

xs :: [Int]
xs = map doble [1, 2, 3]

main :: IO ()
main = do
  print (length xs)
  print (sum xs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/16-pereza-6.json","config":{"etiqueta":"a fondo","idea":"Mira la casilla de xs después de length, y después de sum. Es lo mismo que enseñaba :sprint.","titulo":"Abierta una vez, abierta para siempre","notas":{"14":"En la memoria, xs ya tiene sus tres vagones, y los tres siguen cerrados.","16":"map no vuelve a trabajar: la lista ya estaba hecha."}}}
```

`3` y `12`. Después de `length`, la casilla de `xs` tiene tres vagones cerrados. `sum` no vuelve a hacer `map`: los vagones ya están, y solo abre lo que llevan. Al terminar, `xs` es `[2,4,6]`, igual que con `:sprint`.

Esta forma de calcular, con cajas que se abren una vez y se comparten, se llama en inglés *call-by-need*, «llamada por necesidad». Sin la tercera regla sería *call-by-name*: cada vez que se usara `xs`, se volvería a hacer `map`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Los datos de una función | Entran **sin calcular** | Se calculan **antes** de llamarla | Se calculan **antes** de llamarla |
| Un `si` hecho en casa, con una rama rota | `si True 10 roto` da `10` | `si(True, 10, 7 // 0)` da `ZeroDivisionError` | La rama rota se calcula igual |
| `if`, «y», «o» | Funciones normales | Palabras especiales: `if`, `and`, `or` | Especiales: `if`, `&&`, `\|\|` |
| Esperar a propósito | Es lo normal | Los generadores, con `yield` | `Thunk` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Lean, `7 / 0` vale `0` y no hay error, así que la prueba se hizo con una rama que escribe un aviso al calcularse: con la función propia, el aviso sale; con `if`, no.
:::

## Conexiones

- **Historia.** La idea de abrir cada caja una vez y compartirla es de Christopher Wadsworth, en su tesis doctoral de Oxford (1971). En 1976 salieron, casi a la vez, *A lazy evaluator*, de Peter Henderson y James H. Morris, y *CONS should not evaluate its arguments*, de Daniel P. Friedman y David S. Wise: los dos proponían que la función que construye listas no calculara sus datos. El primero resume la pereza en dos reglas: hacer un paso solo cuando haga falta, y no hacer nunca el mismo paso dos veces.
- **Por qué Haskell es perezoso.** A finales de los ochenta había más de una docena de lenguajes funcionales perezosos parecidos, y Haskell nació para juntarlos en uno. El argumento más citado a favor de la pereza es de John Hughes, *Why Functional Programming Matters* (escrito en 1984, publicado en 1989): la pereza sirve de **pegamento** para separar el programa que produce los datos del que decide cuántos hacen falta.
- **Matemáticas.** Si se llama ⊥ («fondo») a una cuenta que no acaba bien, como `roto`, una función es **estricta** cuando con ⊥ da ⊥. `fst` no es estricta en la segunda mitad: `fst (3, ⊥) = 3`. `length` no lo es en los elementos. `+` entre números sí lo es en los dos. Por eso `0 * roto` se para en Haskell, aunque en un papel nadie calcularía lo que va multiplicado por cero.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"python","ruta":"/capitulos/funciones-valores","texto":"Los generadores: al llamarlos no se ejecuta nada, y van entregando los valores de uno en uno, cada vez que se les pide el siguiente."},
{"libro":"rust","ruta":"/capitulos/closures","texto":"El vigilante de la feria y sus iteradores perezosos: si al final solo hacen falta tres, no se trabaja para el resto."},
{"libro":"sql","ruta":"/capitulos/vistas","texto":"Una vista no guarda filas, sino la consulta, y la ejecuta cada vez que alguien la nombra: espera, como aquí, pero no se queda con lo calculado."},
{"libro":"cpp","ruta":"/capitulos/algoritmos","texto":"El apuntador, que susurra la frase siguiente solo cuando hace falta: allí la pereza es cosa de las vistas, y lo demás se calcula en el momento."}
]}
```

## La grieta

En el apartado 3, `map doble` tenía tres números y solo se dobló uno: `primero` decidió cuántos hacían falta. Si quien decide es siempre otro, ¿hace falta que la lista **se acabe**?

¿Puede un programa guardar una lista que no termina nunca, y usar solo el trozo que necesita?

## Ejercicios

1. **Lo segundo.** ¿Qué dan `snd (roto, 4)` y `length [roto, roto, roto]`?

2. **¿Vacía?** ¿Se para `print (null [roto])`? ¿Qué escribe?

3. **Uno, todos.** ¿Qué dan `take 1 (map doble [1, 2, roto])`, `length (map doble [1, 2, roto])` y `sum (map doble [1, 2, roto])`?

4. **Alguna verdad.** Con `cualquiera = foldr (||) False`, ¿qué da `cualquiera [3 > 2, roto == 0]`? ¿Y `cualquiera [roto == 0, 3 > 2]`?

5. **Hasta dónde llega `seq`.** ¿Cuáles de estos se paran: `seq (roto, 1) 5`, `seq [roto] 5`, `seq (roto + 1) 5`?

6. **Mirar sin abrir.** En GHCi, después de `let xs = map (* 2) [1, 2, 3, 4] :: [Int]` y de `head xs`, ¿qué escribe `:sprint xs`?

::::{div}
:class: afondo
7. **La pareja perezosa.** Esta media usa `foldl'`, pero con diez millones de números llega a ocupar cientos de megas. ¿Por qué? Arréglala.

   ```text
   media :: [Double] -> Double
   media xs = s / n
     where
       (s, n) = foldl' paso (0, 0) xs
       paso (s, n) x = (s + x, n + 1)
   ```

8. **¿Cuántas cajas?** `trace`, del módulo `Debug.Trace`, escribe un aviso cuando se abre su caja. Con `doble x = trace "calculo" (2 * x)`, ¿cuántas veces sale `calculo` con `print (doble 5 + doble 5)`? ¿Y con `let y = doble 5` y después `print (y + y)`?
::::

## Solucionario

1. `4` y `3`. `snd` solo mira la segunda mitad, y `length` cuenta vagones sin abrirlos.

2. No se para: escribe `False`. `null` solo necesita saber si la lista es `[]` o tiene un primer vagón, y eso se ve por fuera.

3. `[2]`, `3` y se para. `take 1` solo pide el primer vagón; `length` los cuenta sin abrirlos; `sum` tiene que sumarlos, y al llegar a `doble roto` abre `roto`.

4. `True`, y la segunda se para. `||` es una función normal, `True || _ = True`: si lo primero ya es verdad, no mira lo segundo. Pero si lo primero es `roto == 0`, hay que abrirlo para saber si es verdad.

5. Solo `seq (roto + 1) 5`. Una pareja y una lista ya están hechas por fuera, aunque lleven `roto` dentro. `roto + 1`, por fuera, es una suma, y para hacerla hay que abrir `roto`.

6. `xs = 2 : _`. `head` abrió la caja por fuera (un primer vagón y un resto) y abrió el primer vagón, porque había que escribirlo. El resto de la lista sigue siendo una sola caja cerrada.

::::{div}
:class: afondo
7. `foldl'` abre, en cada vuelta, lo que lleva la calculadora, pero solo **por fuera**: ve que es una pareja y para. Dentro, `s + x` y `n + 1` se van apuntando, cada vez más largos, como en el `foldl` del capítulo 8. Hay que abrir también lo de dentro:

   ```text
   paso (s, n) x = let s' = s + x
                       n' = n + 1
                   in seq s' (seq n' (s', n'))
   ```

   Medido con diez millones de números: la primera versión llega a unos 840 MB; la arreglada, a 44 KB. El capítulo 18 enseña formas más cómodas de decir lo mismo.

8. Dos veces con `doble 5 + doble 5`: son dos cajas distintas, aunque digan lo mismo. Una vez con `y + y`: `y` es una sola caja, que se abre una vez y se usa dos. (Compilado como todos los programas del libro, sin `-O`. Con `-O`, GHC puede darse cuenta de que las dos cuentas son iguales y juntarlas.)
::::
