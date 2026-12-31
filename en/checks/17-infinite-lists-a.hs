-- The facts in chapter 17 and its exercises.

next :: Double -> Double -> Double
next n x = (x + n / x) / 2

within :: Double -> [Double] -> Double
within eps (a : b : rest)
  | abs (a - b) <= eps = b
  | otherwise          = within eps (b : rest)

relative :: Double -> [Double] -> Double
relative eps (a : b : rest)
  | abs (a / b - 1) <= eps = b
  | otherwise              = relative eps (b : rest)

collatz :: Int -> Int
collatz n = if even n then n `div` 2 else 3 * n + 1

merge :: [Integer] -> [Integer] -> [Integer]
merge (x : xs) (y : ys)
  | x < y     = x : merge xs (y : ys)
  | x > y     = y : merge (x : xs) ys
  | otherwise = x : merge xs ys

hamming :: [Integer]
hamming = 1 : merge (map (* 2) hamming) (merge (map (* 3) hamming) (map (* 5) hamming))

fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

main :: IO ()
main = do
  putStrLn "-- section 3: the machines"
  print (take 4 [1 ..], take 4 [7, 14 ..], take 3 (repeat 'a'), take 6 (cycle [1, 2, 3]), take 5 (iterate (* 2) 1))
  putStrLn "-- section 4: Newton's approximations"
  print (take 6 (iterate (next 2) 1))
  print (within 0.001 (iterate (next 2) 1))
  putStrLn "-- section 6"
  print (take 6 fibs)
  putStrLn "-- exercises"
  print (take 5 (iterate (* 2) 1))
  print (take 7 (cycle [1, 2, 3]), take 3 (repeat 'a'))
  print (takeWhile (< 100) [7, 14 ..])
  print (dropWhile (< 1000) (map (^ 2) [1 ..]) !! 0, length (take 5 [1 ..]))
  print (takeWhile (/= 1) (iterate collatz 6))
  print (length (takeWhile (/= 1) (iterate collatz 27)), maximum (takeWhile (/= 1) (iterate collatz 27)))
  print (within 0.001 (iterate (next 0.000001) 1), relative 0.001 (iterate (next 0.000001) 1))
  print (take 15 hamming)
  print (fibs !! 90)
