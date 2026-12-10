data Figura = Circulo Double | Rectangulo Double Double
  deriving (Show, Eq)

area :: Figura -> Double
area (Circulo r)      = pi * r * r
area (Rectangulo b h) = b * h

perimetro :: Figura -> Double
perimetro (Circulo r)      = 2 * pi * r
perimetro (Rectangulo b h) = 2 * (b + h)

esCirculo :: Figura -> Bool
esCirculo (Circulo _) = True
esCirculo _           = False

data Semaforo = Rojo | Ambar | Verde
  deriving (Show, Eq)

siguiente :: Semaforo -> Semaforo
siguiente s = case s of
  Rojo  -> Verde
  Verde -> Ambar
  Ambar -> Rojo

anterior :: Semaforo -> Semaforo
anterior s = case s of
  Rojo  -> Ambar
  Ambar -> Verde
  Verde -> Rojo

data Luz = Apagada | Encendida Semaforo
  deriving Show

data Moneda = Cara | Cruz | Canto
  deriving Show

data Pedido = Recoger Int | Domicilio String String

gastos :: Pedido -> Double
gastos (Recoger _)     = 0
gastos (Domicilio _ _) = 2.5

data Punto = Punto Double Double
  deriving (Show, Eq)

distancia :: Punto -> Punto -> Double
distancia (Punto x1 y1) (Punto x2 y2) = sqrt ((x2 - x1) ^ 2 + (y2 - y1) ^ 2)

data Lista = Vacia | Vagon Int Lista

suma :: Lista -> Int
suma Vacia           = 0
suma (Vagon x resto) = x + suma resto

aLista :: Lista -> [Int]
aLista Vacia           = []
aLista (Vagon x resto) = x : aLista resto

data Expr = Num Int | Mas Expr Expr | Por Expr Expr

valor :: Expr -> Int
valor (Num n)   = n
valor (Mas a b) = valor a + valor b
valor (Por a b) = valor a * valor b

semaforos :: [Semaforo]
semaforos = [Rojo, Ambar, Verde]

main :: IO ()
main = do
  print (area (Rectangulo 3 4), map area [Circulo 1, Rectangulo 2 3], pi :: Double)
  print [Circulo 1, Rectangulo 2 3]
  print (Punto 1 2 == Punto 2 1, Punto 1 2 == Punto 1 2)
  print ([(a, b) | a <- [False, True], b <- [False, True]], length [(a, b) | a <- [False, True], b <- semaforos])
  print (length [(a, b) | a <- semaforos, b <- semaforos], [Cara, Cruz, Canto], Apagada : map Encendida semaforos)
  print (perimetro (Rectangulo 2 3), esCirculo (Circulo 5), esCirculo (Rectangulo 1 1))
  print (gastos (Recoger 21), gastos (Domicilio "Mayor 1" "600 000 000"))
  print (map (anterior . siguiente) semaforos, map siguiente semaforos)
  print (distancia (Punto 0 0) (Punto 3 4))
  print (suma (Vagon 12 (Vagon 7 Vacia)), aLista (Vagon 12 (Vagon 7 Vacia)))
  print (valor (Mas (Num 2) (Por (Num 3) (Num 4))))
