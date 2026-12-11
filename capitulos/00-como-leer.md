---
title: Cómo leer este libro
---

Cada capítulo sigue el mismo recorrido, el del método genético-constructivo:

1. Un **punto de partida** cotidiano.
2. La **pregunta** que lo generaliza.
3. La **idea** mínima que lo sostiene.
4. La **construcción** con código.
5. Las **conexiones** con otros temas.
6. Una **grieta**: algo que el capítulo deja abierto y que lleva al siguiente.

## Las dos rutas

Lo que no es imprescindible va en apartados marcados **A fondo**, con su cápsula negra y un filete a la izquierda. Si sigues la ruta base, puedes ocultarlos con el interruptor que hay al principio de cada capítulo. Así lo que lees nunca da un salto.

```{anywidget} ../widgets/rutas.mjs
{}
```

:::{div}
:class: afondo
Esto es un apartado «A fondo». Si eliges la ruta base, desaparece de la página.
:::

## Los visualizadores

Debajo de los programas clave hay un visualizador. Así se usa:

- **Paso ▶** avanza un paso; **◀** vuelve atrás; **Reproducir** avanza solo.
- En el **programa**, la flecha marca la línea que se acaba de usar.
- En la **pizarra**, la expresión que se está calculando. En cada paso se cambia un trozo por otro **igual**, y por eso cada renglón empieza con un signo =. El trozo sombreado es el siguiente que va a cambiar; lo verde es lo que acaba de cambiar.
- La **terminal** enseña lo que verás en tu ordenador: la orden que compila el programa, lo que dice el compilador y lo que escribe el programa.
- Una frase cuenta qué ha pasado en cada paso.

Aquí está en marcha. No hace falta que entiendas el programa: es del capítulo 1. Mira qué le pasa a `3 + 4`.

```haskell
doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (doble (3 + 4))
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-como-leer-1.json","config":{"etiqueta":"prueba","idea":"Avanza con el botón Paso y mira la pizarra.","titulo":"El doble de una suma"}}
```

¿Has visto el subrayado de puntos? Dice que esos dos trozos son, en realidad, **el mismo cálculo**. Por eso, cuando uno se calcula, cambian los dos.

### Lo calculado y lo pendiente

Cuando un programa pone nombre a algo, aparece otra caja, la **memoria**. Enseña qué se sabe de cada nombre. Las casillas verdes ya están calculadas. Las de borde discontinuo están **pendientes**: Haskell sabe cómo calcularlas, pero todavía no lo ha hecho, porque nadie se lo ha pedido.

La lista `[10 ..]` empieza en 10, sigue con 11, 12… y no acaba nunca. El programa pide los dos primeros números. Mira cuánto llega a calcularse.

```haskell
main :: IO ()
main = do
  let lista = [10 ..]
  print (take 2 lista)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-como-leer-2.json","config":{"etiqueta":"prueba","idea":"Hay infinitos números, y solo hacen falta dos.","titulo":"Una lista sin final"}}
```

Dos casillas, y ni una más. El resto de la lista se queda pendiente.

### Cuando el programa no compila

El compilador de Haskell es exigente y rechaza muchos programas. Cuando eso pasa, el visualizador cambia: enseña sobre el código dónde ha visto GHC el error.

```haskell
doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (dobel 4)
```

```{anywidget} ../widgets/traza-haskell.mjs
{"archivo":"datos/trazas/00-como-leer-3.json","config":{"etiqueta":"no compila","idea":"Dos letras cambiadas de sitio. GHC no ejecuta nada, pero lo ve y hasta propone el arreglo.","titulo":"Un nombre mal escrito"}}
```

## Probar tu propio código

Para eso está el [Laboratorio](laboratorio.md). Allí escribes tu programa, o empiezas por uno del libro, y lo ves paso a paso con el mismo visualizador de los capítulos, comprobado con GHC de verdad. También explica cómo usar el [Haskell Playground](https://play.haskell.org/), la página oficial para probar Haskell, y cómo instalar Haskell en tu ordenador con [GHCup](https://www.haskell.org/ghcup/).

## Comprobado con el compilador

Todo el código del libro se ha compilado con **GHC 9.14.2** en Linux y se ha ejecutado de verdad. Lo que sale en las terminales, también los errores, es lo que dijo GHC.

La pizarra es distinta, y conviene que sepas de dónde sale. GHC calcula muy deprisa y no cuenta cómo, así que los pasos los da un programa hecho para este libro, que sigue las mismas reglas que GHC. No hay que fiarse de él sin más. Por eso, cada vez que el libro cambia, cada programa se comprueba dos veces: lo que escribe la pizarra tiene que ser lo mismo que escribe GHC, y las ecuaciones del programa tienen que usarse en el mismo orden en que las usa el depurador de GHCi. Si algo no coincide, el programa que los fabrica se detiene y no hay visualizador.

:::{div}
:class: afondo
Un detalle técnico. Las funciones de la biblioteca, como `map` o `head`, salen en la pizarra con la definición del informe oficial de Haskell, que es la más fácil de leer. GHC tiene por dentro versiones más rápidas, que dan el mismo resultado.
:::

## La misma idea en tres lenguajes

En algunos capítulos hay un recuadro con el mismo problema resuelto en Haskell, en Python y en Lean 4. Python es el contraste: allí un programa es una lista de órdenes. Lean va en la otra dirección: lleva las ideas de Haskell todavía más lejos, hasta demostrar teoremas.

## El mismo hilo en otros libros

Este libro es parte de una colección, y muchas ideas pasan de un lenguaje a otro. Al final de cada capítulo, unas fichas te llevan al mismo hilo en otro libro. Las que salen con borde discontinuo son de libros en preparación.
