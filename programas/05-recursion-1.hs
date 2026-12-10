-- visualizador: {"calla": ["-"]}
suma :: Int -> Int
suma 0 = 0
suma n = n + suma (n - 1)

main :: IO ()
main = print (suma 4)
