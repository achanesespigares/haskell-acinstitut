import Data.Char (toUpper)

len :: [Int] -> Int
len []       = 0
len (_ : xs) = 1 + len xs

isIn :: Int -> [Int] -> Bool
isIn _ []       = False
isIn n (x : xs)
  | n == x    = True
  | otherwise = isIn n xs

noZeros :: [Int] -> [Int]
noZeros []       = []
noZeros (x : xs)
  | x == 0    = noZeros xs
  | otherwise = x : noZeros xs

largest :: [Int] -> Int
largest [x]      = x
largest (x : xs) = max x (largest xs)

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

rev2 :: [Int] -> [Int]
rev2 xs = go [] xs

go :: [Int] -> [Int] -> [Int]
go done []       = done
go done (x : xs) = go (x : done) xs

lastOne :: [Int] -> Int
lastOne [x]      = x
lastOne (_ : xs) = lastOne xs

withVat :: [Double] -> [Double]
withVat []       = []
withVat (x : xs) = x * 1.21 : withVat xs

shout :: String -> String
shout []       = []
shout (x : xs) = toUpper x : shout xs

receipt :: [Int]
receipt = [12, 7, 30, 5]

main :: IO ()
main = do
  print (5 : 10 : [], 'h' : 'i' : [] == "hi", 'l' : "ove")
  print ([] : [] :: [[Int]])
  print (len receipt)
  print (isIn 30 receipt, isIn 8 receipt)
  print (noZeros [3, 0, 0, 5, 0])
  print (largest receipt)
  print (rev [1, 2, 3], rev2 [1, 2, 3], rev [1 .. 1000] == rev2 [1 .. 1000])
  print (sum [1 .. 999], lastOne receipt)
  print (withVat [10, 100])
  putStrLn (shout "hello")
