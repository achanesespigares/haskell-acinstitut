-- visualizador: {"decide": true}
y :: Bool -> Bool -> Bool
y False _ = False
y True  b = b

main :: IO ()
main = do
  print (y (3 > 2) (2 > 5))
  print (y False (1 `div` 0 == 1))
