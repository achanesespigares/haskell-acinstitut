data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
  deriving Show

instance Functor Arbol where
  fmap _ Vacio        = Vacio
  fmap f (Nodo i x d) = Nodo (fmap f i) (f x) (fmap f d)

socios :: Arbol Int
socios = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)

main :: IO ()
main = print (fmap (> 15) socios)
