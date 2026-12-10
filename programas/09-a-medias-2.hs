suma :: Int -> Int -> Int
suma x y = x + y

main :: IO ()
main = print (map (suma 10) [1, 2, 3])
