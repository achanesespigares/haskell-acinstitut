apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

paises :: [(String, String)]
paises = [("Luis", "+351")]

llamarA :: String -> Maybe (String, String)
llamarA apodo = do
  nombre   <- lookup apodo apodos
  telefono <- lookup nombre agenda
  prefijo  <- lookup nombre paises
  return (prefijo, telefono)

main :: IO ()
main = do
  print (llamarA "Lu")
  print (llamarA "Anita")
