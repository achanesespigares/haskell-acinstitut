-- visualizador: {"nombres": true}
precios :: [Double]
precios = [12, 7, 30, 5]

caros :: [Double]
caros = map (* 1.21) (filter (> 10) precios)

main :: IO ()
main = print caros
