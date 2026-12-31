module Words (wordsIn, frequencies, top) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))
import qualified Data.Text as T

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: T.Text -> [T.Text]
wordsIn text = T.words (T.map clean text)

frequencies :: [T.Text] -> Map.Map T.Text Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]

top :: Int -> Map.Map T.Text Int -> [(T.Text, Int)]
top k m = take k (sortOn (\(w, n) -> (Down n, w)) (Map.toList m))
