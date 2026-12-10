-- visualizador: {"tipos": "masDiez"}
suma :: Int -> Int -> Int
suma x y = x + y

masDiez :: Int -> Int
masDiez = suma 10

main :: IO ()
main = print (masDiez 5)
