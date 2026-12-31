size :: Int -> String
size cm
  | cm < 160  = "S"
  | cm < 175  = "M"
  | cm < 190  = "L"
  | otherwise = "XL"

ticket :: Int -> Int
ticket age
  | age < 4   = 0
  | age < 14  = 5
  | age >= 65 = 6
  | otherwise = 9

trafficLight :: String -> String
trafficLight "red"    = "stop"
trafficLight "yellow" = "slow down"
trafficLight "green"  = "go"
trafficLight _        = "call a technician"

sign :: Int -> Int
sign 0 = 0
sign n
  | n > 0     = 1
  | otherwise = -1

add :: (Int, Int) -> (Int, Int) -> (Int, Int)
add (a, b) (c, d) = (a + c, b + d)

distance :: (Double, Double) -> (Double, Double) -> Double
distance (a, b) (c, d) = sqrt ((c - a) ^ 2 + (d - b) ^ 2)

myOr :: Bool -> Bool -> Bool
myOr True  _ = True
myOr False b = b

isLeap :: Int -> Bool
isLeap a
  | a `mod` 400 == 0 = True
  | a `mod` 100 == 0 = False
  | a `mod` 4   == 0 = True
  | otherwise        = False

isLeap2 :: Int -> Bool
isLeap2 a = a `mod` 4 == 0 && (a `mod` 100 /= 0 || a `mod` 400 == 0)

larger :: Int -> Int -> Int
larger a b = if a > b then a else b

grade :: Double -> String
grade n
  | n >= 9    = "excellent"
  | n >= 5    = "pass"
  | otherwise = "fail"

main :: IO ()
main = do
  print (map size [150, 180, 200])
  print (map ticket [3, 13, 65, 30])
  mapM_ (putStrLn . trafficLight) ["red", "yellow", "green", "blue"]
  print (map sign [5, -5, 0])
  print (add (1, 2) (3, 4))
  print (distance (1, 2) (4, 6))
  print (myOr True (1 `div` 0 == 1))
  print (map isLeap [2024, 1900, 2000, 2026])
  print (map isLeap [1 .. 3000] == map isLeap2 [1 .. 3000])
  print (larger 3 8)
  print (map grade [9.5, 7, 3])
  print (myOr (1 `div` 0 == 1) True)
