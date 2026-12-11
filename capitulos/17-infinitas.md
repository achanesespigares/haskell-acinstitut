---
title: "Listas infinitas"
subtitle: Los números de la pescadería
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En la pescadería hay una máquina roja con un rollo de papel: «coja su número». Cada cliente que llega tira de la tira y arranca el siguiente: el 41, el 42, el 43…

Nadie imprime por la mañana todos los números del día. La máquina no sabe cuántos clientes vendrán, ni le importa: cada número se fabrica cuando alguien tira. Y el rollo, en la práctica, no se acaba nunca; cuando se gasta, se pone otro y se sigue contando.

Quien decide cuántos números salen no es la máquina. Son los clientes.

## La pregunta

El capítulo anterior terminó con `map doble [1, 2, 3]`: había tres números para doblar, y `primero` decidió que solo hacía falta uno. Si quien decide cuántos datos se usan es siempre otro, ¿hace falta que la lista **se acabe**?

¿Puede un programa guardar una lista que no termina nunca, y usar solo el trozo que necesita?

## La idea

:::{important} Una lista sin final es una lista con la cola cerrada
`[1 ..]` son todos los números desde el 1, sin final. No es un truco: es una lista como las demás, `1 : [2 ..]`, cuyo resto es una **caja cerrada** (capítulo 16). Cada vez que alguien necesita el vagón siguiente, se abre la caja y aparece un vagón nuevo con otra caja cerrada detrás. Mientras nadie quiera llegar al final, no pasa nada.
:::

Por eso una lista infinita no ocupa memoria infinita: en la memoria solo están los vagones que ya se han pedido, y una caja con la cuenta que fabrica el resto.

## Construcción

### 1 · Un rollo que no se acaba

En el capítulo 7, `filter (< 5) [1 ..]` se quedaba colgado: escribía `[1,2,3,4` y seguía buscando para siempre. El problema no era la lista infinita, sino que nadie decía cuántos números hacían falta.

:::{tip} Predice
Ahora `take` dice cuántos. ¿Se quedará colgado?
:::

```haskell
main :: IO ()
main = print (take 3 (filter even [1 ..]))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-1.json","config":{"etiqueta":"take","idea":"take pide un vagón; filter tira del rollo hasta encontrar uno par. Con tres, se acabó.","titulo":"Tres pares de un rollo sin final"}}
```

`[2,4,6]`, y termina. `take` pide un vagón a `filter`; `filter` tira de `[1 ..]` hasta encontrar un par, el 2, y se lo da. Así tres veces. Cuando `take` tiene tres, no pide más, y del rollo no sale ni un número más: el 7 no llega a fabricarse.

### 2 · Quién decide cuánto

Hay dos formas de decir «hasta aquí». `take n` cuenta. `takeWhile` mira: se queda con los vagones **mientras** cumplan una condición, y para en el primero que no la cumple. Es la función `mientras` del ejercicio 8 del capítulo 7.

:::{tip} Predice
Los cuadrados de todos los números, sin final. ¿Hasta qué cuadrado tiene que calcular `takeWhile` para saber que debe parar?
:::

```haskell
cuadrados :: [Int]
cuadrados = map (^ 2) [1 ..]

main :: IO ()
main = print (takeWhile (< 30) cuadrados)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-2.json","config":{"etiqueta":"takeWhile","idea":"Mira la memoria al final: ¿cuántos cuadrados se han calculado, y qué queda en la caja de la cola?","titulo":"Los cuadrados menores que 30"}}
```

`[1,4,9,16,25]`. Pero en la memoria hay **seis** cuadrados: para saber que tenía que parar, `takeWhile` tuvo que mirar el 36. Detrás, la cola sigue cerrada: `map (^ 2) [7 ..]`.

Con `filter (< 30)` en lugar de `takeWhile`, la respuesta sería la misma… y no acabaría nunca. En GHCi se ve `[1,4,9,16,25` y se queda esperando, hasta que pulsas Ctrl+C. `filter` no sabe que los cuadrados van creciendo: para él, después del 36 podría venir un 3.

:::{warning} Lo que no acaba nunca
Con una lista sin final, nunca acaba lo que tiene que llegar al último vagón: `length`, `sum`, `last`, `reverse`, `maximum`, `foldl`. Ni un `filter` que busca algo que ya no va a venir. Lo que sí acaba es lo que se conforma con un trozo: `take`, `takeWhile`, `!!`, `head`, `zip` con una lista corta, `foldr` con una función que para pronto (capítulo 8).
:::

### 3 · Fabricar listas sin final

No hace falta escribir la recursión a mano. La biblioteca trae varias máquinas:

