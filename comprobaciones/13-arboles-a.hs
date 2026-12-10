data Arbol a = Vacio | Nodo (Arbol a) a (Arbol a)
  deriving Show

socios :: Arbol Int
socios = Nodo (Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio))
              40
              (Nodo (Nodo Vacio 50 Vacio) 60 (Nodo Vacio 70 Vacio))

torcido :: Arbol Int
torcido = Nodo Vacio 1 (Nodo Vacio 2 (Nodo Vacio 3 (Nodo Vacio 4 Vacio)))

tamano :: Arbol a -> Int
tamano Vacio        = 0
tamano (Nodo i _ d) = tamano i + 1 + tamano d

enOrden :: Arbol a -> [a]
enOrden Vacio        = []
enOrden (Nodo i x d) = enOrden i ++ [x] ++ enOrden d

esta :: Int -> Arbol Int -> Bool
esta _ Vacio = False
esta x (Nodo i y d)
  | x < y     = esta x i
  | x > y     = esta x d
  | otherwise = True

-- cuántos nodos mira esta
preguntas :: Int -> Arbol Int -> Int
preguntas _ Vacio = 0
preguntas x (Nodo i y d)
  | x < y     = 1 + preguntas x i
  | x > y     = 1 + preguntas x d
  | otherwise = 1

inserta :: Int -> Arbol Int -> Arbol Int
inserta x Vacio = Nodo Vacio x Vacio
inserta x (Nodo i y d)
  | x < y     = Nodo (inserta x i) y d
  | x > y     = Nodo i y (inserta x d)
  | otherwise = Nodo i y d

equilibrado :: [a] -> Arbol a
equilibrado [] = Vacio
equilibrado xs = Nodo (equilibrado (take m xs)) (xs !! m) (equilibrado (drop (m + 1) xs))
  where
    m = length xs `div` 2

sumaArbol :: Arbol Int -> Int
sumaArbol Vacio        = 0
sumaArbol (Nodo i x d) = sumaArbol i + x + sumaArbol d

altura :: Arbol a -> Int
altura Vacio        = 0
altura (Nodo i _ d) = 1 + max (altura i) (altura d)

minimo :: Arbol Int -> Maybe Int
minimo Vacio            = Nothing
minimo (Nodo Vacio x _) = Just x
minimo (Nodo i _ _)     = minimo i

espejo :: Arbol a -> Arbol a
espejo Vacio        = Vacio
espejo (Nodo i x d) = Nodo (espejo d) x (espejo i)

desdeLista :: [Int] -> Arbol Int
desdeLista = foldr inserta Vacio

buscaTel :: String -> Arbol (String, String) -> Maybe String
buscaTel _ Vacio = Nothing
buscaTel n (Nodo i (nombre, tel) d)
  | n < nombre = buscaTel n i
  | n > nombre = buscaTel n d
  | otherwise  = Just tel

mapArbol :: (a -> b) -> Arbol a -> Arbol b
mapArbol _ Vacio        = Vacio
mapArbol f (Nodo i x d) = Nodo (mapArbol f i) (f x) (mapArbol f d)

esBusqueda :: Arbol Int -> Bool
esBusqueda t = let xs = enOrden t in and (zipWith (<) xs (drop 1 xs))

agenda :: Arbol (String, String)
agenda = Nodo (Nodo Vacio ("Ana", "600 111 222") Vacio) ("Luis", "600 333 444") (Nodo Vacio ("Pau", "600 555 666") Vacio)

main :: IO ()
main = do
  print (tamano socios, enOrden socios, map (`esta` socios) [50, 35])
  print (preguntas 50 socios, preguntas 70 socios, preguntas 35 socios, preguntas 4 torcido)
  let viejo = Nodo (Nodo Vacio 10 Vacio) 20 (Nodo Vacio 30 Vacio)
  print (inserta 25 viejo)
  print (enOrden viejo, enOrden (inserta 25 viejo))
  print (desdeLista [4, 3, 2, 1], altura (desdeLista [4, 3, 2, 1]))
  print (altura (equilibrado [1 .. 1000000 :: Int]), tamano (equilibrado [1 .. 1000000 :: Int]))
  print (altura (foldl (flip inserta) Vacio [1 .. 10000]))
  print (sum [2 ^ n | n <- [0 .. 19 :: Int]] :: Int, 2 ^ (20 :: Int) - 1 :: Int)
  print (sumaArbol socios, altura socios, altura torcido, minimo socios, minimo (Vacio :: Arbol Int))
  print (enOrden (espejo socios))
  print (enOrden (desdeLista [30, 10, 50, 20, 10]))
  let mil = desdeLista [1 .. 1000]
  print (preguntas 1000 mil, preguntas 1 mil, altura mil)
  print (buscaTel "Pau" agenda, buscaTel "Eva" agenda, "Ana" < "Luis")
  print (esBusqueda socios, esBusqueda (mapArbol negate socios), enOrden (mapArbol (* 2) socios))
