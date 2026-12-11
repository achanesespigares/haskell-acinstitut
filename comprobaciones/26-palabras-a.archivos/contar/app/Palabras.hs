module Palabras (palabras, frecuencias, primeras) where

import Data.Char (isAlpha, toLower)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

-- las letras, en minúscula; todo lo demás, un espacio
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

frecuencias :: [String] -> Map.Map String Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]

-- de más a menos veces; si empatan, en orden alfabético
primeras :: Int -> Map.Map String Int -> [(String, Int)]
primeras k m = take k (sortOn (\(p, n) -> (Down n, p)) (Map.toList m))
