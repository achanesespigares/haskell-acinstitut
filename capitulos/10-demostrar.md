---
title: Demostrar con igualdades
subtitle: Las fichas de dominó
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Has puesto en fila mil fichas de dominó, de pie, y quieres estar segura de que caerán todas. Podrías empujar la primera y mirar. Pero ¿y si fueran un millón? ¿Y si la fila no acabara nunca?

Hay una forma de saberlo sin mirarlas una a una. Basta con dos cosas:

- La primera ficha cae.
- Cada ficha, si cae, tira a la siguiente.

Con eso, caen todas. La primera tira a la segunda, la segunda a la tercera, y así hasta la última, por lejos que esté.

## La pregunta

Al final del capítulo anterior quedaron tres formas de escribir lo mismo: `map doble (map (+ 1) tique)`, una lambda y `map (doble . (+ 1)) tique`. Con el tique dan lo mismo, `[26,16,62,12]`. Pero el tique es solo una lista.

¿Se puede estar **seguro** de que dan lo mismo con **todas** las listas y todas las funciones, sin probarlas una a una?

## La idea

Sí: se **demuestra**. Y en Haskell, demostrar se parece mucho a lo que ya hace la pizarra: cambiar una expresión por otra igual, usando las ecuaciones del programa. La diferencia es que, en lugar de números, hay **letras**.

Para las listas, se usa el dominó. Se demuestra que la igualdad vale para la lista vacía, `[]`. Y se demuestra que, si vale para una lista `xs`, también vale para la que tiene un vagón más, `x : xs`. Esto se llama **inducción**.

:::{important} Dos herramientas
**Sustituir**: una expresión se puede cambiar por otra igual en cualquier sitio. **Inducción sobre listas**: el caso `[]`, y el caso `x : xs` suponiendo que ya vale para `xs`.
:::

## Construcción

### 1 · La pizarra, con letras

En el capítulo 9, la pizarra calculaba `(doble . (+ 1)) 5` y daba 12. Haz lo mismo, pero sin decir qué número es: con una `x`.

:::{tip} Predice
¿Qué ecuaciones se usarán, y en qué orden? ¿Hará falta saber cuánto vale `x` en algún momento?
:::

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-demostrar-1.json","config":{"etiqueta":"con letras","idea":"Los mismos pasos que la pizarra del capítulo 9, pero sin saber qué número es x. Al lado de cada renglón, la razón."}}
```

Fíjate en la columna de la derecha: cada renglón dice **por qué** es igual al anterior. Así se escribe una demostración. Y como no se ha usado el valor de `x` en ningún momento, la igualdad vale para cualquier `x`.

Esto funciona porque en Haskell **siempre se puede sustituir**. Es lo que viste en el capítulo 2: un nombre vale siempre lo mismo, y una función con los mismos datos da siempre lo mismo. En un lenguaje en el que una función puede escribir en la pantalla o cambiar una variable, cambiar `doble 5` por `10` puede cambiar lo que hace el programa. Aquí, nunca.

### 2 · Los ejemplos no bastan

¿Y no valdría con probar muchos ejemplos? Un ejemplo famoso, de Leonhard Euler: la fórmula n² + n + 41 da un número primo con n = 0, 1, 2… hasta 39. Cuarenta primos seguidos. Pero con n = 40 da 1681, que es 41 · 41.

Con los programas pasa lo mismo. Alguien podría pensar que girar dos trenes enganchados es lo mismo que girar cada uno y engancharlos. Con `xs = [1]` e `ys = []` funciona. Con `[1, 2]` y `[3]`:

```haskell
alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

