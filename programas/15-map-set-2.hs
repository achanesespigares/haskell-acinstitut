import qualified Data.Map as Map

agenda :: Map.Map String String
agenda = Map.fromList [("Ana", "600 111 222"), ("Luis", "600 333 444")]

nueva :: Map.Map String String
nueva = Map.insert "Eva" "600 555 666" agenda

main :: IO ()
main = do
  print nueva
  print (Map.size agenda, Map.size nueva)
