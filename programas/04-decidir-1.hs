-- visualizador: {"decide": true}
valorAbsoluto :: Int -> Int
valorAbsoluto x
  | x >= 0    = x
  | otherwise = -x

main :: IO ()
main = do
  print (valorAbsoluto (-5))
  print (valorAbsoluto 3)
