module Main (main) where

import qualified Data.Map.Strict as Map
import Words (frequencies, wordsIn)

main :: IO ()
main = do
  text <- getContents
  print (Map.toList (frequencies (wordsIn text)))
  print (length (wordsIn text))
