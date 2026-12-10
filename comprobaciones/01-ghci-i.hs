primero :: Int -> Int -> Int
primero a b = a + a

main :: IO ()
main = print (primero (1 + 2) (7 `div` 0))
