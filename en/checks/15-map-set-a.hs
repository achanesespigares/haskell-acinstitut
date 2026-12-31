import qualified Data.Map as Map
import qualified Data.Map.Strict as MapS
import qualified Data.Set as Set

contacts :: Map.Map String String
contacts = Map.fromList [("Ana", "600 111 222"), ("Luis", "600 333 444")]

count :: [String] -> Map.Map String Int
count []       = Map.empty
count (w : ws) = Map.insertWith (+) w 1 (count ws)

letters :: String -> Map.Map Char Int
letters = foldr (\c m -> Map.insertWith (+) c 1 m) Map.empty

phone :: String -> String
phone n = Map.findWithDefault "unknown" n contacts

distinct :: Ord a => [a] -> [a]
distinct xs = Set.toList (Set.fromList xs)

common :: [String] -> [String] -> [String]
common xs ys = Set.toList (Set.intersection (Set.fromList xs) (Set.fromList ys))

inverse :: Map.Map String String -> Map.Map String String
inverse m = Map.fromList [(tel, name) | (name, tel) <- Map.toList m]

mostCommon :: Map.Map String Int -> Maybe String
mostCommon m = fmap fst (foldr better Nothing (Map.toList m))
  where
    better p Nothing = Just p
    better p (Just q)
      | snd p > snd q = Just p
      | otherwise     = Just q

main :: IO ()
main = do
  print (Map.fromList [("Luis", "600 333 444"), ("Ana", "600 111 222")])
  print (Map.lookup "Ana" contacts, Map.lookup "Eva" contacts)
  let updated = Map.insert "Eva" "600 555 666" contacts
  print (updated, Map.size contacts, Map.size updated)
  print (Map.member "Ana" contacts, Map.delete "Luis" contacts, Map.findWithDefault "?" "Eva" contacts, Map.adjust (++ "!") "Ana" contacts, Map.toList contacts)
  print (count ["the", "cat", "the", "tree"], MapS.fromListWith (+) [(w, 1 :: Int) | w <- ["the", "cat", "the", "tree"]])
  print (Set.fromList "mississippi", Set.intersection (Set.fromList "mississippi") (Set.fromList "missouri"), Set.member 'p' (Set.fromList "missouri"))
  print (letters "data")
  print (phone "Ana", phone "Eva")
  print (Map.member "Luis" (Map.delete "Luis" contacts), Map.member "Luis" contacts)
  print (letters "abracadabra")
  print (distinct [3, 1, 3, 2, 1 :: Int], common ["the", "cat", "tree", "the"] ["tree", "sea", "the"])
  print (Map.fromList [("a", 1 :: Int), ("a", 2)], Map.size (Map.fromList [("a", 1 :: Int), ("a", 2)]))
  print (inverse (Map.fromList [("Ana", "600"), ("Luis", "700"), ("Bea", "600")]))
  print (mostCommon (count ["the", "cat", "the", "tree"]))
