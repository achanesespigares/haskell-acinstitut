maximo :: [Int] -> Int
maximo [x]      = x
maximo (x : xs) = max x (maximo xs)

main :: IO ()
main = print (head [4, 5], maximo [3, 9, 2])
