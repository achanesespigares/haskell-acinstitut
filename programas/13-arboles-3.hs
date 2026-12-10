data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

enOrden :: Arbol a -> [a]
enOrden Vacio        = []
enOrden (Nodo i x d) = enOrden i ++ [x] ++ enOrden d

main :: IO ()
main = print (enOrden (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)))
