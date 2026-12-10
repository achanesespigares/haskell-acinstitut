doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print (map (doble . (+ 1)) [12, 7])
