-- visualizador: {"decide": true}
primero :: [Int] -> Int
primero (x : _) = x

main :: IO ()
main = do
  print (primero [4, 5])
  print (primero [])
