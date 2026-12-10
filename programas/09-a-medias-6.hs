alReves :: [Int] -> [Int]
alReves = foldl (flip (:)) []

main :: IO ()
main = print (alReves [1, 2, 3])
