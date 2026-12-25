# Mirar y ver · Haskell · cómo piensa tu código

[![DOI](https://zenodo.org/badge/github/1491335693.svg)](https://doi.org/10.5281/zenodo.25641626)

Libro interactivo para aprender Haskell viendo cómo piensa cada programa: la expresión se transforma igualdad a igualdad, como en una pizarra, y se ve qué está calculado y qué sigue pendiente. De Antonio Chanes Espigares, con la marca AC Institut. Se lee en **https://haskell.antonychanes.com**.

Es parte de la colección «Mirar y ver», con los libros de Python, R, Julia, SageMath, Lean 4, MATLAB, SQL, C y Rust. Hecho con Jupyter Book 2 (MyST).

## Comprobado con GHC

Cada visualizador lleva justo encima su programa, en un bloque ```` ```haskell ````. En cada push, GitHub instala **GHC 9.14.2** (`.github/workflows/haskell.yml`):

1. `herramientas/extraer.py` saca los programas de los capítulos a `programas/`.
2. `herramientas/trazar.py` compila y ejecuta cada programa con GHC. Después lo reescribe paso a paso con `herramientas/evaluador.mjs`, un evaluador perezoso y con cálculos compartidos, y comprueba dos cosas: que escribe lo mismo que GHC y que usa las ecuaciones del programa en el mismo orden que el depurador de GHCi. Si no coincide, se para. Todo queda en `datos/trazas/`.
3. `herramientas/comprobar.py` ejecuta las comprobaciones de cada capítulo (`comprobaciones/*.hs`): cada dato que afirma el texto y no sale en un visualizador.
4. `herramientas/coincide.py` falla si algo no coincide con lo guardado.

## Comprobado con Lean

Las demostraciones (desde el capítulo 10) se escriben en `demostraciones/NN-nombre.json`: cada renglón en Haskell, para el lector, y el mismo renglón en Lean 4, con la táctica que lo justifica. `herramientas/demostrar.py` genera `demostraciones/NN-nombre.lean`, se lo pasa a **Lean 4.36** y, solo si Lean acepta cada igualdad, escribe `datos/demos/`, que enseña `widgets/demo-haskell.mjs`. Las soluciones de los ejercicios van en `demostraciones/NN-ejercicios.lean`. Lean no está en la integración continua; allí, `demostrar.py --huellas` comprueba que lo publicado viene del `.json` que comprobó Lean.

## Trabajar con el libro

Requisitos: Node 18 o superior y, para las trazas, GHC 9.14.2 (en `/opt/ghc-9.14.2/bin`, o donde diga la variable `GHC_BIN`), `libgmp-dev` y Python 3.

```bash
npm ci                                 # instala MyST en la versión fijada
npx myst start                         # vista previa local
python3 herramientas/extraer.py        # programas de los capítulos
python3 herramientas/trazar.py         # trazas
python3 herramientas/comprobar.py      # comprobaciones
python3 herramientas/coincide.py       # ¿coincide con lo guardado?
python3 herramientas/demostrar.py      # demostraciones (necesita Lean 4.36)
```

Los enlaces entre libros («El mismo hilo en otros libros», `widgets/hilo.mjs`) se encienden solos cuando un libro se marca como publicado en `datos/coleccion.json`.

## Cómo citarlo

Chanes Espigares, A. (2026). *Mirar y ver · Haskell · cómo piensa tu código* (versión 0.1.0). AC Institut. <https://doi.org/10.5281/zenodo.25641627>

Ese DOI lleva siempre a la 0.1.0. Para recomendar el libro en general, usa <https://doi.org/10.5281/zenodo.25641626>, que lleva a la última versión.

## Licencia

Texto, diagramas y diseño: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es) © Antonio Chanes Espigares. Además, los programas de ejemplo del libro pueden copiarse, modificarse y compartirse libremente para aprender o enseñar.
