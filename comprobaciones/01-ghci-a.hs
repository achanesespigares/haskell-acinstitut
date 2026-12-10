doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (doble 3 + 1, doble (3 + 1), max 9 5 + 10, max 9 (5 + 10))
