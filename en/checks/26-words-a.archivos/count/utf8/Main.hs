module Main (main) where

import qualified Data.Map.Strict as Map
import System.IO
import Text.Printf (printf)
import Words (frequencies, wordsIn, top)

main :: IO ()
main = do
  h <- openFile "quijote.txt" ReadMode
  hSetEncoding h utf8
  text  <- hGetContents h
  let m = frequencies (wordsIn text)
  printf "%d words, %d different\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n w) (top 10 m)
