canasta :: Int -> Int
canasta puntos = puntos + 2

descanso :: Int
descanso = 40

minuto21 :: Int
minuto21 = canasta descanso

minuto22 :: Int
minuto22 = canasta minuto21

main :: IO ()
main = do
  print minuto22
  print descanso
