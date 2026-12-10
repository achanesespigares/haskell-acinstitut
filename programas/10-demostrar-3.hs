doble :: Int -> Int
doble x = 2 * x

main :: IO ()
main = print (take 2 (map doble (map (+ 1) [1 ..])), take 2 (map (doble . (+ 1)) [1 ..]))
