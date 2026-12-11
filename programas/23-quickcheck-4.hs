import Data.Char (isAlpha, toLower)

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

limpia2 :: Char -> Char
limpia2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

palabras2 :: String -> [String]
palabras2 texto = words (map limpia2 texto)

main :: IO ()
main = print (palabras "ñu", palabras2 "ñu")
