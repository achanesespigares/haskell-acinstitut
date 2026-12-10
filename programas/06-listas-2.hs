-- visualizador: {"comparte": true}
dobla :: [Int] -> [Int]
dobla []       = []
dobla (x : xs) = 2 * x : dobla xs

tique :: [Int]
tique = [12, 7, 30]

doble :: [Int]
doble = dobla tique

main :: IO ()
main = do
  print doble
  print tique
