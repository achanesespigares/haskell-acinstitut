module Main (main) where

import qualified Data.Map.Strict as Map
import System.IO
import Text.Printf (printf)
import Palabras (frecuencias, palabras, primeras)

main :: IO ()
main = do
  h <- openFile "quijote.txt" ReadMode
  hSetEncoding h utf8
  texto <- hGetContents h
  let m = frecuencias (palabras texto)
  printf "%d palabras, %d distintas\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n p) (primeras 10 m)
