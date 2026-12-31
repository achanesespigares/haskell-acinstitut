module Main (main) where

import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Text.Printf (printf)
import Words (frequencies, wordsIn, top)

main :: IO ()
main = do
  text  <- T.readFile "quijote.txt"
  let m = frequencies (wordsIn text)
  printf "%d words, %d different\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n (T.unpack w)) (top 10 m)
