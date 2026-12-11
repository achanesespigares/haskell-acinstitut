module Main (main) where

import qualified Data.Map.Strict as Map
import Text.Printf (printf)
import Palabras (frecuencias, palabras, primeras)

main :: IO ()
main = do
  texto <- readFile "quijote.txt"
  let ps = palabras texto
      m  = frecuencias ps
  printf "%d palabras, %d distintas\n" (length ps) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n p) (primeras 10 m)
