largest :: [Int] -> Int
largest [x]      = x
largest (x : xs) = max x (largest xs)

main :: IO ()
main = print (head [4, 5], largest [3, 9, 2])
