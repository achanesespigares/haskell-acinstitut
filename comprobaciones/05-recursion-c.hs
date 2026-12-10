suma :: Int -> Int
suma n = n + suma (n - 1)
suma 0 = 0

main :: IO ()
main = putStrLn "hola"
