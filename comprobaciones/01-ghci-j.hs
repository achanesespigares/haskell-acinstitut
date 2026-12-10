doble :: Int -> Int
doble x = x + x

main :: IO ()
main = print (doble (doble 3))
