-- visualizador: {"deUnaVez": true}
main :: IO ()
main = do
  n <- fmap length getLine
  print n
