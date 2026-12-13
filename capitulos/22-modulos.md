---
title: "Módulos y Cabal"
subtitle: La máquina de café
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En la oficina hay una máquina de café. Por fuera tiene un panel con cuatro botones: solo, cortado, con leche y agua caliente. Por dentro tiene una caldera, una bomba, tubos y un molinillo que nadie ve.

Que no se vea es una ventaja. El técnico puede cambiar la bomba un martes, y el miércoles el botón del cortado sigue dando un cortado. Nadie tiene que aprender nada nuevo. Y el café no lo fabrica la máquina: llega en sacos de un proveedor, con una etiqueta que dice qué café es y de qué lote.

## La pregunta

Los programas de este libro caben en un archivo. Uno de verdad, como el contador de palabras del capítulo 26, tiene partes que conviene separar: limpiar el texto, partirlo en palabras, contarlas, escribir el resultado. Y usa piezas que escribió otra persona, como `Data.Map`.

¿Cómo se parte un programa de Haskell en archivos? ¿Cómo se decide qué se ve desde fuera? ¿Y cómo se usan las bibliotecas que no vienen con GHC?

## La idea

:::{important} Un módulo es un archivo con un panel
Cada archivo de Haskell es un **módulo**. Empieza diciendo cómo se llama y qué deja ver:

`module Palabras (palabras, frecuencias) where`

La lista entre paréntesis es el panel de botones: lo que otros módulos pueden usar. Todo lo demás se queda dentro. Otro módulo lo usa con `import Palabras`.

Un **paquete** es un conjunto de módulos con una ficha, el archivo `.cabal`: cómo se llama, qué versión es y de qué otros paquetes depende. **Cabal** es la herramienta que lee esa ficha, trae los paquetes de **Hackage**, el almacén de paquetes de Haskell, y lo compila todo.
:::

Desde el capítulo 1 has usado módulos sin escribirlos. Cada programa era el módulo `Main`, y `import qualified Data.Map as Map`, en el 15, traía otro. Lo nuevo es escribir los tuyos.

## Construcción

En este capítulo los programas tienen varios archivos, así que no hay pizarra: los visualizadores trabajan con un solo archivo. En su lugar, cada bloque de terminal es lo que escribió GHC 9.14.2 al compilarlo y ejecutarlo de verdad.

### 1 · Dos archivos

Las funciones que cuentan palabras van a su propio archivo, `Palabras.hs`:

```text
module Palabras (palabras, frecuencias) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map

-- las letras, en minúscula; todo lo demás, un espacio
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

frecuencias :: [String] -> Map.Map String Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]
```

Y `Main.hs` solo habla con el mundo, como pedía el capítulo 19:

```text
module Main (main) where

import qualified Data.Map.Strict as Map
import Palabras (frecuencias, palabras)

main :: IO ()
main = do
  texto <- getContents
  print (Map.toList (frecuencias (palabras texto)))
```

:::{tip} Predice
Solo le pides a GHC que compile `Main.hs`. ¿Encontrará `Palabras.hs`? ¿Cuántos archivos compila?
:::

```text
$ ghc Main.hs
[1 of 3] Compiling Palabras         ( Palabras.hs, Palabras.o )
[2 of 3] Compiling Main             ( Main.hs, Main.o )
[3 of 3] Linking Main
$ echo "La casa, la luz. ¡LA CASA!" | ./Main
[("casa",2),("la",3),("luz",1)]
```

GHC lee los `import` de `Main.hs`, ve que hace falta `Palabras` y busca el archivo `Palabras.hs` en la misma carpeta. Compila primero el que no depende de nadie, después `Main`, y al final lo junta todo en un programa (el tercer paso, *Linking*). `getContents` da toda la entrada como un solo texto, que se va leyendo a medida que hace falta, como el de `interact` en el capítulo 19.

### 2 · Lo que no está en el panel

`limpia` no está en la lista de `module Palabras (…)`. Desde `Main`, no existe:

```text
Main.hs:6:22: error: [GHC-88464]
    Variable not in scope: limpia :: Char -> Char
```

