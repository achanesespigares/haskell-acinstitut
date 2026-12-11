import Control.Exception (ArithException, evaluate, try)

-- Los datos del capítulo 16 y sus ejercicios: lo que da cada cuenta, o «se para» si abre roto.

roto :: Int
roto = 7 `div` 0

doble :: Int -> Int
doble x = 2 * x

si :: Bool -> a -> a -> a
si True  a _ = a
si False _ b = b

cualquiera :: [Bool] -> Bool
cualquiera = foldr (||) False

prueba :: Show a => String -> a -> IO ()
prueba nombre x = do
  r <- try (evaluate (length (show x)))
  putStrLn (nombre ++ ": " ++ case r of
    Left e -> "se para (" ++ show (e :: ArithException) ++ ")"
    Right _ -> show x)

main :: IO ()
main = do
  prueba "fst (3, roto)" (fst (3, roto))
  prueba "length [roto, 2]" (length [roto, 2])
  prueba "si (3 > 2) 10 roto" (si (3 > 2) 10 roto)
  prueba "seq (Just roto) 5" (seq (Just roto) 5 :: Int)
  prueba "seq roto 5" (seq roto 5 :: Int)
  prueba "0 * roto" (0 * roto)
  prueba "1. snd (roto, 4)" (snd (roto, 4 :: Int))
  prueba "1. length [roto, roto, roto]" (length [roto, roto, roto])
  prueba "2. null [roto]" (null [roto])
  prueba "3. take 1 (map doble [1, 2, roto])" (take 1 (map doble [1, 2, roto]))
  prueba "3. length (map doble [1, 2, roto])" (length (map doble [1, 2, roto]))
  prueba "3. sum (map doble [1, 2, roto])" (sum (map doble [1, 2, roto]))
  prueba "4. cualquiera [3 > 2, roto == 0]" (cualquiera [3 > 2, roto == 0])
  prueba "4. cualquiera [roto == 0, 3 > 2]" (cualquiera [roto == 0, 3 > 2])
  prueba "5. seq (roto, 1) 5" (seq (roto, 1 :: Int) 5 :: Int)
  prueba "5. seq [roto] 5" (seq [roto] 5 :: Int)
  prueba "5. seq (roto + 1) 5" (seq (roto + 1) 5 :: Int)
