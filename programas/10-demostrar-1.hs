alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

main :: IO ()
main = print (alReves ([1, 2] ++ [3]), alReves [1, 2] ++ alReves [3])
