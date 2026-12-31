import Data.Char (toUpper)

add :: Int -> Int -> Int
add x y = x + y

double :: Int -> Int
double x = 2 * x

shout :: String -> String
shout = map toUpper

total :: [Int] -> Int
total = foldr (+) 0

noZeros :: [Int] -> [Int]
noZeros = filter (/= 0)

quadruple :: Int -> Int
quadruple = double . double

firstAndSecond :: Int -> Int -> (Int, Int)
firstAndSecond x y = (x, y)

receipt :: [Int]
receipt = [12, 7, 30, 5]

main :: IO ()
main = do
  print (add 10 5, map (add 10) [1, 2, 3], (*) 3 4, ((*) 3) 5)
  print ((double . (+ 1)) 5, ((+ 1) . double) 5, map (double . (+ 1)) [12, 7])
  print (map double (map (+ 1) receipt), map (\x -> double (x + 1)) receipt, map (double . (+ 1)) receipt)
  print (shout "hello", total receipt, noZeros [3, 0, 0, 5, 0], quadruple 5)
  print $ length $ filter even [1 .. 10 :: Int]
  print (map (firstAndSecond 0) [1, 2], map (flip firstAndSecond 0) [1, 2])
  print (uncurry (+) (3, 4 :: Int), curry fst (1 :: Int) (2 :: Int))
  print ((length . show) (2026 :: Int), flip (-) 1 (10 :: Int), foldl (flip (:)) [] [1, 2, 3 :: Int])