No es un descuido: es lo que permite cambiar la bomba de la máquina. Si mañana `limpia` también tiene que quitar los acentos, se cambia en `Palabras.hs`, y `Main` no se entera. Mientras `palabras` y `frecuencias` sigan haciendo lo mismo, ningún otro módulo tiene que cambiar.

:::{tip} Predice
Ahora cambias algo en `Main.hs` y vuelves a compilar. ¿Vuelve a compilar `Palabras.hs`?
:::

```text
$ ghc Main.hs
[2 of 3] Compiling Main             ( Main.hs, Main.o ) [Source file changed]
[3 of 3] Linking Main [Objects changed]
```

No. GHC guarda lo que compiló (los `.o` y los `.hi`) y solo vuelve a compilar lo que ha cambiado. Y se fija en el contenido, no en la fecha: si guardas `Main.hs` sin cambiar nada, no compila nada. En un programa de cien módulos, eso es la diferencia entre esperar un segundo y esperar un minuto.

### 3 · Importar con cuidado

`import Palabras` a secas trae todo lo del panel. Hay otras tres formas, y las tres ya han salido en el libro:

| Se escribe | Trae | Se usa |
|---|---|---|
| `import Data.Char (isAlpha, toLower)` | Solo esos dos nombres | `toLower c` |
| `import qualified Data.Map.Strict as Map` | Todo, pero con prefijo | `Map.fromListWith` |
| `import Data.List hiding (insert)` | Todo menos `insert` | `sort xs` |

¿Por qué no traerlo todo siempre? Porque los nombres chocan. `Data.Map` tiene su propio `filter`, para mapas, y el `Prelude` el de las listas:

:::{tip} Predice
Este programa importa `Data.Map` sin prefijo y usa `filter` con una lista. ¿Qué `filter` elige GHC?
:::

```text
import Data.Map

main :: IO ()
main = print (filter even [1, 2, 3, 4])
```

```text
Main.hs:4:15: error: [GHC-87543]
    Ambiguous occurrence ‘filter’.
    It could refer to
       either ‘Prelude.filter’,
              imported from ‘Prelude’ at Main.hs:1:1
              (and originally defined in ‘GHC.Internal.List’),
           or ‘Data.Map.filter’,
              imported from ‘Data.Map’ at Main.hs:1:1-15
              (and originally defined in ‘Data.Map.Internal’).
```

Ninguno: GHC no adivina, y lo dice. Por eso `Data.Map` se importa casi siempre con `qualified`: `Map.filter` y `filter` no se pueden confundir.

### 4 · El nombre y la carpeta

El nombre del módulo dice dónde está el archivo. `Palabras` va en `Palabras.hs`. Un nombre con puntos, como `Texto.Palabras`, va en una carpeta: `Texto/Palabras.hs`. Es lo que pasa con `Data.Map.Strict`: un módulo `Strict` dentro de `Map` dentro de `Data`.

```text
$ ghc Main.hs
[1 of 3] Compiling Texto.Palabras   ( Texto/Palabras.hs, Texto/Palabras.o )
[2 of 3] Compiling Main             ( Main.hs, Main.o )
[3 of 3] Linking Main
```

Si el archivo y el nombre no coinciden, GHC se niega. Un archivo `Texto.hs` que empieza por `module Palabras`:

```text
Texto.hs:1:8: error: [GHC-28623]
    File name does not match module name:
    Saw     : ‘Palabras’
    Expected: ‘Texto’
```

### 5 · Un paquete con Cabal

`Data.Char` y `Data.Map` vienen con GHC, en los paquetes `base` y `containers`. Para el resto está Hackage, y para usarlo hace falta Cabal. Un proyecto nuevo se crea con:

```text
$ cabal init contar --non-interactive
```

que deja una carpeta `contar` con `app/Main.hs`, un `CHANGELOG.md`, un `README.md` y la ficha `contar.cabal`. La ficha que escribe `cabal init` trae más de lo que hace falta aquí: la licencia, el autor, los avisos del compilador. Con lo justo, y con los dos módulos del apartado 1 en la carpeta `app`, queda así:

