import Data.Char (isDigit)
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)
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
    m p (Add a b) = parens (p > 0) (m 0 a ++ " + " ++ m 0 b)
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

-- the In depth: pretty with parentheses on the right of the sum
pretty2 :: Expr -> String
pretty2 = m 0
  where
    m :: Int -> Expr -> String
    m _ (Num n)   = if n < 0 then "(" ++ show n ++ ")" else show n
    m _ X         = "x"
    m p (Add a b) = parens (p > 0) (m 0 a ++ " + " ++ m 1 b)
    m p (Mul a b) = parens (p > 1) (m 1 a ++ " · " ++ m 2 b)
    m p (Pow a n) = parens (p > 2) (m 3 a ++ "^" ++ show n)
    m p (Sin a)   = parens (p > 2) ("sin " ++ m 3 a)
    m p (Cos a)   = parens (p > 2) ("cos " ++ m 3 a)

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

-- QuickCheck
instance Arbitrary Expr where
  arbitrary = sized (\n -> expr (min n 10))
  shrink    = children

expr :: Int -> Gen Expr
expr 0 = oneof [Num <$> choose (0, 3), pure X]
expr n = oneof
  [ Num <$> choose (0, 3)
  , pure X
  , Add <$> sub <*> sub
  , Mul <$> sub <*> sub
  , Pow <$> sub <*> choose (1, 3)
  , Sin <$> sub
  , Cos <$> sub
  ]
  where
    sub = expr (n `div` 2)

children :: Expr -> [Expr]
children (Add a b) = [a, b]
children (Mul a b) = [a, b]
children (Pow a _) = [a]
children (Sin a)   = [a]
children (Cos a)   = [a]
children _         = []

close :: Double -> Double -> Bool
close a b = abs (a - b) <= 1e-4 * (1 + abs a + abs b)

slope :: Expr -> Double -> Double
slope e x = (value (x + h) e - value (x - h) e) / (2 * h)
  where
    h = 1e-6

prop_diff :: Expr -> Property
prop_diff e = forAll (choose (-1, 1)) (\x -> close (value x (diff e)) (slope e x))

prop_simplify :: Expr -> Property
prop_simplify e = forAll (choose (-1, 1)) (\x -> close (value x (simplify e)) (value x e))

badDiff :: Expr -> Expr
badDiff (Mul f g) = Mul (badDiff f) (badDiff g)
badDiff (Add f g) = Add (badDiff f) (badDiff g)
badDiff e         = diff e

prop_badDiff :: Expr -> Property
prop_badDiff e = forAll (choose (-1, 1)) (\x -> close (value x (badDiff e)) (slope e x))

prop_parse, prop_parse2 :: Expr -> Bool
prop_parse e  = parseExpr (pretty e) == Just e
prop_parse2 e = parseExpr (pretty2 e) == Just e

dual :: Double -> Expr -> (Double, Double)
dual _ (Num n)   = (fromIntegral n, 0)
dual x X         = (x, 1)
dual x (Add a b) = (u + v, u' + v')
  where (u, u') = dual x a
        (v, v') = dual x b
dual x (Mul a b) = (u * v, u' * v + u * v')
  where (u, u') = dual x a
        (v, v') = dual x b
dual x (Pow a n) = (u ^^ n, fromIntegral n * u ^^ (n - 1) * u')
  where (u, u') = dual x a
dual x (Sin a)   = (sin u, cos u * u')
  where (u, u') = dual x a
dual x (Cos a)   = (cos u, negate (sin u) * u')
  where (u, u') = dual x a

prop_dual :: Expr -> Property
prop_dual e = forAll (choose (-1, 1)) (\x -> close (value x (diff e)) (snd (dual x e)))

-- exercise 3: one more rule
step3 :: Expr -> Expr
step3 (Add a b) | a == b = Mul (Num 2) a
step3 e = step e

simplify3 :: Expr -> Expr
simplify3 e
  | e' == e   = e
  | otherwise = simplify3 e'
  where
    e' = step3 e

report :: Testable p => p -> IO ()
report p = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen 1, 0), chatty = False } p
  putStr (output r)

summary :: Testable p => String -> Int -> p -> IO ()
summary name n p = do
  rs <- mapM (\s -> quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False, maxSuccess = n } p) [1 .. 50]
  putStrLn (name ++ ", " ++ show n ++ " tests: passes with " ++ show (length (filter isSuccess rs)) ++ " seeds out of 50")

main :: IO ()
main = do
  let e = Mul (Pow X 2) (Sin X)
      d = diff e
  -- sections 1 to 4
  print e
  print (value 1 e, sin 1)
  print d
  putStrLn (pretty d)
  mapM_ (putStrLn . pretty) (take 4 (iterate step d))
  putStrLn (pretty (simplify d))
  print (value 1 d, value 1 (simplify d), 2 * sin 1 + cos 1)
  mapM_ (putStrLn . pretty . simplify . diff) [Cos X, Sin (Pow X 2), Mul X X, Pow X 3]
  -- section 5
  report prop_diff
  report prop_simplify
  summary "prop_diff" 100 prop_diff
  summary "prop_simplify" 100 prop_simplify
  report prop_badDiff
  summary "prop_badDiff" 100 prop_badDiff
  summary "prop_diff" 10000 prop_diff
  summary "prop_dual" 10000 prop_dual
  let odd = Sin (Mul (Pow X 2) (Pow (Pow (Num 3) 3) 3))
  print (value 0.9 (diff odd), snd (dual 0.9 odd), slope odd 0.9)
  -- In depth
  print (parseExpr "x^2 * sin x", parseExpr "x^2 * sin x" == Just e)
  print (parseExpr "x^2 *", parseExpr "sin x^2")
  report prop_parse
  summary "prop_parse" 100 prop_parse
  summary "prop_parse2" 100 prop_parse2
  -- exercises
  print (diff (Num 7), diff (Add X (Num 7)), simplify (diff (Add X (Num 7))))
  putStrLn (pretty (simplify3 (diff (Mul X X))))
  putStrLn (pretty2 (Add X (Add X X)))
  print (parseExpr (pretty (Add X (Add X X))), pretty (Pow (Add X (Num 1)) 2), pretty (Sin (Pow X 2)))
  print (fmap pretty (parseExpr "sin (x^2)"), fmap pretty2 (parseExpr "sin x^2"))
