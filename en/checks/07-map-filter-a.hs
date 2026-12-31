withVat :: [Double] -> [Double]
withVat prices = map (* 1.21) prices

noZeros :: [Int] -> [Int]
noZeros xs = filter (/= 0) xs

countA :: String -> Int
countA text = length (filter (== 'a') text)

discard :: (a -> Bool) -> [a] -> [a]
discard p xs = filter (\x -> not (p x)) xs

double :: Int -> Int
double x = 2 * x

receipt :: [Int]
receipt = [12, 7, 30, 5]

keepWhile :: (a -> Bool) -> [a] -> [a]
keepWhile _ [] = []
keepWhile p (x : xs)
  | p x       = x : keepWhile p xs
  | otherwise = []

main :: IO ()
main = do
  print (map (+ 1) [1, 2, 3 :: Int])
  print (filter even [1 .. 10 :: Int])
  print (map length ["sun", "moon"])
  print (filter (/= ' ') "a b c")
  print (withVat [10, 4], map (\p -> p * 1.21) [10, 4 :: Double])
  print (noZeros [3, 0, 0, 5, 0])
  print (countA "saga")
  print (map (\x -> x - 1) [1, 2, 3 :: Int], map (subtract 1) [1, 2, 3 :: Int])
  print (discard even [1 .. 6 :: Int])
  print (map double (map (+ 1) receipt), map (\x -> double (x + 1)) receipt)
  print (keepWhile (< 5) [1 :: Int ..], takeWhile (< 5) [1 :: Int ..])
  print ([2 * x | x <- receipt, x > 10], map (* 1.21) (filter (> 10) [12, 7, 30, 5 :: Double]))
  print (map (* 2) [20 :: Int], (> 10) (20 :: Int), (10 >) (20 :: Int), (/= 0) (20 :: Int))
