-- visualizador: {"arbol": "tamano"}
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

tamano :: Arbol a -> Int
tamano Vacio        = 0
tamano (Nodo i _ d) = tamano i + 1 + tamano d

main :: IO ()
main = print (tamano (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)))
