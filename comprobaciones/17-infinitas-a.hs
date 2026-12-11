-- Los datos del capítulo 17 y de sus ejercicios.

siguiente :: Double -> Double -> Double
siguiente n x = (x + n / x) / 2

dentroDe :: Double -> [Double] -> Double
dentroDe eps (a : b : resto)
  | abs (a - b) <= eps = b
  | otherwise          = dentroDe eps (b : resto)

relativo :: Double -> [Double] -> Double
relativo eps (a : b : resto)
  | abs (a / b - 1) <= eps = b
  | otherwise              = relativo eps (b : resto)

collatz :: Int -> Int
collatz n = if even n then n `div` 2 else 3 * n + 1

mezcla :: [Integer] -> [Integer] -> [Integer]
mezcla (x : xs) (y : ys)
  | x < y     = x : mezcla xs (y : ys)
  | x > y     = y : mezcla (x : xs) ys
  | otherwise = x : mezcla xs ys

hamming :: [Integer]
hamming = 1 : mezcla (map (* 2) hamming) (mezcla (map (* 3) hamming) (map (* 5) hamming))

fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

main :: IO ()
main = do
  putStrLn "-- apartado 3: las máquinas"
  print (take 4 [1 ..], take 4 [7, 14 ..], take 3 (repeat 'a'), take 6 (cycle [1, 2, 3]), take 5 (iterate (* 2) 1))
  putStrLn "-- apartado 4: las aproximaciones de Newton"
  print (take 6 (iterate (siguiente 2) 1))
  print (dentroDe 0.001 (iterate (siguiente 2) 1))
  putStrLn "-- apartado 6"
  print (take 6 fibs)
  putStrLn "-- ejercicios"
  print (take 5 (iterate (* 2) 1))
  print (take 7 (cycle [1, 2, 3]), take 3 (repeat 'a'))
  print (takeWhile (< 100) [7, 14 ..])
  print (dropWhile (< 1000) (map (^ 2) [1 ..]) !! 0, length (take 5 [1 ..]))
  print (takeWhile (/= 1) (iterate collatz 6))
  print (length (takeWhile (/= 1) (iterate collatz 27)), maximum (takeWhile (/= 1) (iterate collatz 27)))
  print (dentroDe 0.001 (iterate (siguiente 0.000001) 1), relativo 0.001 (iterate (siguiente 0.000001) 1))
  print (take 15 hamming)
  print (fibs !! 90)
