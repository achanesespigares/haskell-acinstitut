import qualified Data.Map as Map

agenda :: Map.Map String String
agenda = Map.fromList [("Luis", "600 333 444"), ("Ana", "600 111 222")]

main :: IO ()
main = do
  print (Map.lookup "Ana" agenda)
  print (Map.lookup "Eva" agenda)
