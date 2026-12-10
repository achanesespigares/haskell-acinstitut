data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

inserta :: Ord a => a -> Arbol a -> Arbol a
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

enOrden :: Arbol a -> [a]
enOrden Vacio        = []
enOrden (Nodo i x d) = enOrden i ++ [x] ++ enOrden d

main :: IO ()
main = print (enOrden (inserta "Eva" (Nodo Vacio "Luis" Vacio)))
