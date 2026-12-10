data Punto = Punto Double Double
  deriving (Show, Eq)

mueve :: Double -> Punto -> Punto
mueve d (Punto x y) = Punto (x + d) y

main :: IO ()
main = do
  print (mueve 1 (Punto 2 3))
  print (Punto 1 2 == Punto 2 1)
