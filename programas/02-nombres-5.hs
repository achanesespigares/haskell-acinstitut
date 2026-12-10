precio :: Int
precio = 100

doble :: Int -> Int
doble precio = precio + precio

main :: IO ()
main = do
  print (doble 7)
  print precio