| Se escribe | Da | Cómo es por dentro |
|---|---|---|
| `[1 ..]` | `1, 2, 3, 4…` | contar desde un número |
| `[7, 14 ..]` | `7, 14, 21, 28…` | contar de 7 en 7 |
| `repeat 'a'` | `'a', 'a', 'a'…` | `repeat x = x : repeat x` |
| `cycle [1, 2, 3]` | `1, 2, 3, 1, 2, 3…` | la lista, una vez tras otra |
| `iterate (* 2) 1` | `1, 2, 4, 8, 16…` | `iterate f x = x : iterate f (f x)` |

Y una lista sin final sirve de compañera para otra que sí acaba. Para numerar las letras de una palabra no hace falta saber cuántas tiene:

:::{tip} Predice
`zip` junta dos listas por parejas. Una no tiene final. ¿Cuántas parejas salen?
:::

```haskell
main :: IO ()
main = print (zip [1 ..] "hola")
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-3.json","config":{"etiqueta":"zip","idea":"zip para en cuanto una de las dos se acaba. ¿Cuál se acaba antes?","titulo":"Numerar sin contar"}}
```

`[(1,'h'),(2,'o'),(3,'l'),(4,'a')]`. `zip` para en cuanto **una** de las dos se acaba. Aquí decide la palabra, y del rollo salen justo cuatro números.

### 4 · Producir y elegir

El método de Newton para la raíz cuadrada de `n` empieza con un número cualquiera, `x`, y lo mejora una y otra vez con `(x + n / x) / 2`. Las aproximaciones a la raíz de 2, empezando en 1, son 1, 1,5, 1,4167, 1,41422… y cada una se acerca más.

¿Cuántas veces hay que mejorar? Depende de la precisión que se quiera. Lo normal sería escribir un bucle que mejora y comprueba a la vez. Con una lista sin final, son **dos programas separados**: uno fabrica todas las aproximaciones, sin parar nunca, y otro las mira y decide cuándo basta.

:::{tip} Predice
`iterate` fabrica la lista infinita de aproximaciones. `dentroDe` busca dos seguidas que se diferencien menos de una milésima. ¿Cuántas aproximaciones llegan a calcularse?
:::

```haskell
siguiente :: Double -> Double -> Double
siguiente n x = (x + n / x) / 2

dentroDe :: Double -> [Double] -> Double
dentroDe eps (a : b : resto)
  | abs (a - b) <= eps = b
  | otherwise          = dentroDe eps (b : resto)

main :: IO ()
main = print (dentroDe 0.001 (iterate (siguiente 2) 1))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-4.json","config":{"etiqueta":"Newton","idea":"iterate solo fabrica la aproximación siguiente cuando dentroDe la necesita para comparar.","titulo":"La raíz de 2, aproximación a aproximación"}}
```

`1.4142135623746899`. (En la pizarra, `0.001` sale como `1.0e-3`: así escribe Haskell los números pequeños.) Se calcularon cinco aproximaciones: la cuarta y la quinta se diferencian en dos millonésimas, y ahí paró. La sexta no se fabricó.

Lo importante es la separación. Si mañana quieres otro criterio para parar, no tocas `siguiente` ni `iterate`: escribes otra función como `dentroDe` (ejercicio 6). Y si quieres otro método para acercarte, no tocas `dentroDe`. Es uno de los ejemplos con los que John Hughes defendía la pereza en *Why Functional Programming Matters*: ser perezoso permite **pegar** dos programas que en otro lenguaje tendrían que ir mezclados.

### 5 · Los primos

Una forma de conseguir los primos: el primero de la lista, el 2, es primo. Se quitan sus múltiplos, y lo que queda empieza por un primo, el 3. Se quitan los múltiplos del 3, y así siempre.

:::{tip} Predice
Para dar el 7, ¿por cuántos filtros tiene que pasar?
:::

```haskell
noMultiplo :: Int -> Int -> Bool
noMultiplo p x = x `mod` p /= 0

criba :: [Int] -> [Int]
criba (p : xs) = p : criba (filter (noMultiplo p) xs)

primos :: [Int]
primos = criba [2 ..]

main :: IO ()
main = print (take 4 primos)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-5.json","config":{"etiqueta":"primos","idea":"Cada primo nuevo pone un filtro más delante del rollo. Mira cómo crece la torre.","titulo":"Una torre de filtros"}}
```

`[2,3,5,7]`. Cada primo que sale añade un `filter` a la torre. Al final, cada número que sale del rollo tiene que pasar por todos los filtros de los primos anteriores: el 7 pasa por los del 2, el 3 y el 5.

