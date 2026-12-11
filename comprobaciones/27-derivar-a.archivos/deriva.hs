import Data.Char (isDigit)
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
    m p (Mas a b) = parentesis (p > 0) (m 0 a ++ " + " ++ m 1 b)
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

main :: IO ()
main = do
  linea <- getLine
  case leer linea of
    Nothing -> putStrLn "No entiendo la expresión"
    Just e  -> putStrLn (muestra (simplifica (deriva e)))
