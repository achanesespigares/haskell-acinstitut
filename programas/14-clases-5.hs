data Figura = Circulo Double | Rectangulo Double Double

data Segmento = Segmento Double Double

class Medible a where
  medida :: a -> Double
  grande :: a -> Bool
  grande x = medida x > 10

instance Medible Figura where
  medida (Circulo r)      = pi * r * r
  medida (Rectangulo b h) = b * h

instance Medible Segmento where
  medida (Segmento a b) = abs (b - a)

main :: IO ()
main = print (grande (Rectangulo 3 4), grande (Segmento 2 5))
