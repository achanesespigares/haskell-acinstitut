-- Capítulo 24: el modelo puro del pósit (apartado 2) y los ejercicios 4 y 5.
-- Los programas con hilos están en 24-stm-a.archivos y se compilan con -threaded en las órdenes.
import Data.List (permutations, nub, sort)

data Paso = MartaLee | MartaEscribe | JoanLee | JoanEscribe deriving (Show, Eq, Ord)

paso :: (Int, Int, Int) -> Paso -> (Int, Int, Int)
paso (p, m, j) MartaLee     = (p, p, j)
paso (p, m, j) JoanLee      = (p, m, p)
paso (p, m, j) MartaEscribe = (m + 10, m, j)
paso (p, m, j) JoanEscribe  = (j + 10, m, j)

posit :: [Paso] -> Int
posit pasos = primero (foldl paso (30, 0, 0) pasos)

primero :: (Int, Int, Int) -> Int
primero (p, _, _) = p

antes :: Paso -> Paso -> [Paso] -> Bool
antes a b ps = length (takeWhile (/= a) ps) < length (takeWhile (/= b) ps)

main :: IO ()
main = do
  print (posit [MartaLee, MartaEscribe, JoanLee, JoanEscribe], posit [MartaLee, JoanLee, MartaEscribe, JoanEscribe])
  print (posit [MartaLee, JoanLee, JoanEscribe, MartaEscribe], posit [JoanLee, JoanEscribe, MartaLee, MartaEscribe])
  let ordenes = nub [ps | ps <- permutations [MartaLee, MartaEscribe, JoanLee, JoanEscribe]
                        , antes MartaLee MartaEscribe ps, antes JoanLee JoanEscribe ps]
  print (length ordenes, length (filter (\ps -> posit ps == 40) ordenes), length (filter (\ps -> posit ps == 50) ordenes))
  mapM_ (\ps -> putStrLn (show ps ++ " -> " ++ show (posit ps))) (sort ordenes)