```text
cabal-version:      3.18
name:               contar
version:            0.1.0.0

executable contar
    main-is:          Main.hs
    other-modules:    Palabras
    build-depends:    base ^>=4.22, containers ^>=0.8
    hs-source-dirs:   app
    default-language: GHC2021
```

Línea a línea: el programa se llama `contar`; su `main` está en `Main.hs`; también usa el módulo `Palabras`; los archivos están en la carpeta `app`; y necesita dos paquetes. Con eso, `cabal build` lo compila:

```text
$ cabal build
Resolving dependencies...
Build profile: -w ghc-9.14.2 -O1
In order, the following will be built (use -v for more details):
 - contar-0.1.0.0 (exe:contar) (first run)
Configuring executable 'contar' for contar-0.1.0.0...
Preprocessing executable 'contar' for contar-0.1.0.0...
Building executable 'contar' for contar-0.1.0.0...
[1 of 2] Compiling Palabras         ( app/Palabras.hs, … )
[2 of 2] Compiling Main             ( app/Main.hs, … )
[3 of 3] Linking …
```

Primero decide qué paquetes usar (*Resolving dependencies*) y después compila los dos módulos, como hacía `ghc` en el apartado 1. `cabal run contar` lo pone en marcha, y antes lo vuelve a compilar si algo ha cambiado:

```text
$ echo "La casa, la luz. ¡LA CASA!" | cabal run contar
[("casa",2),("la",3),("luz",1)]
```

Si en la ficha falta `other-modules`, compila igual, pero GHC avisa de que hay un módulo que la ficha no nombra:

```text
<no location info>: warning: [GHC-32850] [-Wmissing-home-modules]
    These modules are needed for compilation but not listed in your .cabal file's other-modules for ‘contar-0.1.0.0-inplace-contar’ :
        Palabras
```

`^>=0.8` se lee «la 0.8 o cualquier versión que no la rompa»: desde la 0.8 hasta antes de la 0.9. Es la regla de versiones de Haskell: si cambia uno de los dos primeros números, algo puede haberse roto; si cambia uno de los siguientes, no debería romperse nada. GHC 9.14.2 trae `base` 4.22.1.0 y `containers` 0.8.1, que caben en esos márgenes, así que Cabal no tiene que traer nada. Si la ficha pidiera `containers ^>=0.7`, que no es la que trae GHC, Cabal la bajaría de Hackage y la compilaría antes que el programa:

```text
$ cabal build
Resolving dependencies...
Build profile: -w ghc-9.14.2 -O1
In order, the following will be built (use -v for more details):
 - containers-0.7 (lib) (requires download & build)
 - contar-0.1.0.0 (exe:contar) (configuration changed)
Downloading  containers-0.7
Downloaded   containers-0.7
Starting     containers-0.7 (lib)
Building     containers-0.7 (lib)
Installing   containers-0.7 (lib)
Completed    containers-0.7 (lib)
…
```

:::{note} Lo que se ha comprobado aquí
Las órdenes de este apartado se han ejecutado con Cabal 3.18.2.0 y GHC 9.14.2. En la salida de `cabal build`, `…` sustituye las rutas largas de la carpeta `dist-newstyle`, donde Cabal deja lo que compila.
:::

::::{div}
:class: afondo
### 6 · Una frontera para los tipos

El panel también sirve para los tipos. Esta hucha guarda euros, y nunca debería tener un saldo negativo:

```text
module Hucha (Hucha, vacia, mete, saca, cuanto) where

newtype Hucha = Hucha Int

vacia :: Hucha
vacia = Hucha 0

mete :: Int -> Hucha -> Hucha
mete n (Hucha m) = Hucha (m + max 0 n)

saca :: Int -> Hucha -> Maybe Hucha
saca n (Hucha m)
  | n > m     = Nothing
  | otherwise = Just (Hucha (m - n))

cuanto :: Hucha -> Int
cuanto (Hucha m) = m
```

