masIva :: [Double] -> [Double]
masIva precios = map (* 1.21) precios

sinCeros :: [Int] -> [Int]
sinCeros xs = filter (/= 0) xs

cuentaA :: String -> Int
cuentaA texto = length (filter (== 'a') texto)

quitan :: (a -> Bool) -> [a] -> [a]
quitan p xs = filter (\x -> not (p x)) xs

doble :: Int -> Int
doble x = 2 * x

tique :: [Int]
tique = [12, 7, 30, 5]

mientras :: (a -> Bool) -> [a] -> [a]
mientras _ [] = []
mientras p (x : xs)
  | p x       = x : mientras p xs
  | otherwise = []

main :: IO ()
main = do
  print (map (+ 1) [1, 2, 3 :: Int])
  print (filter even [1 .. 10 :: Int])
  print (map length ["sol", "luna"])
  print (filter (/= ' ') "a b c")
  print (masIva [10, 4], map (\p -> p * 1.21) [10, 4 :: Double])
  print (sinCeros [3, 0, 0, 5, 0])
  print (cuentaA "casa")
  print (map (\x -> x - 1) [1, 2, 3 :: Int], map (subtract 1) [1, 2, 3 :: Int])
  print (quitan even [1 .. 6 :: Int])
  print (map doble (map (+ 1) tique), map (\x -> doble (x + 1)) tique)
  print (mientras (< 5) [1 :: Int ..], takeWhile (< 5) [1 :: Int ..])
  print ([2 * x | x <- tique, x > 10], map (* 1.21) (filter (> 10) [12, 7, 30, 5 :: Double]))
  print (map (* 2) [20 :: Int], (> 10) (20 :: Int), (10 >) (20 :: Int), (/= 0) (20 :: Int))
