-- visualizador: {"tipos": "pequeno"}
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

pequeno :: Arbol Int
pequeno = Nodo Vacio 7 Vacio

main :: IO ()
main = print 1
