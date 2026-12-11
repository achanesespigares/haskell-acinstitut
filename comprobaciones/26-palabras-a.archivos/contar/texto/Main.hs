module Main (main) where

import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Text.Printf (printf)
import Palabras (frecuencias, palabras, primeras)

main :: IO ()
main = do
  texto <- T.readFile "quijote.txt"
  let m = frecuencias (palabras texto)
  printf "%d palabras, %d distintas\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n (T.unpack p)) (primeras 10 m)
