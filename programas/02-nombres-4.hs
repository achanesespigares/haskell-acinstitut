-- visualizador: {"nombres": true}
pagar :: Int -> Int
pagar precio = total - descuento
  where
    total = precio * 3
    descuento = total `div` 10

main :: IO ()
main = print (pagar 20)
