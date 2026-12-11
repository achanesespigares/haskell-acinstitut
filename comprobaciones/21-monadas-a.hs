-- Lo que cuenta el capítulo 21 y no sale en ningún visualizador: la bolsa dentro de la bolsa y join
-- (apartado 5), las listas (apartado 6) y los ejercicios 1, 2, 3, 5, 6 y 8.
import Control.Monad (join)

apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefonoDe :: String -> Maybe String
telefonoDe apodo = join (fmap (\nombre -> lookup nombre agenda) (lookup apodo apodos))

mitad :: Int -> Maybe Int
mitad n
  | even n    = Just (n `div` 2)
  | otherwise = Nothing

positivo :: Int -> Maybe Int
positivo x = if x > 0 then Just x else Nothing

main :: IO ()
main = do
  print (fmap (\nombre -> lookup nombre agenda) (lookup "Lu" apodos))
  print (join (Just (Just 5 :: Maybe Int)), join (Just (Nothing :: Maybe Int)))
  print (lookup "Lu" apodos >>= \nombre -> lookup nombre agenda)
  print (fmap length (Just "hola"), Just "hola" >>= \x -> return (length x))
  print (do { n <- [1, 2 :: Int]; c <- "ab"; return (n, c) })
  print [(n, c) | n <- [1, 2 :: Int], c <- "ab"]
  print (Just 3 >>= \x -> Just (x + 1 :: Int), Nothing >>= \x -> Just (x + 1 :: Int))
  print (Just 20 >>= mitad >>= mitad >>= mitad, Just 20 >>= mitad >>= mitad)
  print (Just 2 >>= \x -> Just 3 >>= \y -> return (x * y :: Int))
  print (do { x <- [1, 2, 3 :: Int]; y <- [x, 10 * x]; return y })
  print [y | x <- [1, 2, 3 :: Int], y <- [x, 10 * x]]
  print (telefonoDe "Lu", telefonoDe "Pepe")
  print (join [[1, 2], [3 :: Int]])
  print (mapM positivo [3, 1, 2], mapM positivo [3, -1, 2])
