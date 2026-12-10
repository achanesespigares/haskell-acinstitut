main :: IO ()
main = print pagar

pagar :: Int
pagar = total - descuento

total :: Int
total = precio * unidades

descuento :: Int
descuento = 2

precio :: Int
precio = 5

unidades :: Int
unidades = 3
