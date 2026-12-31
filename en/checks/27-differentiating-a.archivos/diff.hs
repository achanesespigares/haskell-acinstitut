import Data.Char (isDigit)
import Text.ParserCombinators.ReadP

data Expr
  = Num Int
  | X
  | Add Expr Expr
  | Mul Expr Expr
  | Pow Expr Int
  | Sin Expr
  | Cos Expr
  deriving (Show, Eq)

value :: Double -> Expr -> Double
value _ (Num n)   = fromIntegral n
value x X         = x
value x (Add a b) = value x a + value x b
value x (Mul a b) = value x a * value x b
value x (Pow a n) = value x a ^^ n
value x (Sin a)   = sin (value x a)
value x (Cos a)   = cos (value x a)

diff :: Expr -> Expr
diff (Num _)   = Num 0
diff X         = Num 1
diff (Add f g) = Add (diff f) (diff g)
diff (Mul f g) = Add (Mul (diff f) g) (Mul f (diff g))
diff (Pow f n) = Mul (Mul (Num n) (Pow f (n - 1))) (diff f)
diff (Sin f)   = Mul (Cos f) (diff f)
diff (Cos f)   = Mul (Mul (Num (-1)) (Sin f)) (diff f)

pretty :: Expr -> String
pretty = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Add a b) = parens (p > 0) (m 0 a ++ " + " ++ m 1 b)
    m p (Mul a b) = parens (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pow a n) = parens (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sin a)   = parens (p > 2) ("sin " ++ m 3 a)
    m p (Cos a)   = parens (p > 2) ("cos " ++ m 3 a)

parens :: Bool -> String -> String
parens True s  = "(" ++ s ++ ")"
parens False s = s

step :: Expr -> Expr
step (Add (Num 0) b)       = b
step (Add a (Num 0))       = a
step (Add (Num m) (Num n)) = Num (m + n)
step (Mul (Num 0) _)       = Num 0
step (Mul _ (Num 0))       = Num 0
step (Mul (Num 1) b)       = b
step (Mul a (Num 1))       = a
step (Mul (Num m) (Num n)) = Num (m * n)
step (Pow _ 0)             = Num 1
step (Pow a 1)             = a
step (Add a b)             = Add (step a) (step b)
step (Mul a b)             = Mul (step a) (step b)
step (Pow a n)             = Pow (step a) n
step (Sin a)               = Sin (step a)
step (Cos a)               = Cos (step a)
step e                     = e

simplify :: Expr -> Expr
simplify e
  | e' == e   = e
  | otherwise = simplify e'
  where
    e' = step e

sumExpr, productExpr, powerExpr, atom :: ReadP Expr
sumExpr     = chainl1 productExpr (Add <$ symbol "+")
productExpr = chainl1 powerExpr (Mul <$ (symbol "*" +++ symbol "·"))
powerExpr   = do
  a <- atom
  option a (Pow a <$> (symbol "^" *> number))
atom = choice
  [ Num <$> number
  , X <$ symbol "x"
  , Sin <$> (symbol "sin" *> atom)
  , Cos <$> (symbol "cos" *> atom)
  , between (symbol "(") (symbol ")") sumExpr
  ]

symbol :: String -> ReadP String
symbol s = skipSpaces *> string s

number :: ReadP Int
number = skipSpaces *> (read <$> munch1 isDigit)

parseExpr :: String -> Maybe Expr
parseExpr s = case [ e | (e, "") <- readP_to_S (sumExpr <* skipSpaces <* eof) s ] of
  [e] -> Just e
  _   -> Nothing

main :: IO ()
main = do
  line <- getLine
  case parseExpr line of
    Nothing -> putStrLn "I don't understand the expression"
    Just e  -> putStrLn (pretty (simplify (diff e)))
