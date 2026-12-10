apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

telefonoDe :: String -> Maybe String
telefonoDe apodo = case lookup apodo apodos of
  Nothing     -> Nothing
  Just nombre -> lookup nombre agenda

main :: IO ()
main = print (telefonoDe "Lu")
