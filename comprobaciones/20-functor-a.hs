-- Lo que cuenta el capítulo 20 y no sale en ningún visualizador: el Either, el fmap fst del 15, las
-- listas y los mapas del apartado 1, pure, las combinaciones del apartado 6, la grieta y los ejercicios 1, 2, 3 (arreglado),
-- 4, 5, 6, 7 y 8. El ejercicio 4 lee la línea de 20-functor-a.entrada.
import qualified Data.Map as Map
import Data.Char (toUpper)

data Ficha = Ficha String Int String
  deriving Show

data Par a = Par a a
  deriving Show

instance Functor Par where
  fmap f (Par x y) = Par (f y) (f x)

nombre :: String -> Either String String
nombre s
  | null s    = Left "falta el nombre"
  | otherwise = Right s

edad :: Int -> Either String Int
edad n
  | n < 0     = Left "edad negativa"
  | otherwise = Right n

correo :: String -> Either String String
correo s
  | '@' `elem` s = Right s
  | otherwise    = Left "correo sin @"

doblaSiHay :: Maybe Int -> Maybe Int
doblaSiHay = fmap (* 2)

apodos, agenda :: [(String, String)]
apodos = [("Pepe", "José")]
agenda = [("José", "600 111 222")]

main :: IO ()
main = do
  print (fmap (+ 1) (Right 5 :: Either String Int))
  print (fmap (+ 1) (Left "sin datos" :: Either String Int))
  print (fmap (* 2) [1, 2, 3 :: Int])
  print (fmap fst (Just ("la", 2 :: Int)), fmap fst (Nothing :: Maybe (String, Int)))
  print (fmap (* 2) (Map.fromList [("pan", 1), ("vino", 3 :: Int)]))
  print (pure 5 :: Maybe Int, pure 5 :: [Int], pure 5 :: Either String Int)
  print ([(+ 1), (* 2)] <*> [10, 20 :: Int])
  print (fmap (\n -> lookup n agenda) (lookup "Pepe" apodos))
  print (doblaSiHay (Just 4), doblaSiHay Nothing)
  print ((+) <$> Just 3 <*> Just (4 :: Int))
  linea <- fmap (map toUpper) getLine
  putStrLn linea
  print ((,) <$> "ab" <*> [1, 2 :: Int])
  print (Ficha <$> nombre "Ana" <*> edad 30 <*> correo "ana.es")
  print (Ficha <$> nombre "Ana" <*> edad 30 <*> correo "ana@mail.es")
  print (fmap id (Par 1 2 :: Par Int), id (Par 1 2 :: Par Int))
  print (fmap (+ 1) (* 2) (5 :: Int))
