import qualified Data.Map as Map

cuenta :: [String] -> Map.Map String Int
cuenta []       = Map.empty
cuenta (p : ps) = Map.insertWith (+) p 1 (cuenta ps)

main :: IO ()
main = print (cuenta ["la", "casa", "la", "luz"])
