module Palabras (palabras, frecuencias, primeras) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))
import qualified Data.Text as T

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: T.Text -> [T.Text]
palabras texto = T.words (T.map limpia texto)

frecuencias :: [T.Text] -> Map.Map T.Text Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]

primeras :: Int -> Map.Map T.Text Int -> [(T.Text, Int)]
primeras k m = take k (sortOn (\(p, n) -> (Down n, p)) (Map.toList m))
