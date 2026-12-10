import Data.Char (toUpper)

longitud :: [Int] -> Int
longitud []       = 0
longitud (_ : xs) = 1 + longitud xs

esta :: Int -> [Int] -> Bool
esta _ []       = False
esta n (x : xs)
  | n == x    = True
  | otherwise = esta n xs

sinCeros :: [Int] -> [Int]
sinCeros []       = []
sinCeros (x : xs)
  | x == 0    = sinCeros xs
  | otherwise = x : sinCeros xs

maximo :: [Int] -> Int
maximo [x]      = x
maximo (x : xs) = max x (maximo xs)

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

alReves2 :: [Int] -> [Int]
alReves2 xs = gira [] xs

gira :: [Int] -> [Int] -> [Int]
gira hecho []       = hecho
gira hecho (x : xs) = gira (x : hecho) xs

ultimo :: [Int] -> Int
ultimo [x]      = x
ultimo (_ : xs) = ultimo xs

masIva :: [Double] -> [Double]
masIva []       = []
masIva (x : xs) = x * 1.21 : masIva xs

grita :: String -> String
grita []       = []
grita (x : xs) = toUpper x : grita xs

tique :: [Int]
tique = [12, 7, 30, 5]

main :: IO ()
main = do
  print (5 : 10 : [], 's' : 'í' : [] == "sí", 'a' : "mor")
  print ([] : [] :: [[Int]])
  print (longitud tique)
  print (esta 30 tique, esta 8 tique)
  print (sinCeros [3, 0, 0, 5, 0])
  print (maximo tique)
  print (alReves [1, 2, 3], alReves2 [1, 2, 3], alReves [1 .. 1000] == alReves2 [1 .. 1000])
  print (sum [1 .. 999], ultimo tique)
  print (masIva [10, 100])
  putStrLn (grita "hola")
