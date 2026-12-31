sumTo :: Int -> Int
sumTo n = n + sumTo (n - 1)
sumTo 0 = 0

main :: IO ()
main = putStrLn "hello"
