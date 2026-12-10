hipotenusa :: Double -> Double -> Double
hipotenusa a b = sqrt (a2 + b2)
  where
    a2 = a * a
    b2 = b * b

pagar :: Int -> Int
pagar precio =
  let total = precio * 3
      descuento = total `div` 10
  in total - descuento

total :: Int
total = 8 * 5

inicial :: Int
inicial = 100

trasElPago :: Int
trasElPago = inicial - 30

trasElIngreso :: Int
trasElIngreso = trasElPago + 50

intermitente :: [Bool]
intermitente = True : False : intermitente

siguiente :: Int -> Int
siguiente cuenta = cuenta + 1

main :: IO ()
main = do
  print (hipotenusa 3 4)
  print (pagar 20)
  print (total + total)
  print trasElIngreso
  print (take 5 intermitente)
  print (siguiente 4)
