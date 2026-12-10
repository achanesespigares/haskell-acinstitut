canasta :: Int -> Int
canasta puntos = puntos + 2

descanso :: Int
descanso = 40

minuto21 :: Int
minuto21 = canasta descanso

minuto22 :: Int
minuto22 = canasta minuto21

tiroLibre :: Int -> Int
tiroLibre puntos = puntos + 1

minuto23 :: Int
minuto23 = tiroLibre minuto22

main :: IO ()
main = print minuto23
