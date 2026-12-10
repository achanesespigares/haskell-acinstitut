import Data.List (sort)

data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

instance Foldable Arbol where
  foldr _ z Vacio        = z
  foldr f z (Nodo i x d) = foldr f (f x (foldr f z d)) i

inserta :: Ord a => a -> Arbol a -> Arbol a
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

socios :: Arbol Int
socios = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

data Fraccion = Fraccion Int Int

instance Eq Fraccion where
  Fraccion a b == Fraccion c d = a * d == b * c

instance Show Fraccion where
  show (Fraccion a b) = show a ++ "/" ++ show b

instance Ord Fraccion where
  compare (Fraccion a b) (Fraccion c d) = compare (a * d) (b * c)

data FraccionD = FraccionD Int Int
  deriving (Eq, Show)

data Figura = Circulo Double | Rectangulo Double Double

data Segmento = Segmento Double Double

data Caja = Caja Double Double Double

class Medible a where
  medida :: a -> Double
  grande :: a -> Bool
  grande x = medida x > 10

instance Medible Figura where
  medida (Circulo r)      = pi * r * r
  medida (Rectangulo b h) = b * h

instance Medible Segmento where
  medida (Segmento a b) = abs (b - a)

instance Medible Caja where
  medida (Caja a b c) = a * b * c

data Semaforo = Rojo | Ambar | Verde

instance Show Semaforo where
  show Rojo  = "rojo"
  show Ambar = "ámbar"
  show Verde = "verde"

data Angulo = Grados Int

instance Eq Angulo where
  Grados a == Grados b = a `mod` 360 == b `mod` 360

maximo :: Ord a => [a] -> Maybe a
maximo []       = Nothing
maximo (x : xs) = case maximo xs of
  Nothing -> Just x
  Just m  -> Just (max x m)

main :: IO ()
main = do
  print (foldr (:) [] (inserta "Eva" (Nodo Vacio "Luis" Vacio)), foldr (:) [] (foldr inserta Vacio [3, 1, 2 :: Int]))
  print (FraccionD 1 2 == FraccionD 2 4, FraccionD 3 4)
  print (Fraccion 1 2 == Fraccion 2 4, Fraccion 1 2 /= Fraccion 2 4)
  print (Fraccion 3 4)
  print (grande (Rectangulo 3 4), grande (Segmento 2 5), medida (Circulo 1))
  print (sum socios, length socios, maximum socios, elem 25 socios, foldr (:) [] socios)
  print Ambar
  print [Ambar, Rojo]
  print (Grados 370 == Grados 10, Grados (-90) == Grados 270, Grados 90 == Grados 270)
  print (maximo [3, 8, 2 :: Int], maximo "hola", maximo ([] :: [Int]))
  print (grande (Caja 1 2 3), medida (Caja 1 2 3))
  print (Fraccion 1 2 == Fraccion 0 0, Fraccion 0 0 == Fraccion 1 3, Fraccion 1 2 == Fraccion 1 3)
  print (maximum [Fraccion 1 2, Fraccion 2 3, Fraccion 3 5], sort [Fraccion 2 3, Fraccion 1 2, Fraccion 3 5])
