isPrime :: Int -> Bool
isPrime n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

euler :: Int -> Int
euler n = n * n + n + 41

double :: Int -> Int
double x = 2 * x

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

receipt :: [Int]
receipt = [12, 7, 30, 5]

main :: IO ()
main = do
  print (all (isPrime . euler) [0 .. 39], euler 40, isPrime (euler 40), 41 * 41 :: Int)
  print (takeWhile (isPrime . euler) [0 ..])
  print (rev ([1] ++ []), rev [1] ++ rev [])
  print (rev ([1, 2] ++ [3]), rev [1, 2] ++ rev [3], rev [3] ++ rev [1, 2])
  print (map double (map (+ 1) receipt), map (\x  -> double (x + 1)) receipt, map (double . (+ 1)) receipt)
  print (double (double 7), 4 * 7, map id receipt == receipt, length (map double receipt) == length receipt)
  print (sum (map double receipt), double (sum receipt), receipt ++ [] == receipt)
  print (([1, 2] ++ [3]) ++ [4 :: Int], [1, 2] ++ ([3] ++ [4]), length (rev receipt), rev (rev receipt))
  print (take 2 (map double (map (+ 1) [1 ..])), take 2 (map (double . (+ 1)) [1 ..]))
