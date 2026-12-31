module Words (wordsIn, frequencies, top) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

-- letters, in lowercase; everything else, a space
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

frequencies :: [String] -> Map.Map String Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]

-- from most to least frequent; if two tie, in alphabetical order
top :: Int -> Map.Map String Int -> [(String, Int)]
top k m = take k (sortOn (\(w, n) -> (Down n, w)) (Map.toList m))
