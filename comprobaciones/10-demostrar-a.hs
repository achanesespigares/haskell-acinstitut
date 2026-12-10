primo :: Int -> Bool
primo n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

euler :: Int -> Int
euler n = n * n + n + 41

doble :: Int -> Int
doble x = 2 * x

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

tique :: [Int]
tique = [12, 7, 30, 5]

main :: IO ()
main = do
  print (all (primo . euler) [0 .. 39], euler 40, primo (euler 40), 41 * 41 :: Int)
  print (takeWhile (primo . euler) [0 ..])
  print (alReves ([1] ++ []), alReves [1] ++ alReves [])
  print (alReves ([1, 2] ++ [3]), alReves [1, 2] ++ alReves [3], alReves [3] ++ alReves [1, 2])
  print (map doble (map (+ 1) tique), map (\x -> doble (x + 1)) tique, map (doble . (+ 1)) tique)
  print (doble (doble 7), 4 * 7, map id tique == tique, length (map doble tique) == length tique)
  print (sum (map doble tique), doble (sum tique), tique ++ [] == tique)
  print (([1, 2] ++ [3]) ++ [4 :: Int], [1, 2] ++ ([3] ++ [4]), length (alReves tique), alReves (alReves tique))
  print (take 2 (map doble (map (+ 1) [1 ..])), take 2 (map (doble . (+ 1)) [1 ..]))
