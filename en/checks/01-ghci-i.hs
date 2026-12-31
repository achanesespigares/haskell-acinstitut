first :: Int -> Int -> Int
first a b = a + a

main :: IO ()
main = print (first (1 + 2) (7 `div` 0))
