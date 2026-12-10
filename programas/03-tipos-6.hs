doble :: Num a => a -> a
doble x = x + x

main :: IO ()
main = do
  print (doble 3)
  print (doble 1.5)