`newtype` es un `data` con un solo constructor y un solo dato: para GHC, una `Hucha` es un `Int` con otro nombre, sin coste al ejecutar, pero los dos tipos no se pueden mezclar. Y el panel dice `Hucha`, el tipo, pero no `Hucha(..)`, que sería el tipo **con** su constructor. Desde fuera se puede tener una hucha, pero no fabricarla a mano:

```text
main :: IO ()
main = do
  let h = mete 20 (mete 30 vacia)
  print (cuanto h)
  print (fmap cuanto (saca 40 h))
  print (fmap cuanto (saca 60 h))
```

escribe `50`, `Just 10` y `Nothing`. Y `cuanto (Hucha (-500))` no compila:

```text
Malo.hs:4:23: error: [GHC-01928]
    • Illegal term-level use of the type constructor ‘Hucha’
```

La única forma de conseguir una hucha es con `vacia`, `mete` y `saca`, y ninguna deja el saldo por debajo de cero. Así que **ninguna hucha** de ningún programa tendrá un saldo negativo. Lo garantiza el módulo, de una vez, en lugar de comprobarlo cada función que la use.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | Haskell | Python | Lean 4 |
|---|---|---|---|
| Un archivo es un módulo | `module Palabras (palabras) where` | `palabras.py`, sin declararlo | `Palabras.lean`, sin declararlo |
| Esconder una función | No ponerla en la lista | `_limpia`, por convención: `from palabras import _limpia` funciona | `private def limpia`: desde otro archivo, *Unknown identifier* |
| Traer solo un nombre | `import Palabras (palabras)` | `from palabras import palabras` | `import Palabras`, y los nombres con `open` |
| Paquetes y almacén | Cabal y Hackage | `pip` y PyPI | Lake |

Comprobado con GHC 9.14.2, Python 3.13 y Lean 4.36. En Python, `__all__` solo decide qué trae `from palabras import *`; quien pida `_limpia` por su nombre la tiene. Haskell y Lean sí cierran la puerta.
:::

## Conexiones

- **Historia.** La idea de que un módulo esconda sus decisiones es de David Parnas, en *On the criteria to be used in decomposing systems into modules* (Communications of the ACM, diciembre de 1972). Su consejo: no partir un programa por pasos, sino por **secretos**. Cada módulo guarda una decisión que puede cambiar, como la `limpia` del apartado 2 o el `Int` de la hucha. Cabal nació de una charla de Isaac Jones en 2003, y su propuesta la firmaron, con él, Simon Peyton Jones, Simon Marlow, Malcolm Wallace y Ross Paterson. La primera versión salió en 2005.
- **Matemáticas.** Un teorema es un panel: para usar el teorema de Pitágoras no hace falta repetir su demostración, solo saber qué dice y cuándo vale. La demostración es lo de dentro, y se puede mejorar sin que cambie ningún libro que lo use. Las leyes de los capítulos 20 y 21 son eso: lo que promete el panel.
- **Versiones.** Los números de versión son una promesa entre quien escribe un paquete y quien lo usa. `^>=0.8` dice qué promesa se acepta. Si alguien la rompe, el programa deja de compilar en lugar de fallar en silencio.

```{anywidget} ../widgets/hilo.mjs
{"hilos":[
{"libro":"rust","ruta":"/capitulos/modulos","texto":"La panadería con su mostrador y su obrador: allí todo es del obrador hasta que se le pone pub. En Haskell, la lista del module hace de pub."},
{"libro":"python","ruta":"/capitulos/modulos","texto":"La caja de herramientas: allí import trae módulos, pip trae paquetes de fuera y requirements.txt hace de ficha del proyecto."},
{"libro":"go","ruta":"/capitulos/compilar","texto":"La receta y el táper: allí la ficha del proyecto se llama go.mod, y la crea go mod init."},
{"libro":"cpp","ruta":"/capitulos/cabeceras","texto":"El libreto de cada departamento: allí #include copia el texto de un archivo en otro, y los módulos de verdad llegaron con C++20."}
]}
```

## La grieta

