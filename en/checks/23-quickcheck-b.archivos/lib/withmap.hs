import qualified Data.Map as Map
import Test.QuickCheck

main :: IO ()
main = do
  print (Map.fromList [(1, "one")])
  quickCheck (\xs -> reverse (reverse xs) == (xs :: [Int]))
