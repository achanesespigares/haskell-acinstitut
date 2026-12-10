-- visualizador: {"decide": true}
nota :: Double -> String
nota n
  | n >= 5    = "aprobado"
  | n >= 9    = "sobresaliente"
  | otherwise = "suspenso"

main :: IO ()
main = putStrLn (nota 9.5)
