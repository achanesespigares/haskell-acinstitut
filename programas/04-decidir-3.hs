-- visualizador: {"decide": true}
clima :: Int -> String
clima grados
  | grados < 10 = "frío"
  | grados > 25 = "calor"

main :: IO ()
main = do
  putStrLn (clima 30)
  putStrLn (clima 18)
