data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

inserta :: a -> Arbol a -> Arbol a
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

main :: IO ()
main = print 1
