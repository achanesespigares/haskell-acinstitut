masIva :: [Double] -> [Double]
masIva precios = map (\p -> p * 1.21) precios

main :: IO ()
main = print (masIva [10, 4])
