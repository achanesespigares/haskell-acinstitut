import qualified Data.Map as Map
import qualified Data.Map.Strict as MapS
import qualified Data.Set as Set

agenda :: Map.Map String String
agenda = Map.fromList [("Ana", "600 111 222"), ("Luis", "600 333 444")]

cuenta :: [String] -> Map.Map String Int
cuenta []       = Map.empty
cuenta (p : ps) = Map.insertWith (+) p 1 (cuenta ps)

letras :: String -> Map.Map Char Int
letras = foldr (\c m -> Map.insertWith (+) c 1 m) Map.empty

telefono :: String -> String
telefono n = Map.findWithDefault "desconocido" n agenda

distintos :: Ord a => [a] -> [a]
distintos xs = Set.toList (Set.fromList xs)

comunes :: [String] -> [String] -> [String]
comunes xs ys = Set.toList (Set.intersection (Set.fromList xs) (Set.fromList ys))

inversa :: Map.Map String String -> Map.Map String String
inversa m = Map.fromList [(tel, nombre) | (nombre, tel) <- Map.toList m]

masRepetida :: Map.Map String Int -> Maybe String
masRepetida m = fmap fst (foldr mejor Nothing (Map.toList m))
  where
    mejor p Nothing = Just p
    mejor p (Just q)
      | snd p > snd q = Just p
      | otherwise     = Just q

main :: IO ()
main = do
  print (Map.fromList [("Luis", "600 333 444"), ("Ana", "600 111 222")])
  print (Map.lookup "Ana" agenda, Map.lookup "Eva" agenda)
  let nueva = Map.insert "Eva" "600 555 666" agenda
  print (nueva, Map.size agenda, Map.size nueva)
  print (Map.member "Ana" agenda, Map.delete "Luis" agenda, Map.findWithDefault "?" "Eva" agenda, Map.adjust (++ "!") "Ana" agenda, Map.toList agenda)
  print (cuenta ["la", "casa", "la", "luz"], MapS.fromListWith (+) [(p, 1 :: Int) | p <- ["la", "casa", "la", "luz"]])
  print (Set.fromList "mississippi", Set.intersection (Set.fromList "mississippi") (Set.fromList "missouri"), Set.member 'p' (Set.fromList "missouri"))
  print (letras "pala")
  print (telefono "Ana", telefono "Eva")
  print (Map.member "Luis" (Map.delete "Luis" agenda), Map.member "Luis" agenda)
  print (letras "abracadabra")
  print (distintos [3, 1, 3, 2, 1 :: Int], comunes ["la", "casa", "luz", "la"] ["luz", "mar", "la"])
  print (Map.fromList [("a", 1 :: Int), ("a", 2)], Map.size (Map.fromList [("a", 1 :: Int), ("a", 2)]))
  print (inversa (Map.fromList [("Ana", "600"), ("Luis", "700"), ("Bea", "600")]))
  print (masRepetida (cuenta ["la", "casa", "la", "luz"]))
