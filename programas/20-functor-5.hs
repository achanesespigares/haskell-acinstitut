data Persona = Persona String Int
  deriving Show

nombre :: String -> Either String String
nombre s
  | null s    = Left "falta el nombre"
  | otherwise = Right s

edad :: Int -> Either String Int
edad n
  | n < 0     = Left "edad negativa"
  | otherwise = Right n

main :: IO ()
main = do
  print (Persona <$> nombre "Ana" <*> edad 30)
  print (Persona <$> nombre "" <*> edad (-1))
