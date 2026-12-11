-- Los ejercicios 2, 3 y 5 del capítulo 19, uno detrás de otro, con la entrada de 19-io-a.entrada.

main :: IO ()
main = do
  linea <- getLine
  print (length linea)
  a <- getLine
  b <- getLine
  putStrLn b
  putStrLn a
  x <- getLine
  y <- getLine
  print (read x + read y :: Int)
