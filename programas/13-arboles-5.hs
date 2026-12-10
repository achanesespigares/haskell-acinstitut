-- visualizador: {"comparte": true}
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
  deriving Show

inserta :: Int -> Arbol Int -> Arbol Int
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

viejo :: Arbol Int
viejo = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

nuevo :: Arbol Int
nuevo = inserta 25 viejo

main :: IO ()
main = do
  print nuevo
  print viejo
