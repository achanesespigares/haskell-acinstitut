import Test.QuickCheck

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

prop_dosVeces :: [Int] -> Bool
prop_dosVeces xs = alReves (alReves xs) == xs

main :: IO ()
main = quickCheck prop_dosVeces