En el apartado 2, `limpia` se podía cambiar sin que nadie se enterase, siempre que `palabras` siguiera haciendo lo mismo. Pero ¿cómo sabes que sigue haciendo lo mismo? Probar tres frases a mano no basta: lo viste con la fórmula de Euler en el capítulo 10. Y demostrarlo todo es largo.

¿Y si el ordenador probara mil textos al azar, y te avisara del primero que falla?

## Ejercicios

1. **Lo que no se pidió.** `Main` escribe `import Palabras (palabras)` y usa `frecuencias`. ¿Qué dice GHC? ¿Hay que cambiar `Palabras.hs`?

2. **Sin lista.** ¿Qué deja ver `module Palabras where`, sin paréntesis? ¿Por qué es mala idea en este módulo?

3. **Dos `lookup`.** `Data.Map` también tiene un `lookup`. Este programa no compila. Arréglalo de dos formas distintas.

   ```text
   import Data.Map

   telefono :: Maybe String
   telefono = lookup "Ana" [("Ana", "600 111 222")]
   ```

4. **¿Dónde va?** ¿En qué carpeta y con qué nombre de archivo va el módulo `Texto.Limpieza.Acentos`?

5. **Márgenes.** Con `build-depends: containers ^>=0.8`, ¿vale la versión 0.8.1? ¿Y la 0.9? ¿Y la 0.7.2?

6. **Un módulo propio.** Escribe un módulo `Temperatura` que exporte `aFahrenheit :: Double -> Double` y no deje ver nada más, y un `Main` que escriba `aFahrenheit 100`.

::::{div}
:class: afondo
7. **El panel abierto.** Si el panel de la hucha dijera `Hucha(..)`, ¿qué escribiría `print (cuanto (Hucha (-500)))`? ¿Qué se pierde?

8. **El huevo y la gallina.** El módulo `A` importa `B`, y `B` importa `A`. ¿Qué dice GHC? ¿Cómo se arregla?
::::

## Solucionario

1. *Variable not in scope: frecuencias* (GHC-88464). `Palabras.hs` sí la exporta, pero `Main` solo pidió `palabras`. Basta con cambiar la línea del `import`: `import Palabras (frecuencias, palabras)`.

2. Lo deja ver todo, también `limpia`. Entonces otro módulo podría usarla, y cambiarla ya no sería un asunto de `Palabras.hs`: habría que revisar a todos los que la usen. Sin lista, el panel tiene todos los tubos a la vista.

3. Hay dos `lookup` a la vista, el del `Prelude` y el de `Data.Map`. Con prefijo:

   ```text
   import qualified Data.Map as Map
   ```

   O trayendo solo lo que haga falta, por ejemplo el tipo: `import Data.Map (Map)`. En los dos casos, `lookup` vuelve a ser el de las listas, y `telefono` vale `Just "600 111 222"`.

4. En `Texto/Limpieza/Acentos.hs`: cada punto del nombre es una carpeta, y la última parte es el archivo.

5. La 0.8.1, sí: `^>=0.8` acepta desde la 0.8 hasta antes de la 0.9. La 0.9, no: cambia el segundo número, y eso avisa de que algo se ha podido romper. La 0.7.2, tampoco: es anterior.

6. Con dos archivos:

   ```text
   module Temperatura (aFahrenheit) where

   aFahrenheit :: Double -> Double
   aFahrenheit c = c * 9 / 5 + 32
   ```

   ```text
   import Temperatura (aFahrenheit)

   main :: IO ()
   main = print (aFahrenheit 100)
   ```

   `ghc Main.hs` compila los dos, y el programa escribe `212.0`.

::::{div}
:class: afondo
7. Escribiría `-500`. Con el constructor en el panel, cualquiera puede fabricar una hucha con lo que quiera, y la promesa de que el saldo nunca es negativo deja de ser verdad. Ya no la garantiza el módulo: la tendría que comprobar cada función que reciba una hucha.

8. *Module graph contains a cycle* (GHC-92213): GHC no sabe por cuál empezar, porque cada uno necesita al otro compilado. Se arregla sacando lo que comparten a un tercer módulo, `C`, que importan los dos y que no importa a ninguno.
::::
