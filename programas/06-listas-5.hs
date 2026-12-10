cuentaA :: String -> Int
cuentaA [] = 0
cuentaA (letra : resto)
  | letra == 'a' = 1 + cuentaA resto
  | otherwise    = cuentaA resto

main :: IO ()
main = print (cuentaA "casa")
