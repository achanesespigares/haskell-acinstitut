-- visualizador: {"comparte": true}
tique :: [Int]
tique = [7, 30]

nuevo :: [Int]
nuevo = 12 : tique

largo :: [Int]
largo = tique ++ [5]

main :: IO ()
main = do
  print nuevo
  print largo
