alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

main :: IO ()
main = print (alReves ([0] ++ [1]), alReves [0] ++ alReves [1])
