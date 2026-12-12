---
title: Laboratorio
subtitle: Tu propio Haskell, paso a paso
---

Aquí escribes tus propios programas y los ves pensar, con el mismo visualizador de los capítulos. Hay tres sitios donde ejecutarlos, de más cómodo a más completo. Empieza por el primero.

## 1 · Aquí, paso a paso

Elige un ejemplo del libro o escribe tu programa, y pulsa **Ejecutar y ver paso a paso**. No hace falta instalar nada.

```{anywidget} ../widgets/laboratorio.mjs
{}
```

Al pulsar, pasan dos cosas a la vez:

- Tu programa viaja al [Playground de Haskell](https://play.haskell.org), en play.haskell.org, donde lo compila y lo ejecuta GHC 9.14.2, el mismo GHC de este libro. De allí vuelven los errores y lo que escribe.
- Aquí, en tu navegador, el evaluador del libro lo reescribe paso a paso, como en los capítulos, y el visualizador lo dibuja con la pizarra y la memoria.

Solo verás el paso a paso si el evaluador escribe **lo mismo que GHC**. Si el programa no compila, recorres los errores de GHC uno a uno, como en los capítulos. Y si el evaluador no sabe seguir tu programa, verás lo que dice GHC y un aviso: el evaluador sabe el Haskell de los capítulos, no todo Haskell.

Si tu programa usa `getLine`, aparece una segunda caja para lo que se teclea, una línea para cada `getLine`. El Playground no tiene teclado: antes de mandar el programa, cada `getLine` se cambia por otra acción que da esas líneas una a una.

:::{note} ¿Cómo sé que el evaluador no se equivoca?
Un evaluador hecho a mano podría equivocarse sin que nadie lo notara. En los capítulos, cada traza se comprueba dos veces: que escribe lo mismo que GHC, y que usa las ecuaciones en el mismo orden que el depurador de GHCi. Además, GHCi le dice el tipo de cada número.

En el laboratorio no hay GHCi: queda la primera comprobación, en cada ejecución. Los tipos, el evaluador los lee del propio programa: de las firmas, como `area :: Figura -> Double`, y de los campos de los `data`. Con eso sabe si un número es `Int`, `Integer` o `Double`, de qué tipo es `maxBound` y de qué mónada es un `do`, sea de `IO`, de `Maybe` o de `Either`.

Se ha probado con los programas de los capítulos: los 118 que compilan escriben lo mismo que GHC, y paso a paso, igual que en su capítulo, uno a uno. Si tu programa no tiene firmas, puede que al evaluador le falte algún tipo. Escríbelas, como en el capítulo 3: le sirven a GHC, a quien lee el programa y también al evaluador.

También se comprueba que los errores que llegan del Playground se dibujan igual que en los capítulos, y que el cambio de `getLine` no cambia lo que escribe el programa. Todo esto se repite cada vez que el libro cambia.
:::

Tu programa viaja a play.haskell.org para compilarlo. No escribas en él nada que no quieras enviar.

## 2 · GHC entero, en el Playground

El evaluador del libro sabe lo de los capítulos. Para todo lo demás está el Playground, con GHC completo y algunas bibliotecas: QuickCheck (capítulo 23) y `Data.Text` (capítulo 26) funcionan allí tal cual.

El botón **Copiar y abrir el Playground** copia tu programa y abre el Playground en otra pestaña: pégalo en lugar del programa que trae. Arriba se elige la versión de GHC: la de este libro es la 9.14.2.

El Playground no tiene teclado. Un programa con `getLine` se para con *hGetLine: end of file*.

## 3 · En tu ordenador

Para trabajar de verdad, con tus archivos y con Cabal (capítulo 22), instala GHC con [GHCup](https://www.haskell.org/ghcup/). En Linux, macOS, FreeBSD y WSL2, en una terminal y sin ser administrador:

```text
curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org | sh
```

En Windows, la orden para PowerShell está en la [página de instalación de GHCup](https://www.haskell.org/ghcup/install/).

GHCup instala la versión de GHC que recomienda, que no tiene por qué ser la del libro. Para tener la misma:

```text
ghcup install ghc 9.14.2
ghcup set ghc 9.14.2
```

`ghcup tui` enseña las versiones instaladas y las que hay, y deja cambiar de una a otra. Después, todo es como en el capítulo 1: `ghci` para probar, y `ghc programa.hs` para crear el programa.
