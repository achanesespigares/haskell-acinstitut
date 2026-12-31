import Control.Exception (ArithException, evaluate, try)

-- The facts in chapter 16 and its exercises: what each expression gives, or “stops” if it opens broken.

broken :: Int
broken = 7 `div` 0

double :: Int -> Int
double x = 2 * x

myIf :: Bool -> a -> a -> a
myIf True  a _ = a
myIf False _ b = b

anyTrue :: [Bool] -> Bool
anyTrue = foldr (||) False

check :: Show a => String -> a -> IO ()
check name x = do
  r <- try (evaluate (length (show x)))
  putStrLn (name ++ ": " ++ case r of
    Left e -> "stops (" ++ show (e :: ArithException) ++ ")"
    Right _ -> show x)

main :: IO ()
main = do
  check "fst (3, broken)" (fst (3, broken))
  check "length [broken, 2]" (length [broken, 2])
  check "myIf (3 > 2) 10 broken" (myIf (3 > 2) 10 broken)
  check "seq (Just broken) 5" (seq (Just broken) 5 :: Int)
  check "seq broken 5" (seq broken 5 :: Int)
  check "0 * broken" (0 * broken)
  check "1. snd (broken, 4)" (snd (broken, 4 :: Int))
  check "1. length [broken, broken, broken]" (length [broken, broken, broken])
  check "2. null [broken]" (null [broken])
  check "3. take 1 (map double [1, 2, broken])" (take 1 (map double [1, 2, broken]))
  check "3. length (map double [1, 2, broken])" (length (map double [1, 2, broken]))
  check "3. sum (map double [1, 2, broken])" (sum (map double [1, 2, broken]))
  check "4. anyTrue [3 > 2, broken == 0]" (anyTrue [3 > 2, broken == 0])
  check "4. anyTrue [broken == 0, 3 > 2]" (anyTrue [broken == 0, 3 > 2])
  check "5. seq (broken, 1) 5" (seq (broken, 1 :: Int) 5 :: Int)
  check "5. seq [broken] 5" (seq [broken] 5 :: Int)
  check "5. seq (broken + 1) 5" (seq (broken + 1) 5 :: Int)
