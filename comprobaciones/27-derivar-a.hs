import Data.Char (isDigit)
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)
import Text.ParserCombinators.ReadP

data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)

valor :: Double -> Expr -> Double
valor _ (Num n)   = fromIntegral n
valor x X         = x
valor x (Mas a b) = valor x a + valor x b
valor x (Por a b) = valor x a * valor x b
valor x (Pot a n) = valor x a ^^ n
valor x (Sen a)   = sin (valor x a)
valor x (Cos a)   = cos (valor x a)

deriva :: Expr -> Expr
deriva (Num _)   = Num 0
deriva X         = Num 1
deriva (Mas f g) = Mas (deriva f) (deriva g)
deriva (Por f g) = Mas (Por (deriva f) g) (Por f (deriva g))
deriva (Pot f n) = Por (Por (Num n) (Pot f (n - 1))) (deriva f)
deriva (Sen f)   = Por (Cos f) (deriva f)
deriva (Cos f)   = Por (Por (Num (-1)) (Sen f)) (deriva f)

muestra :: Expr -> String
muestra = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Mas a b) = parentesis (p > 0) (m 0 a ++ " + " ++ m 0 b)
    m p (Por a b) = parentesis (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pot a n) = parentesis (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sen a)   = parentesis (p > 2) ("sen " ++ m 3 a)
    m p (Cos a)   = parentesis (p > 2) ("cos " ++ m 3 a)

parentesis :: Bool -> String -> String
parentesis True s  = "(" ++ s ++ ")"
parentesis False s = s

paso :: Expr -> Expr
paso (Mas (Num 0) b)       = b
paso (Mas a (Num 0))       = a
paso (Mas (Num m) (Num n)) = Num (m + n)
paso (Por (Num 0) _)       = Num 0
paso (Por _ (Num 0))       = Num 0
paso (Por (Num 1) b)       = b
paso (Por a (Num 1))       = a
paso (Por (Num m) (Num n)) = Num (m * n)
paso (Pot _ 0)             = Num 1
paso (Pot a 1)             = a
paso (Mas a b)             = Mas (paso a) (paso b)
paso (Por a b)             = Por (paso a) (paso b)
paso (Pot a n)             = Pot (paso a) n
paso (Sen a)               = Sen (paso a)
paso (Cos a)               = Cos (paso a)
paso e                     = e

simplifica :: Expr -> Expr
simplifica e
  | e' == e   = e
  | otherwise = simplifica e'
  where
    e' = paso e

-- el A fondo: muestra con paréntesis a la derecha de la suma
muestra2 :: Expr -> String
muestra2 = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Mas a b) = parentesis (p > 0) (m 0 a ++ " + " ++ m 1 b)
    m p (Por a b) = parentesis (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pot a n) = parentesis (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sen a)   = parentesis (p > 2) ("sen " ++ m 3 a)
    m p (Cos a)   = parentesis (p > 2) ("cos " ++ m 3 a)

suma, producto, potencia, atomo :: ReadP Expr
suma     = chainl1 producto (Mas <$ simbolo "+")
producto = chainl1 potencia (Por <$ (simbolo "*" +++ simbolo "·"))
potencia = do
  a <- atomo
  option a (Pot a <$> (simbolo "^" *> numero))
atomo = choice
  [ Num <$> numero
  , X <$ simbolo "x"
  , Sen <$> (simbolo "sen" *> atomo)
  , Cos <$> (simbolo "cos" *> atomo)
  , between (simbolo "(") (simbolo ")") suma
  ]

simbolo :: String -> ReadP String
simbolo s = skipSpaces *> string s

numero :: ReadP Int
numero = skipSpaces *> (read <$> munch1 isDigit)

leer :: String -> Maybe Expr
leer s = case [ e | (e, "") <- readP_to_S (suma <* skipSpaces <* eof) s ] of
  [e] -> Just e
  _   -> Nothing

-- QuickCheck
instance Arbitrary Expr where
  arbitrary = sized (\n -> expr (min n 10))
  shrink    = hijos

expr :: Int -> Gen Expr
expr 0 = oneof [Num <$> choose (0, 3), pure X]
expr n = oneof
  [ Num <$> choose (0, 3)
  , pure X
  , Mas <$> sub <*> sub
  , Por <$> sub <*> sub
  , Pot <$> sub <*> choose (1, 3)
  , Sen <$> sub
  , Cos <$> sub
  ]
  where
    sub = expr (n `div` 2)

hijos :: Expr -> [Expr]
hijos (Mas a b) = [a, b]
hijos (Por a b) = [a, b]
hijos (Pot a _) = [a]
hijos (Sen a)   = [a]
hijos (Cos a)   = [a]
hijos _         = []

