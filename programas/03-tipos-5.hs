horas :: Int -> Int
horas minutos = minutos `div` 60

resto :: Int -> Int
resto minutos = minutos `mod` 60

main :: IO ()
main = do
  print (horas 200)
  print (resto 200)
  print (200 / 60)