Es bonito, y en todos los libros de Haskell se llama la «criba de Eratóstenes». No lo es. Melissa O'Neill lo explicó en *The Genuine Sieve of Eratosthenes* (*Journal of Functional Programming*, 2009): la criba de verdad tacha los múltiplos de cada primo contando de *p* en *p*, sin dividir; este programa prueba a dividir cada número por todos los primos anteriores. Es la **división por tentativa**, y es mucho más lenta para números grandes.

::::{div}
:class: afondo
### 6 · Una lista que se lee a sí misma

Los números de Fibonacci: 0, 1, y cada uno es la suma de los dos anteriores. Si pones la lista debajo de sí misma, corrida un sitio, y sumas en columna, sale la misma lista, corrida dos sitios:

```text
         0   1   1   2   3   5   8 …   fibs
         1   1   2   3   5   8  13 …   drop 1 fibs
      +  ─────────────────────────
         1   2   3   5   8  13  21 …   lo que va después del 0 y el 1
```

Eso se puede escribir tal cual:

```haskell
fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

main :: IO ()
main = print (take 6 fibs)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/17-infinitas-6.json","evaluador":{"comparte":true},"config":{"etiqueta":"a fondo","idea":"Los dos datos de zipWith son trozos de la propia fibs. Mira qué pasa en la memoria cuando se calcula 0 + 1.","titulo":"Fibonacci, mordiéndose la cola"}}
```

`[0,1,1,2,3,5]`. `fibs` se usa a sí misma para fabricarse, y funciona porque cada vagón solo necesita los **anteriores**, que ya están hechos. Los dos datos de `zipWith` no son copias: son la propia `fibs`, leída desde dos sitios. Cuando se calcula `0 + 1`, el resultado aparece a la vez en la lista y en lo que `zipWith` va a sumar después.

Y como cada vagón se calcula una vez (capítulo 16), es rápida. En el capítulo 5, `fib 40` hacía más de 300 millones de llamadas. Aquí, `fibs !! 90` hace unas noventa sumas y da `2880067194370816120`, el mismo número que salió en el ejercicio 7 de aquel capítulo.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Todos los números desde el 1 | `[1 ..]` | `count(1)`, de `itertools` | No hay listas sin final: `def desde n := n :: desde (n + 1)` no compila |
| Los tres primeros | `take 3` | `islice(…, 3)` | |
| Mientras se cumpla | `takeWhile` | `takewhile` | |
| Repetir | `repeat`, `cycle`, `iterate` | `repeat`, `cycle` | |
| Usarla dos veces | Da lo mismo: lo hecho se queda | Un generador **se gasta**: la segunda vez sigue por donde iba | |
| Un objeto infinito | Una lista | Un generador | Una función `ℕ → α`, o una `Std.Stream` |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Lean todo tiene que terminar, y una `List` no puede ser infinita: Lean no la acepta porque no puede demostrar que la definición acaba. Las sucesiones infinitas se escriben como funciones de los naturales.
:::

## Conexiones

