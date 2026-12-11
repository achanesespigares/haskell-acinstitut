module Main (main) where

import Control.Concurrent
import Control.DeepSeq (force)
import Control.Exception (evaluate)
import Data.Char (isAlpha)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Text.Printf (printf)
import Palabras (frecuencias, palabras, primeras)

-- por la mitad, pero sin partir una palabra: las letras del corte pasan a la primera mitad
mitades :: T.Text -> (T.Text, T.Text)
mitades texto = (T.append a resto, b')
  where
    (a, b) = T.splitAt (T.length texto `div` 2) texto
    (resto, b') = T.span isAlpha b

cuenta :: T.Text -> Map.Map T.Text Int
cuenta t = frecuencias (palabras t)

main :: IO ()
main = do
  texto <- T.readFile "quijote.txt"
  let (a, b) = mitades texto
  caja <- newEmptyMVar
  _ <- forkIO (evaluate (force (cuenta a)) >>= putMVar caja)
  mb <- evaluate (force (cuenta b))
  ma <- takeMVar caja
  let m = Map.unionWith (+) ma mb
  printf "%d palabras, %d distintas\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(p, n) -> printf "%7d %s\n" n (T.unpack p)) (primeras 10 m)
