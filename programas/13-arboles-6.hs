-- visualizador: {"decide": true}
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

torcido :: Arbol Int
torcido = Nodo Vacio 1 (Nodo Vacio 2 (Nodo Vacio 3 (Nodo Vacio 4 Vacio)))

esta :: Int -> Arbol Int -> Bool
esta _ Vacio = False
esta x (Nodo i y d)
  | x < y     = esta x i
  | x > y     = esta x d
  | otherwise = True

main :: IO ()
main = print (esta 4 torcido)
