module Words (wordsIn, frequencies) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map

-- letters, in lowercase; everything else, a space
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

frequencies :: [String] -> Map.Map String Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]
