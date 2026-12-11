doble :: Int -> Int
doble x = 2 * x

primero :: [Int] -> Int
primero (x : _) = x

main :: IO ()
main = print (primero (map doble [1, 2, 3]))
