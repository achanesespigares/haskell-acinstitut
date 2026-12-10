doble :: Int -> Int
doble x = 2 * x

aplica :: (Int -> Int) -> [Int] -> [Int]
aplica _ []       = []
aplica f (x : xs) = f x : aplica f xs

main :: IO ()
main = print (aplica doble [12, 7, 30, 5])
