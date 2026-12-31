module Main (main) where

import Control.Concurrent
import Control.DeepSeq (force)
import Control.Exception (evaluate)
import Data.Char (isAlpha)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Text.Printf (printf)
import Words (frequencies, wordsIn, top)

-- in half, but without splitting a word: the letters at the cut go to the first half
halves :: T.Text -> (T.Text, T.Text)
halves text = (T.append a rest, b')
  where
    (a, b) = T.splitAt (T.length text `div` 2) text
    (rest, b') = T.span isAlpha b

count :: T.Text -> Map.Map T.Text Int
count t = frequencies (wordsIn t)

main :: IO ()
main = do
  text <- T.readFile "quijote.txt"
  let (a, b) = halves text
  box <- newEmptyMVar
  _ <- forkIO (evaluate (force (count a)) >>= putMVar box)
  mb <- evaluate (force (count b))
  ma <- takeMVar box
  let m = Map.unionWith (+) ma mb
  printf "%d words, %d different\n" (sum (Map.elems m)) (Map.size m)
  mapM_ (\(w, n) -> printf "%7d %s\n" n (T.unpack w)) (top 10 m)
