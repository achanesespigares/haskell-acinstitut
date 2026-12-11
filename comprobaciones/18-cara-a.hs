import Control.DeepSeq (force)
import Control.Exception (ArithException, evaluate, try)
import Data.List (foldl')
import qualified Data.Map as ML
import qualified Data.Map.Strict as MS

-- Los ejercicios del capítulo 18: lo que da cada cuenta, o «se para» si abre roto.

roto :: Int
roto = 7 `div` 0

cuenta :: Int -> [a] -> Int
cuenta !n []       = n
cuenta !n (_ : xs) = cuenta (n + 1) xs

sumaSeq :: Int -> [Int] -> Int
sumaSeq acc []       = acc
sumaSeq acc (x : xs) = let acc' = acc + x in seq acc' (sumaSeq acc' xs)

minMax :: [Int] -> (Int, Int)
minMax (x : xs) = foldl' paso (x, x) xs
  where
    paso (!a, !b) y = (min a y, max b y)

prueba :: Show a => String -> a -> IO ()
prueba nombre x = do
  r <- try (evaluate (length (show x)))
  putStrLn (nombre ++ ": " ++ case r of
    Left e -> "se para (" ++ show (e :: ArithException) ++ ")"
    Right _ -> show x)

main :: IO ()
main = do
  print (cuenta 0 "hola", sumaSeq 0 [12, 7, 30, 5], minMax [3, 1, 4, 1, 5, 9, 2, 6])
  prueba "5. Data.Map: size (fromList [(a, roto)])" (ML.size (ML.fromList [("a", roto)]))
  prueba "5. Data.Map.Strict: size (fromList [(a, roto)])" (MS.size (MS.fromList [("a", roto)]))
  prueba "seq [roto] 5" (seq [roto] (5 :: Int))
  prueba "force [roto] `seq` 5" (force [roto] `seq` (5 :: Int))
  prueba "6. seq (Just roto) 5" (seq (Just roto) (5 :: Int))
  prueba "6. force (Just roto) `seq` 5" (force (Just roto) `seq` (5 :: Int))
  prueba "6. force (3, [1, 2]) `seq` 5" (force (3 :: Int, [1, 2 :: Int]) `seq` (5 :: Int))
