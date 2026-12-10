doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print ((doble . (+ 1)) 5)