- **Historia.** La criba de los primos con listas perezosas la popularizó David Turner, el autor de los lenguajes SASL y Miranda, antecesores de Haskell. Según O'Neill, lleva en las introducciones a la programación funcional desde 1975. El método de Newton con `iterate` y un criterio aparte es el apartado 4.1 de *Why Functional Programming Matters* (John Hughes), donde `iterate` se llama `repeat`.
- **Los números de Hamming.** Los números que solo tienen 2, 3 y 5 como factores primos, en orden y sin repetir: 1, 2, 3, 4, 5, 6, 8, 9, 10, 12… Edsger Dijkstra los propuso en *A Discipline of Programming* (1976), en un capítulo titulado «Un ejercicio atribuido a R. W. Hamming». Con listas sin final, se escriben como `fibs`: una lista que se lee a sí misma (ejercicio 7).
- **Matemáticas.** En la pizarra, una sucesión es infinita sin problema: *a*ₙ = 1/(*n* + 1) para todo *n*. Nadie escribe todos sus términos; se da la regla y se calcula el que haga falta. Una lista perezosa es eso mismo: la regla, y los términos que alguien ha pedido.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"python","ruta":"/capitulos/bucles","texto":"La cuenta atrás del despegue y la trampa del bucle infinito: allí, un bucle que no acaba es un error; aquí, una lista que no acaba es un dato."},
{"libro":"lean","ruta":"/capitulos/sucesiones","texto":"1, ½, ⅓, ¼…: allí una sucesión infinita es una función de los naturales, y se demuestra hacia dónde tiende."},
{"libro":"sql","ruta":"/capitulos/with","texto":"WITH RECURSIVE: una consulta que se usa a sí misma, como fibs, y que puede dar vueltas para siempre si los datos tienen un ciclo."}
]}
```

## La grieta

`fibs` y `primos` guardan en la memoria todos los vagones que alguien ha pedido. Con `take 4` no importa. Pero ¿y si un programa pide el primo un millón, o suma cien millones de números de un rollo sin final? Las cajas cerradas también ocupan sitio, como vio el `foldl` del capítulo 8.

¿Cuándo sale cara la pereza, y cómo se sabe dónde se está gastando la memoria?

## Ejercicios

1. **Doblar.** ¿Qué da `take 5 (iterate (* 2) 1)`?

2. **Repetir.** ¿Qué dan `take 7 (cycle [1, 2, 3])` y `take 3 (repeat 'a')`?

3. **Múltiplos de 7.** Escribe los múltiplos de 7 menores que 100 con `[7, 14 ..]`. ¿Por qué no vale `filter (< 100) [7, 14 ..]`?

4. **¿Acaba?** ¿Cuáles de estos terminan, y qué dan? `head (dropWhile (< 1000) (map (^ 2) [1 ..]))`, `length (take 5 [1 ..])`, `take 5 (reverse [1 ..])`.

5. **El viaje de Collatz.** Con `collatz n = if even n then n `div` 2 else 3 * n + 1`, ¿qué da `takeWhile (/= 1) (iterate collatz 6)`? ¿Cuántos pasos hay desde el 27 hasta llegar al 1?

6. **Otro criterio.** La raíz de 0,000001 es 0,001. ¿Qué da `dentroDe 0.001 (iterate (siguiente 0.000001) 1)`? Escribe `relativo`, que pare cuando **la proporción** entre dos aproximaciones seguidas se acerque a 1 (`abs (a / b - 1) <= eps`), sin tocar `siguiente` ni `iterate`.

::::{div}
:class: afondo
7. **Hamming.** Con `mezcla`, que junta dos listas ordenadas sin repetir, completa `hamming = 1 : mezcla (map (* 2) hamming) (mezcla (map (* 3) hamming) (map (* 5) hamming))`. Escribe `mezcla` y calcula los 15 primeros.

8. **Fibonacci, el 90.** ¿Qué da `fibs !! 90`? ¿Por qué tarda tan poco, si el `fib` del capítulo 5 habría necesitado más de nueve trillones de llamadas?
::::

## Solucionario

1. `[1,2,4,8,16]`.

2. `[1,2,3,1,2,3,1]` y `"aaa"`: una lista de letras se escribe como un texto.

3. Con `takeWhile`, que para en el primero que no cumple:

   ```text
   takeWhile (< 100) [7, 14 ..]
   ```

   Da `[7,14,21,28,35,42,49,56,63,70,77,84,91,98]`. `filter (< 100)` daría esos mismos números y después seguiría mirando, para siempre, por si viene otro menor que 100.

4. El primero da `1024`, el primer cuadrado que no es menor que 1000. El segundo da `5`: `length` cuenta un trozo que sí acaba. El tercero no termina: para dar la vuelta a una lista hay que llegar al final.

5. `[6,3,10,5,16,8,4,2]`. Desde el 27 hay 111 pasos, y por el camino sube hasta 9232:

   ```text
   length (takeWhile (/= 1) (iterate collatz 27))
   ```

6. `dentroDe 0.001` da `1.2961915927068783e-3`, casi un 30 % más que la raíz de verdad: con números tan pequeños, una milésima de diferencia es muchísimo. Con la proporción no pasa:

   ```text
   relativo :: Double -> [Double] -> Double
   relativo eps (a : b : resto)
     | abs (a / b - 1) <= eps = b
     | otherwise              = relativo eps (b : resto)
   ```

   `relativo 0.001 (iterate (siguiente 0.000001) 1)` da `1.0000001533016628e-3`. Se ha cambiado el criterio sin tocar el método: es la separación del apartado 4, y el mismo arreglo que propone Hughes.

::::{div}
:class: afondo
7. `mezcla` compara los primeros de cada lista y saca el menor; si son iguales, saca uno y avanza en las dos:

   ```text
   mezcla :: [Integer] -> [Integer] -> [Integer]
   mezcla (x : xs) (y : ys)
     | x < y     = x : mezcla xs (y : ys)
     | x > y     = y : mezcla (x : xs) ys
     | otherwise = x : mezcla xs ys
   ```

   `take 15 hamming` da `[1,2,3,4,5,6,8,9,10,12,15,16,18,20,24]`. `mezcla` no necesita el caso de la lista vacía: aquí ninguna se acaba.

8. `2880067194370816120`. Cada vagón de `fibs` se calcula una vez y se queda en la memoria, así que el vagón 90 cuesta una suma más que el 89. El `fib` del capítulo 5 volvía a calcular cada número desde cero en cada rama.
::::
