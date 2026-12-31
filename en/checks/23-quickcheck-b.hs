-- The two ways to install QuickCheck in the note in chapter 23 (in the commands).
-- This program only confirms that the property of section 1 passes.
import Test.QuickCheck

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

prop_twice :: [Int] -> Bool
prop_twice xs = rev (rev xs) == xs

main :: IO ()
main = do
  r <- quickCheckWithResult stdArgs { chatty = False } prop_twice
  print (isSuccess r)
