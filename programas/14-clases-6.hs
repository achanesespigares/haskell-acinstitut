data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)

instance Foldable Arbol where
  foldr _ z Vacio        = z
  foldr f z (Nodo i x d) = foldr f (f x (foldr f z d)) i

socios :: Arbol Int
socios = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

main :: IO ()
main = print (sum socios)
