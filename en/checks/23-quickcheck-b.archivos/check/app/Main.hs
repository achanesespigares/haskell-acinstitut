import Test.QuickCheck

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

prop_twice :: [Int] -> Bool
prop_twice xs = rev (rev xs) == xs

main :: IO ()
main = quickCheck prop_twice
