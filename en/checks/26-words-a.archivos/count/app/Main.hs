module Main (main) where

import qualified Data.Map.Strict as Map
import Text.Printf (printf)
import Words (frequencies, wordsIn, top)

main :: IO ()
main = do
  text <- readFile "quijote.txt"
  let ws = wordsIn text
      m  = frequencies ws
  printf "%d words, %d different\n" (length ws) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n w) (top 10 m)
