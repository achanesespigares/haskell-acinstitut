data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)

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

main :: IO ()
main = print (simplifica (Por (Num 1) (Pot X 1)))
