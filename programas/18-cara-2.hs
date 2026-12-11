suma :: Int -> [Int] -> Int
suma !acc []       = acc
suma !acc (x : xs) = suma (acc + x) xs

main :: IO ()
main = print (suma 0 [12, 7, 30, 5])
