-- visualizador: {"decide": true}
total :: [Int] -> Int
total []       = 0
total (x : xs) = x + total xs

main :: IO ()
main = print (total [12, 7, 30, 5])