main :: IO ()
main = print (alReves ([1, 2] ++ [3]), alReves [1, 2] ++ alReves [3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-demostrar-1.json","config":{"etiqueta":"un contraejemplo","idea":"Mira los dos lados al final. Son los mismos vagones, pero en otro orden.","titulo":"Girar y enganchar, o enganchar y girar","entera":true}}
```

`[3,2,1]` y `[2,1,3]`. Un solo ejemplo que falle basta para saber que algo es **falso**. Pero ningún número de ejemplos que funcionen basta para saber que es **verdad**. Para eso hace falta una demostración.

### 3 · Antes de demostrar, un ejemplo

Antes de demostrar algo con letras, conviene mirar un caso con números, para ver qué ecuaciones se usan. Vas a demostrar que la longitud de dos trenes enganchados es la suma de sus longitudes. Estas son las ecuaciones de `++` y de `length`, como están en la biblioteca:

```text
[] ++ ys       = ys                    -- ecuación 1 de ++
(x : xs) ++ ys = x : (xs ++ ys)        -- ecuación 2 de ++

length []       = 0                    -- ecuación 1 de length
length (_ : xs) = 1 + length xs        -- ecuación 2 de length
```

:::{tip} Predice
En el lado izquierdo, ¿se engancha primero todo el tren y después se cuenta? ¿O se va contando mientras se engancha?
:::

```haskell
main :: IO ()
main = print (length ([1, 2] ++ [3]), length [1, 2] + length [3])
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-demostrar-2.json","config":{"etiqueta":"un ejemplo","idea":"En el lado izquierdo, ++ y length se van turnando: ++ entrega un vagón, length lo cuenta.","titulo":"Tres vagones, de dos maneras","entera":true}}
```

En el lado izquierdo, `++` y `length` se turnan: la ecuación 2 de `++`, la ecuación 2 de `length`, otra vez… Esa misma alternancia es la que vas a ver en la demostración.

### 4 · Inducción: el dominó

Ahora, para cualquier `xs` y cualquier `ys`. Las dos fichas del dominó:

- **El caso `[]`**: la igualdad vale cuando `xs` es la lista vacía.
- **El caso `x : xs`**: si vale para `xs`, vale para `x : xs`. Lo que se supone, que vale para `xs`, se llama **hipótesis de inducción**.

:::{tip} Predice
En el caso `x : xs`, ¿en qué momento se usará la hipótesis?
:::

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-demostrar-2.json","config":{"etiqueta":"inducción","idea":"Dos pizarras. La segunda puede usar la hipótesis, el recuadro verde: ya vale para el resto del tren.","notas":{"8":"Es el único renglón que no sale de una ecuación del programa."}}}
```

La hipótesis no es hacer trampa. Es la segunda ficha del dominó: «si cae una, tira la siguiente». Con el caso `[]` y el caso `x : xs`, la igualdad vale para `[]`, luego para una lista de un vagón, luego para una de dos… para cualquier lista finita.

Fíjate en que la demostración tiene la misma forma que la función: un caso para `[]` y otro para `x : xs`. No es casualidad. `length` y `++` se definen así, **por recursión**, y por eso se demuestran así, **por inducción**. Son la misma idea mirada desde dos lados: el capítulo 5 con las muñecas, y este con las fichas.

### 5 · La promesa del capítulo 7

En el capítulo 7 quedó pendiente una pregunta: `map doble (map (+ 1) tique)` fabrica dos trenes, y `map (doble . (+ 1)) tique` fabrica uno. ¿Dan siempre lo mismo?

```{anywidget} ../widgets/demo-haskell.mjs
{"archivo":"datos/demos/10-demostrar-3.json","config":{"etiqueta":"map y map","idea":"Ahora f y g también son letras: vale para cualquier función, no solo para doble y (+ 1)."}}
```

Ahora sí: para cualquier `f`, cualquier `g` y cualquier lista finita. Y con esto, la grieta del capítulo 9 queda cerrada: las tres formas de escribirlo son iguales, siempre.

### 6 · GHC se fía de ti

Esta igualdad no es solo una curiosidad. Si compilas con `ghc -O`, GHC busca en el programa los sitios donde pone `map f (map g xs)` y los cambia por `map (f . g) xs`, que fabrica un tren en lugar de dos. Lo hace con una **regla de reescritura**, que se escribe así:

```text
{-# RULES
"map/map" forall f g xs. map f (map g xs) = map (f . g) xs
  #-}
```

Es el primer ejemplo de la guía de GHC. Y cualquiera puede escribir sus propias reglas en su programa. Pero GHC **no comprueba** que una regla sea verdad: la usa y ya está. Si alguien escribiera la regla falsa del apartado 2, `alReves (xs ++ ys) = alReves xs ++ alReves ys`, GHC la aplicaría sin protestar, y el programa daría resultados equivocados. Por eso hay que demostrar las reglas antes de escribirlas.

::::{div}
:class: afondo
### 7 · ¿Y las listas sin final?

La inducción llega a todas las listas **finitas**: de `[]` se llega a cualquiera enganchando vagones, uno a uno. Pero a `[1 ..]` no se llega nunca así. ¿Siguen valiendo las igualdades?

Algunas, sí. Con `map` y `map`, los dos lados dan los mismos vagones, aunque la lista no acabe:

```haskell
doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print (take 2 (map doble (map (+ 1) [1 ..])), take 2 (map (doble . (+ 1)) [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/10-demostrar-3.json","config":{"etiqueta":"a fondo","idea":"Los dos lados fabrican los mismos vagones, a la vez que take los pide.","titulo":"La ley, en un tren infinito"}}
```

Otras, no. `alReves (alReves xs) = xs` es verdad para cualquier lista finita: girar dos veces deja el tren como estaba. Pero `take 3 (alReves (alReves [1 ..]))` no escribe nada, nunca: para girar una lista hay que llegar al final, y esta no lo tiene. Con un tope de 500 MB, se quedó sin memoria en menos de cinco segundos, sin haber escrito ni el corchete. El lado derecho, `take 3 [1 ..]`, da `[1,2,3]` al momento.

Por eso las demostraciones de este capítulo dicen «para cualquier lista **finita**». Demostrar cosas sobre listas infinitas también se puede, pero con otras herramientas, que quedan fuera de este libro.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Cambiar una llamada por su resultado | Siempre se puede | Solo si la función no hace nada más | Siempre se puede |
| Quién comprueba una demostración | Tú, en papel | Tú, en papel | Lean, al compilar |
| `map f (map g xs) = map (f . g) xs` | Una regla de GHC, que GHC no comprueba | Python no reescribe los programas | El teorema `List.map_map`, de la biblioteca |
| Lo que se demuestra sobre listas | Las finitas, por inducción | — | Todas: en Lean, una `List` siempre es finita |

Comprobado con GHC 9.14.2 y Lean 4.36. Cada renglón de las demostraciones de este capítulo, y las soluciones de los ejercicios, los ha comprobado Lean, con las mismas ecuaciones escritas en Lean. En Lean, la biblioteca ya trae `List.length_append` y `List.reverse_append`, que son el apartado 4 y el ejercicio 8.
:::

## Conexiones

- **Historia.** La regla `map/map` aparece en el artículo en el que Simon Peyton Jones, Andrew Tolmach y Tony Hoare presentaron las reglas de reescritura de GHC, en 2001: [*Playing by the rules*](https://www.microsoft.com/en-us/research/publication/playing-by-the-rules-rewriting-as-a-practical-optimisation-technique-in-ghc/). Tony Hoare es el mismo que inventó el algoritmo de ordenación *quicksort*.
- **Matemáticas.** La inducción sobre listas es la inducción de los números naturales, con vagones en lugar de unidades: la base es `[]` en lugar de 0, y el paso es «un vagón más» en lugar de «uno más». Y como en matemáticas, una igualdad se puede usar en los dos sentidos: lo has visto en los renglones «al revés».
- **Ingeniería.** Un puente se calcula antes de construirlo, y después se prueba con camiones. Las dos cosas a la vez: el cálculo dice que aguanta cualquier carga hasta un límite, y la prueba encuentra lo que el cálculo no tuvo en cuenta. Con los programas pasa lo mismo: demostrar y probar no compiten. Probar con miles de casos generados al azar lo verás en el capítulo 23.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"lean","ruta":"/capitulos/reescribir","texto":"Cambiar una cosa por otra igual, con rw. Allí cada paso lo comprueba Lean; aquí lo has hecho en papel, y Lean lo ha revisado por detrás."},
{"libro":"python","ruta":"/capitulos/probar-y-depurar","texto":"El puente y los camiones: probar un programa con casos concretos, la otra mitad de estar seguro."},
{"libro":"rust","ruta":"/capitulos/pruebas","texto":"«Haz la prueba», como en las divisiones del colegio: allí, pruebas que se ejecutan cada vez que cambias el programa."}
]}
```

## La grieta

Hasta ahora, todos los datos de este libro han sido números, letras, textos, listas y tuplas. Pero mira este dato:

> Una figura puede ser un círculo, con su radio, o un rectángulo, con su base y su altura.

¿Con qué tipo se escribe? Un `Double` no basta: el rectángulo necesita dos números. Una tupla `(Double, Double)` tampoco: ¿cómo sabría alguien si es un rectángulo, o un círculo con un número de sobra? Hace falta poder **inventar un tipo nuevo**, que diga «o esto, o aquello».

## Ejercicios

Demuestra cada igualdad con una cadena de renglones, y escribe al lado de cada uno su razón. Las que tienen listas, por inducción.

1. **Cuatro veces.** `doble (doble x) = 4 * x`, para cualquier número `x`.

2. **No hacer nada.** `map id xs = xs`. La función `id` deja las cosas como están: `id x = x`.

3. **La misma longitud.** `length (map f xs) = length xs`. ¿Por qué tiene sentido, mirando lo que promete `map` en el capítulo 7?

4. **El doble de la suma.** `sum (map doble xs) = doble (sum xs)`, con `sum [] = 0` y `sum (x : xs) = x + sum xs`. Al final hará falta un poco de álgebra.

5. **Enganchar nada.** `xs ++ [] = xs`. Ojo: la ecuación 1 de `++` dice `[] ++ ys = ys`, con la lista vacía a la **izquierda**. Aquí está a la derecha.

6. **Los paréntesis.** `(xs ++ ys) ++ zs = xs ++ (ys ++ zs)`, por inducción sobre `xs`.

::::{div}
:class: afondo
7. **Girar no cambia la longitud.** `length (alReves xs) = length xs`. Te servirá lo que se demuestra en el apartado 4.

8. **La regla buena.** `alReves (xs ++ ys) = alReves ys ++ alReves xs`. Te harán falta los ejercicios 5 y 6.
::::

## Solucionario

Todas estas demostraciones las ha comprobado Lean, renglón a renglón.

1. Sin inducción, solo con ecuaciones y álgebra:

   ```text
     doble (doble x)
   = 2 * doble x          { ecuación de doble }
   = 2 * (2 * x)          { ecuación de doble }
   = 4 * x                { álgebra }
   ```

2. Caso `[]`: `map id [] = []`, por la ecuación 1 de `map`. Caso `x : xs`, con la hipótesis `map id xs = xs`:

   ```text
     map id (x : xs)
   = id x : map id xs     { ecuación 2 de map }
   = x : map id xs        { ecuación de id }
   = x : xs               { hipótesis de inducción }
   ```

3. Caso `[]`: los dos lados dan 0. Caso `x : xs`, con la hipótesis `length (map f xs) = length xs`:

   ```text
     length (map f (x : xs))
   = length (f x : map f xs)      { ecuación 2 de map }
   = 1 + length (map f xs)        { ecuación 2 de length }
   = 1 + length xs                { hipótesis de inducción }
   = length (x : xs)              { ecuación 2 de length, al revés }
   ```

   Tiene sentido: `map` promete un vagón por cada vagón. Y `length` no mira lo que lleva cada uno.

4. Caso `[]`: `sum (map doble [])` es `sum []`, que es 0; y `doble (sum [])` es `doble 0`, que también es 0. Caso `x : xs`:

   ```text
     sum (map doble (x : xs))
   = sum (doble x : map doble xs)     { ecuación 2 de map }
   = doble x + sum (map doble xs)     { ecuación 2 de sum }
   = doble x + doble (sum xs)         { hipótesis de inducción }
   = 2 * x + 2 * sum xs               { ecuación de doble, dos veces }
   = 2 * (x + sum xs)                 { álgebra: propiedad distributiva }
   = doble (sum (x : xs))             { ecuaciones de doble y de sum, al revés }
   ```

5. Hay que hacerlo por inducción, porque ninguna ecuación habla de `[]` a la derecha. Caso `[]`: `[] ++ []` es `[]`, por la ecuación 1. Caso `x : xs`:

   ```text
     (x : xs) ++ []
   = x : (xs ++ [])        { ecuación 2 de ++ }
   = x : xs                { hipótesis de inducción }
   ```

6. Caso `[]`: los dos lados son `ys ++ zs`, por la ecuación 1 de `++`. Caso `x : xs`:

   ```text
     ((x : xs) ++ ys) ++ zs
   = (x : (xs ++ ys)) ++ zs        { ecuación 2 de ++ }
   = x : ((xs ++ ys) ++ zs)        { ecuación 2 de ++ }
   = x : (xs ++ (ys ++ zs))        { hipótesis de inducción }
   = (x : xs) ++ (ys ++ zs)        { ecuación 2 de ++, al revés }
   ```

   Por eso Haskell deja escribir `xs ++ ys ++ zs` sin paréntesis: da igual dónde vayan.

::::{div}
:class: afondo
7. Caso `[]`: los dos lados son 0. Caso `x : xs`:

   ```text
     length (alReves (x : xs))
   = length (alReves xs ++ [x])             { ecuación 2 de alReves }
   = length (alReves xs) + length [x]       { apartado 4 }
   = length xs + 1                          { hipótesis de inducción, y length [x] = 1 }
   = 1 + length xs                          { álgebra }
   = length (x : xs)                        { ecuación 2 de length, al revés }
   ```

8. Caso `[]`:

   ```text
     alReves ([] ++ ys)
   = alReves ys                     { ecuación 1 de ++ }
   = alReves ys ++ []               { ejercicio 5, al revés }
   = alReves ys ++ alReves []       { ecuación 1 de alReves, al revés }
   ```

   Caso `x : xs`:

   ```text
     alReves ((x : xs) ++ ys)
   = alReves (x : (xs ++ ys))                   { ecuación 2 de ++ }
   = alReves (xs ++ ys) ++ [x]                  { ecuación 2 de alReves }
   = (alReves ys ++ alReves xs) ++ [x]          { hipótesis de inducción }
   = alReves ys ++ (alReves xs ++ [x])          { ejercicio 6 }
   = alReves ys ++ alReves (x : xs)             { ecuación 2 de alReves, al revés }
   ```

   El primero sale el último: es lo que vio la traza del apartado 2.
::::