parecidos :: Double -> Double -> Bool
parecidos a b = abs (a - b) <= 1e-4 * (1 + abs a + abs b)

pendiente :: Expr -> Double -> Double
pendiente e x = (valor (x + h) e - valor (x - h) e) / (2 * h)
  where
    h = 1e-6

prop_deriva :: Expr -> Property
prop_deriva e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (deriva e)) (pendiente e x))

prop_simplifica :: Expr -> Property
prop_simplifica e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (simplifica e)) (valor x e))

derivaMal :: Expr -> Expr
derivaMal (Por f g) = Por (derivaMal f) (derivaMal g)
derivaMal (Mas f g) = Mas (derivaMal f) (derivaMal g)
derivaMal e         = deriva e

prop_derivaMal :: Expr -> Property
prop_derivaMal e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (derivaMal e)) (pendiente e x))

prop_leer, prop_leer2 :: Expr -> Bool
prop_leer e  = leer (muestra e) == Just e
prop_leer2 e = leer (muestra2 e) == Just e

duales :: Double -> Expr -> (Double, Double)
duales _ (Num n)   = (fromIntegral n, 0)
duales x X         = (x, 1)
duales x (Mas a b) = (u + v, u' + v')
  where (u, u') = duales x a
        (v, v') = duales x b
duales x (Por a b) = (u * v, u' * v + u * v')
  where (u, u') = duales x a
        (v, v') = duales x b
duales x (Pot a n) = (u ^^ n, fromIntegral n * u ^^ (n - 1) * u')
  where (u, u') = duales x a
duales x (Sen a)   = (sin u, cos u * u')
  where (u, u') = duales x a
duales x (Cos a)   = (cos u, negate (sin u) * u')
  where (u, u') = duales x a

prop_duales :: Expr -> Property
prop_duales e = forAll (choose (-1, 1)) (\x -> parecidos (valor x (deriva e)) (snd (duales x e)))

-- ejercicio 3: una regla más
paso3 :: Expr -> Expr
paso3 (Mas a b) | a == b = Por (Num 2) a
paso3 e = paso e

simplifica3 :: Expr -> Expr
simplifica3 e
  | e' == e   = e
  | otherwise = simplifica3 e'
  where
    e' = paso3 e

escribe :: Testable p => p -> IO ()
escribe p = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen 1, 0), chatty = False } p
  putStr (output r)

resumen :: Testable p => String -> Int -> p -> IO ()
resumen nombre n p = do
  rs <- mapM (\s -> quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False, maxSuccess = n } p) [1 .. 50]
  putStrLn (nombre ++ ", " ++ show n ++ " pruebas: pasa con " ++ show (length (filter isSuccess rs)) ++ " semillas de 50")

main :: IO ()
main = do
  let e = Por (Pot X 2) (Sen X)
      d = deriva e
  -- apartados 1 a 4
  print e
  print (valor 1 e, sin 1)
  print d
  putStrLn (muestra d)
  mapM_ (putStrLn . muestra) (take 4 (iterate paso d))
  putStrLn (muestra (simplifica d))
  print (valor 1 d, valor 1 (simplifica d), 2 * sin 1 + cos 1)
  mapM_ (putStrLn . muestra . simplifica . deriva) [Cos X, Sen (Pot X 2), Por X X, Pot X 3]
  -- apartado 5
  escribe prop_deriva
  escribe prop_simplifica
  resumen "prop_deriva" 100 prop_deriva
  resumen "prop_simplifica" 100 prop_simplifica
  escribe prop_derivaMal
  resumen "prop_derivaMal" 100 prop_derivaMal
  resumen "prop_deriva" 10000 prop_deriva
  resumen "prop_duales" 10000 prop_duales
  let raro = Sen (Por (Pot X 2) (Pot (Pot (Num 3) 3) 3))
  print (valor 0.9 (deriva raro), snd (duales 0.9 raro), pendiente raro 0.9)
  -- A fondo
  print (leer "x^2 * sen x", leer "x^2 * sen x" == Just e)
  print (leer "x^2 *", leer "sen x^2")
  escribe prop_leer
  resumen "prop_leer" 100 prop_leer
  resumen "prop_leer2" 100 prop_leer2
  -- ejercicios
  print (deriva (Num 7), deriva (Mas X (Num 7)), simplifica (deriva (Mas X (Num 7))))
  putStrLn (muestra (simplifica3 (deriva (Por X X))))
  putStrLn (muestra2 (Mas X (Mas X X)))
  print (leer (muestra (Mas X (Mas X X))), muestra (Pot (Mas X (Num 1)) 2), muestra (Sen (Pot X 2)))
  print (fmap muestra (leer "sen (x^2)"), fmap muestra2 (leer "sen x^2"))
