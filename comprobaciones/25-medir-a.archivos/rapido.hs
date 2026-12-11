import Data.Char (isAlpha, toLower)
import Data.List (sortBy)
import qualified Data.Map.Strict as Map
import Data.Ord (comparing, Down (..))

-- un texto de prueba: 60 000 palabras, sacadas de 1000 distintas
vocabulario :: [String]
vocabulario = [ [a, b, c] | a <- ['a' .. 'j'], b <- ['a' .. 'j'], c <- ['a' .. 'j'] ]

texto :: String
texto = unwords [ vocabulario !! (k * 7919 `mod` (1 + k `mod` 1000)) | k <- [1 .. 60000 :: Int] ]

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras t = words (map limpia t)

frecuencias :: [String] -> [(String, Int)]
frecuencias ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])

masFrecuentes :: [(String, Int)] -> [(String, Int)]
masFrecuentes = take 3 . sortBy (comparing (\(w, n) -> (Down n, w)))

main :: IO ()
main = print (masFrecuentes (frecuencias (palabras texto)))
