data Paso = MartaLee | MartaEscribe | JoanLee | JoanEscribe

-- el pósit, lo que ha leído Marta y lo que ha leído Joan
paso :: (Int, Int, Int) -> Paso -> (Int, Int, Int)
paso (p, m, j) MartaLee     = (p, p, j)
paso (p, m, j) JoanLee      = (p, m, p)
paso (p, m, j) MartaEscribe = (m + 10, m, j)
paso (p, m, j) JoanEscribe  = (j + 10, m, j)

posit :: [Paso] -> Int
posit pasos = primero (foldl paso (30, 0, 0) pasos)

primero :: (Int, Int, Int) -> Int
primero (p, _, _) = p

main :: IO ()
main = print (posit [MartaLee, MartaEscribe, JoanLee, JoanEscribe], posit [MartaLee, JoanLee, MartaEscribe, JoanEscribe])
