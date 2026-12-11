capicua :: String -> Bool
capicua p = p == reverse p

main :: IO ()
main = do
  palabra <- getLine
  print (capicua palabra)
