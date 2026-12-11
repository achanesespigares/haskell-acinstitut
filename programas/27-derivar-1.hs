data Expr
  = Num Int
  | X
  | Mas Expr Expr
  | Por Expr Expr
  | Pot Expr Int
  | Sen Expr
  | Cos Expr
  deriving (Show, Eq)

deriva :: Expr -> Expr
deriva (Num _)   = Num 0
deriva X         = Num 1
deriva (Mas f g) = Mas (deriva f) (deriva g)
deriva (Por f g) = Mas (Por (deriva f) g) (Por f (deriva g))
deriva (Pot f n) = Por (Por (Num n) (Pot f (n - 1))) (deriva f)
deriva (Sen f)   = Por (Cos f) (deriva f)
deriva (Cos f)   = Por (Por (Num (-1)) (Sen f)) (deriva f)

main :: IO ()
main = print (deriva (Por X X))
