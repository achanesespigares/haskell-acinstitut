-- visualizador: {"decide": true}
gana :: String -> String -> Bool
gana "piedra" "tijera" = True
gana "tijera" "papel"  = True
gana "papel"  "piedra" = True
gana _        _        = False

main :: IO ()
main = do
  print (gana "tijera" "papel")
  print (gana "papel" "papel")
