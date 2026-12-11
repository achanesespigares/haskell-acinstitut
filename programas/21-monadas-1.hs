apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefonoDe :: String -> Maybe String
telefonoDe apodo = lookup apodo apodos >>= \nombre -> lookup nombre agenda

main :: IO ()
main = do
  print (telefonoDe "Lu")
  print (telefonoDe "Pepe")
