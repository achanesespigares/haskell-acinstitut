---
title: Mirar y ver · Haskell
subtitle: cómo piensa tu código
---

Un libro para aprender Haskell viendo cómo piensa cada programa: la expresión se transforma delante de ti, igualdad a igualdad, como en una pizarra, y en todo momento se ve **qué está calculado y qué está por calcular**. Es parte de una colección, con los libros de Python, R, Julia, SageMath, Lean 4, MATLAB, SQL, C y Rust, y está hecho con el mismo método. Cada idea parte de una situación cotidiana, se construye con código y se comprueba visualizando la ejecución.

En casi todos los lenguajes, un programa es una lista de órdenes: haz esto, después lo otro, guarda aquí el resultado. En Haskell, un programa es una lista de **igualdades**, como las de un libro de matemáticas. Tú dices qué es cada cosa. Cómo y cuándo calcularla es asunto suyo.

Y lo decide de una forma curiosa: **no calcula nada hasta que alguien lo necesita**. Es un lenguaje **perezoso**. Gracias a eso se puede trabajar con listas que no acaban nunca, y un cálculo imposible no molesta si nadie pregunta por él. La pereza no se ve: pasa dentro de la máquina. En este libro se ve.

Todo el libro usa **GHC 9.14**, el compilador de Haskell. No hace falta haber programado antes.

## Un libro, dos rutas

Como los programas del IB con su nivel medio y su nivel superior, este libro tiene **dos rutas** que conviven en las mismas páginas.

- La **ruta base** es la que sigue todo el mundo: la idea con un ejemplo hecho, el programa visualizado paso a paso y los ejercicios. Sirve para clase y para aprender solo.
- Los apartados **A fondo** llevan una cápsula negra. Cuentan qué hace GHC por dentro y cómo se trabaja con Haskell como profesional. Se pueden saltar sin perder el hilo.

Elige aquí tu ruta. La elección se recuerda en todo el libro, y puedes cambiarla cuando quieras desde cualquier capítulo.

```{anywidget} ./widgets/rutas.mjs
{}
```

## Lo que hay

El libro está completo. Empieza por [Cómo leer este libro](capitulos/00-como-leer.md), y después los capítulos: [GHC y GHCi](capitulos/01-ghci.md), [Nombres que no cambian](capitulos/02-nombres.md), [Tipos y números](capitulos/03-tipos.md), [Decidir: guardas y patrones](capitulos/04-decidir.md), [Repetir sin bucles: la recursión](capitulos/05-recursion.md), [Listas](capitulos/06-listas.md), [Funciones que reciben funciones](capitulos/07-map-filter.md), [Plegar](capitulos/08-plegar.md), [Aplicar a medias y componer](capitulos/09-a-medias.md), [Demostrar con igualdades](capitulos/10-demostrar.md), [`data`: sumas y productos](capitulos/11-data.md), [`Maybe` y `Either`](capitulos/12-maybe-either.md), [Árboles](capitulos/13-arboles.md), [Clases de tipos](capitulos/14-clases.md), [`Map` y `Set`](capitulos/15-map-set.md), [La pereza](capitulos/16-pereza.md), [Listas infinitas](capitulos/17-infinitas.md), [Cuando la pereza sale cara](capitulos/18-cara.md), [Hablar con el mundo: `IO`](capitulos/19-io.md), [`Functor` y `Applicative`](capitulos/20-functor.md), [Mónadas](capitulos/21-monadas.md), [Módulos y Cabal](capitulos/22-modulos.md), [Probar con QuickCheck](capitulos/23-quickcheck.md), [Varias cosas a la vez: STM](capitulos/24-stm.md), [Rendimiento: medir](capitulos/25-medir.md) y los dos proyectos, [Contar palabras](capitulos/26-palabras.md) y [Una máquina de derivar](capitulos/27-derivar.md). Los 27 capítulos, por partes:

Para probar tus propios programas y verlos pensar paso a paso, está el [Laboratorio](capitulos/laboratorio.md).

| Parte | Capítulos |
|---|---|
| I · Primeros pasos | **GHC y GHCi** · **Nombres que no cambian** · **Tipos y números** · **Decidir: guardas y patrones** · **Repetir sin bucles: la recursión** |
| II · Pensar con funciones | **Listas** · **Funciones que reciben funciones: `map` y `filter`** · **Plegar: `foldr` y `foldl`** · **Aplicar a medias y componer** · **Demostrar con igualdades** |
| III · Dar forma a los datos | **`data`: sumas y productos** · **`Maybe` y `Either`** · **Árboles** · **Clases de tipos** · **`Map` y `Set`** |
| IV · La pereza y el mundo | **La pereza** · **Listas infinitas** · **Cuando la pereza sale cara** · **Hablar con el mundo: `IO`** · **`Functor` y `Applicative`** · **Mónadas** |
| V · Trabajar como profesional | **Módulos y Cabal** · **Probar con QuickCheck** · **Varias cosas a la vez: STM** · **Rendimiento: medir** |
| Proyectos | **Contar palabras** · **Una máquina de derivar** |

:::{note} Cómo citar este libro
Chanes Espigares, A. (2026). *Mirar y ver · Haskell · cómo piensa tu código* (versión 0.1.0). AC Institut. [https://doi.org/10.5281/zenodo.25641627](https://zenodo.org/records/25641627)

Esa versión está guardada en Zenodo y no cambia. Para recomendar el libro, usa [https://doi.org/10.5281/zenodo.25641626](https://zenodo.org/records/25641626), que lleva siempre a la última.
:::

:::{note} Licencia
Texto, diagramas y diseño: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es) © Antonio Chanes Espigares. Además, los programas de ejemplo del libro pueden copiarse, modificarse y compartirse libremente para aprender o enseñar.
:::
