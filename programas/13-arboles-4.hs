-- visualizador: {"decide": true}
data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

socios :: Arbol Int
socios = Nodo (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio))
              40
              (Nodo (Nodo Vacio 50 Vacio) 60 (Nodo Vacio 70 Vacio))

esta :: Int -> Arbol Int -> Bool
esta _ Vacio = False
esta x (Nodo i y d)
  | x < y     = esta x i
  | x > y     = esta x d
  | otherwise = True

main :: IO ()
main = print (esta 50 socios)
