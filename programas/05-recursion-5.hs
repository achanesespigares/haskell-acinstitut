-- visualizador: {"calla": ["-"]}
sumaCon :: Int -> Int -> Int
sumaCon total 0 = total
sumaCon total n = sumaCon (total + n) (n - 1)

main :: IO ()
main = print (sumaCon 0 4)
