-- visualizador: {"decide": true}
agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefono :: String -> [(String, String)] -> Maybe String
telefono _ [] = Nothing
telefono n ((nombre, tel) : resto)
  | n == nombre = Just tel
  | otherwise   = telefono n resto

main :: IO ()
main = print (telefono "Eva" agenda)
