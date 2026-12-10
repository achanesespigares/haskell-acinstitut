-- visualizador: {"decide": true}
data Figura = Circulo Double | Rectangulo Double Double

area :: Figura -> Double
area (Circulo r)      = pi * r * r
area (Rectangulo b h) = b * h

main :: IO ()
main = print (area (Rectangulo 3 4))
