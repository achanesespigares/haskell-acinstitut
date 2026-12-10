import qualified Data.Map as Map

letras :: String -> Map.Map Char Int
letras = foldr (\c m -> Map.insertWith (+) c 1 m) Map.empty

main :: IO ()
main = print (letras "pala")
