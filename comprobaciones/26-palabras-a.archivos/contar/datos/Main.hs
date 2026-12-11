module Main (main) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Palabras (frecuencias, palabras, primeras)

main :: IO ()
main = do
  texto <- T.readFile "quijote.txt"
  let m = frecuencias (palabras texto)
      veces w = Map.findWithDefault 0 (T.pack w) m
  -- las reglas de la especificación común dan lo mismo que isAlpha y toLower
  let letra c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '\xC0' && c <= '\xFF' && c /= '\xD7' && c /= '\xF7')
      minuscula c
        | c >= 'A' && c <= 'Z' = toEnum (fromEnum c + 32)
        | c >= '\xC0' && c <= '\xDE' && c /= '\xD7' = toEnum (fromEnum c + 32)
        | otherwise = c
  print (T.all (\c -> isAlpha c == letra c) texto, T.all (\c -> toLower c == minuscula c) texto)
  -- ejercicio 1
  print [ (w, veces w) | w <- ["quijote", "sancho", "dulcinea", "rocinante"] ]
  -- ejercicio 2: sin pasar a minúsculas
  let sinMinusculas = frecuencias (T.words (T.map (\c -> if isAlpha c then c else ' ') texto))
  print (Map.size sinMinusculas, Map.lookup (T.pack "que") sinMinusculas, Map.lookup (T.pack "Que") sinMinusculas)
  -- ejercicio 4: las que salen una sola vez
  print (Map.size (Map.filter (== 1) m))
  -- ejercicio 5: las más largas
  let largo = maximum (map T.length (Map.keys m))
  print (largo, filter ((== largo) . T.length) (Map.keys m))
  -- ejercicio 7: cortar en la mitad justa
  let (a, b) = T.splitAt (T.length texto `div` 2) texto
      justo = Map.unionWith (+) (frecuencias (palabras a)) (frecuencias (palabras b))
  print (T.length texto `div` 2, T.takeEnd 4 a, T.take 9 b)
  print (sum (Map.elems justo), Map.size justo)
  print [ (w, Map.lookup (T.pack w) m, Map.lookup (T.pack w) justo) | w <- ["desa", "percebido", "desapercebido"] ]
  -- ejercicio 8: Zipf, del puesto 2 al 1000
  let zipf = [ r * n | (r, (_, n)) <- zip [1 ..] (primeras 1000 m), r >= 2 ]
  print (minimum zipf, maximum zipf)
