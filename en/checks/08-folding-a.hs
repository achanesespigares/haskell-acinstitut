import Data.List (foldl')

len :: [a] -> Int
len xs = foldr (\_ n -> 1 + n) 0 xs

anyTrue :: [Bool] -> Bool
anyTrue bs = foldr (||) False bs

apply :: (a -> b) -> [a] -> [b]
apply f xs = foldr (\x r -> f x : r) [] xs

keep :: (a -> Bool) -> [a] -> [a]
keep p xs = foldr (\x r -> if p x then x : r else r) [] xs

rev :: [a] -> [a]
rev xs = foldl (\done x -> x : done) [] xs

number :: [Int] -> Int
number cs = foldl' (\n c -> 10 * n + c) 0 cs

receipt :: [Int]
receipt = [12, 7, 30, 5]

main :: IO ()
main = do
  print (foldr (+) 0 [1, 2, 3 :: Int], foldr (*) 1 [1 .. 5 :: Int], foldr (:) [] "hello", foldr max 0 [3, 9, 2 :: Int])
  print (len receipt, len "hello", len ([] :: [Int]))
  print (anyTrue [False, True, False], anyTrue [False, False], anyTrue [])
  print (apply (* 2) receipt, map (* 2) receipt)
  print (keep (> 10) receipt, filter (> 10) receipt)
  print (rev [1, 2, 3 :: Int])
  print (foldr (\x _ -> x) 0 [1 :: Int ..])
  print (number [2, 0, 2, 6])
  print (foldr (+) 0 receipt, foldl (+) 0 receipt, foldl' (+) 0 receipt, sum receipt)
  print (foldr (-) 0 [1, 2, 3 :: Int], foldl (-) 0 [1, 2, 3 :: Int])
  print (foldr (&&) True [True, False, True], foldr (\_ n -> 1 + n) (0 :: Int) receipt)
