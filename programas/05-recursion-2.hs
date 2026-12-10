-- visualizador: {"calla": ["div"]}
cifras :: Int -> Int
cifras n
  | n < 10    = 1
  | otherwise = 1 + cifras (n `div` 10)

main :: IO ()
main = print (cifras 2026)
