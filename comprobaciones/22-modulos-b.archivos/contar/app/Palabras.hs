module Palabras (palabras, frecuencias) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map

-- las letras, en minúscula; todo lo demás, un espacio
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

frecuencias :: [String] -> Map.Map String Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]
