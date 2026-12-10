-- visualizador: {"decide": true}
medalla :: Int -> String
medalla 1 = "oro"
medalla 2 = "plata"
medalla 3 = "bronce"
medalla _ = "nada"

main :: IO ()
main = do
  putStrLn (medalla 2)
  putStrLn (medalla 7)
