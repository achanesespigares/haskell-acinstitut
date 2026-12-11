import Data.Char (isAlpha, toLower)
import Data.List (nub, sortBy)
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

cuenta :: String -> [String] -> Int
cuenta w ws = length (filter (== w) ws)

frecuencias :: [String] -> [(String, Int)]
frecuencias ws = [ (w, cuenta w ws) | w <- nub ws ]

masFrecuentes :: [(String, Int)] -> [(String, Int)]
masFrecuentes = take 3 . sortBy (comparing (\(w, n) -> (Down n, w)))

main :: IO ()
main = print (masFrecuentes (frecuencias (palabras texto)))
