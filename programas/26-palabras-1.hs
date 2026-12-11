import Data.Char (isAlpha, toLower)
import qualified Data.Map as Map

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

cuenta :: [String] -> Map.Map String Int
cuenta []       = Map.empty
cuenta (p : ps) = Map.insertWith (+) p 1 (cuenta ps)

main :: IO ()
main = print (Map.toList (cuenta (words (map limpia "¡Ya, ya!"))))
