module Main (main) where

import qualified Data.Map.Strict as Map
import Palabras (frecuencias, palabras)

main :: IO ()
main = do
  texto <- getContents
  print (Map.toList (frecuencias (palabras texto)))
  print (length (palabras texto))
