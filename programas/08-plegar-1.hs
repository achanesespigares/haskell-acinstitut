junta :: (Int -> Int -> Int) -> Int -> [Int] -> Int
junta _ z []       = z
junta f z (x : xs) = f x (junta f z xs)

main :: IO ()
main = print (junta (+) 0 [12, 7, 30, 5])
