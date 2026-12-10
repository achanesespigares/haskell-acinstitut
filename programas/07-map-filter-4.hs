-- visualizador: {"decide": true}
quedan :: (Int -> Bool) -> [Int] -> [Int]
quedan _ [] = []
quedan p (x : xs)
  | p x       = x : quedan p xs
  | otherwise = quedan p xs

main :: IO ()
main = print (quedan (/= 0) [3, 0, 5, 0])
