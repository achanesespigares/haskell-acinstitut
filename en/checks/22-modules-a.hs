-- The imports of section 3 and exercise 3 of chapter 22, fixed both ways.
-- The programs with several files are in 22-modules-a.archivos/ and are compiled with the commands.
import Data.List hiding (insert)
import Data.Map (Map)
import qualified Data.Map as Map

phone :: Maybe String
phone = lookup "Ana" [("Ana", "600 111 222")]

prices :: Map String Int
prices = Map.fromList [("bread", 1), ("wine", 3)]

main :: IO ()
main = do
  print phone
  print (sort [3, 1, 2 :: Int])
  print (Map.lookup "wine" prices)
