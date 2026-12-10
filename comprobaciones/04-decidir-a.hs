talla :: Int -> String
talla cm
  | cm < 160  = "S"
  | cm < 175  = "M"
  | cm < 190  = "L"
  | otherwise = "XL"

entrada :: Int -> Int
entrada edad
  | edad < 4   = 0
  | edad < 14  = 5
  | edad >= 65 = 6
  | otherwise  = 9

semaforo :: String -> String
semaforo "rojo"  = "para"
semaforo "ámbar" = "frena"
semaforo "verde" = "pasa"
semaforo _       = "llama al técnico"

signo :: Int -> Int
signo 0 = 0
signo n
  | n > 0     = 1
  | otherwise = -1

suma :: (Int, Int) -> (Int, Int) -> (Int, Int)
suma (a, b) (c, d) = (a + c, b + d)

distancia :: (Double, Double) -> (Double, Double) -> Double
distancia (a, b) (c, d) = sqrt ((c - a) ^ 2 + (d - b) ^ 2)

o :: Bool -> Bool -> Bool
o True  _ = True
o False b = b

bisiesto :: Int -> Bool
bisiesto a
  | a `mod` 400 == 0 = True
  | a `mod` 100 == 0 = False
  | a `mod` 4   == 0 = True
  | otherwise        = False

bisiesto2 :: Int -> Bool
bisiesto2 a = a `mod` 4 == 0 && (a `mod` 100 /= 0 || a `mod` 400 == 0)

mayor :: Int -> Int -> Int
mayor a b = if a > b then a else b

nota :: Double -> String
nota n
  | n >= 9    = "sobresaliente"
  | n >= 5    = "aprobado"
  | otherwise = "suspenso"

main :: IO ()
main = do
  print (map talla [150, 180, 200])
  print (map entrada [3, 13, 65, 30])
  mapM_ (putStrLn . semaforo) ["rojo", "ámbar", "verde", "azul"]
  print (map signo [5, -5, 0])
  print (suma (1, 2) (3, 4))
  print (distancia (1, 2) (4, 6))
  print (o True (1 `div` 0 == 1))
  print (map bisiesto [2024, 1900, 2000, 2026])
  print (map bisiesto [1 .. 3000] == map bisiesto2 [1 .. 3000])
  print (mayor 3 8)
  print (map nota [9.5, 7, 3])
  print (o (1 `div` 0 == 1) True)
