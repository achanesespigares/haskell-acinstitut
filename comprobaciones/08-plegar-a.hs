import Data.List (foldl')

longitud :: [a] -> Int
longitud xs = foldr (\_ n -> 1 + n) 0 xs

alguna :: [Bool] -> Bool
alguna bs = foldr (||) False bs

aplica :: (a -> b) -> [a] -> [b]
aplica f xs = foldr (\x r -> f x : r) [] xs

quedan :: (a -> Bool) -> [a] -> [a]
quedan p xs = foldr (\x r -> if p x then x : r else r) [] xs

alReves :: [a] -> [a]
alReves xs = foldl (\hecho x -> x : hecho) [] xs

numero :: [Int] -> Int
numero cs = foldl' (\n c -> 10 * n + c) 0 cs

tique :: [Int]
tique = [12, 7, 30, 5]

main :: IO ()
main = do
  print (foldr (+) 0 [1, 2, 3 :: Int], foldr (*) 1 [1 .. 5 :: Int], foldr (:) [] "hola", foldr max 0 [3, 9, 2 :: Int])
  print (longitud tique, longitud "hola", longitud ([] :: [Int]))
  print (alguna [False, True, False], alguna [False, False], alguna [])
  print (aplica (* 2) tique, map (* 2) tique)
  print (quedan (> 10) tique, filter (> 10) tique)
  print (alReves [1, 2, 3 :: Int])
  print (foldr (\x _ -> x) 0 [1 :: Int ..])
  print (numero [2, 0, 2, 6])
  print (foldr (+) 0 tique, foldl (+) 0 tique, foldl' (+) 0 tique, sum tique)
  print (foldr (-) 0 [1, 2, 3 :: Int], foldl (-) 0 [1, 2, 3 :: Int])
  print (foldr (&&) True [True, False, True], foldr (\_ n -> 1 + n) (0 :: Int) tique)
