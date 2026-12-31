import Control.DeepSeq (force)
import Control.Exception (ArithException, evaluate, try)
import Data.List (foldl')
import qualified Data.Map as ML
import qualified Data.Map.Strict as MS

-- The exercises of chapter 18: what each expression gives, or “stops” if it opens broken.

broken :: Int
broken = 7 `div` 0

count :: Int -> [a] -> Int
count !n []       = n
count !n (_ : xs) = count (n + 1) xs

addUpSeq :: Int -> [Int] -> Int
addUpSeq acc []       = acc
addUpSeq acc (x : xs) = let acc' = acc + x in seq acc' (addUpSeq acc' xs)

minMax :: [Int] -> (Int, Int)
minMax (x : xs) = foldl' step (x, x) xs
  where
    step (!a, !b) y = (min a y, max b y)

check :: Show a => String -> a -> IO ()
check name x = do
  r <- try (evaluate (length (show x)))
  putStrLn (name ++ ": " ++ case r of
    Left e -> "stops (" ++ show (e :: ArithException) ++ ")"
    Right _ -> show x)

main :: IO ()
main = do
  print (count 0 "word", addUpSeq 0 [12, 7, 30, 5], minMax [3, 1, 4, 1, 5, 9, 2, 6])
  check "5. Data.Map: size (fromList [(a, broken)])" (ML.size (ML.fromList [("a", broken)]))
  check "5. Data.Map.Strict: size (fromList [(a, broken)])" (MS.size (MS.fromList [("a", broken)]))
  check "seq [broken] 5" (seq [broken] (5 :: Int))
  check "force [broken] `seq` 5" (force [broken] `seq` (5 :: Int))
  check "6. seq (Just broken) 5" (seq (Just broken) (5 :: Int))
  check "6. force (Just broken) `seq` 5" (force (Just broken) `seq` (5 :: Int))
  check "6. force (3, [1, 2]) `seq` 5" (force (3 :: Int, [1, 2 :: Int]) `seq` (5 :: Int))
