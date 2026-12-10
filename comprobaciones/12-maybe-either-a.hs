import Data.Maybe (fromMaybe, catMaybes)

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

apodos :: [(String, String)]
apodos = [("Lu", "Luis"), ("Anita", "Ana")]

telefono :: String -> [(String, String)] -> Maybe String
telefono _ [] = Nothing
telefono n ((nombre, tel) : resto)
  | n == nombre = Just tel
  | otherwise   = telefono n resto

primero :: [Int] -> Maybe Int
primero []      = Nothing
primero (x : _) = Just x

divide :: Int -> Int -> Either String Int
divide _ 0 = Left "no se divide entre 0"
divide a b = Right (a `div` b)

data Semaforo = Rojo | Ambar | Verde
  deriving Show

telefonoDe :: String -> Maybe String
telefonoDe apodo = case lookup apodo apodos of
  Nothing     -> Nothing
  Just nombre -> lookup nombre agenda

ultimo :: [Int] -> Maybe Int
ultimo []       = Nothing
ultimo [x]      = Just x
ultimo (_ : xs) = ultimo xs

raiz :: Double -> Maybe Double
raiz x
  | x < 0     = Nothing
  | otherwise = Just (sqrt x)

posicion :: Char -> String -> Maybe Int
posicion _ [] = Nothing
posicion c (x : xs)
  | c == x    = Just 0
  | otherwise = case posicion c xs of
      Nothing -> Nothing
      Just p  -> Just (p + 1)

saludo :: Maybe String -> String
saludo = maybe "Hola, desconocido" (\n -> "Hola, " ++ n)

edad :: Int -> Either String Int
edad n
  | n < 0     = Left "negativa"
  | n > 130   = Left "demasiado grande"
  | otherwise = Right n

soloJust :: [Maybe Int] -> [Int]
soloJust []             = []
soloJust (Nothing : ms) = soloJust ms
soloJust (Just x : ms)  = x : soloJust ms

encadena :: Maybe a -> (a -> Maybe b) -> Maybe b
encadena Nothing  _ = Nothing
encadena (Just x) f = f x

telefonoDe' :: String -> Maybe String
telefonoDe' apodo = encadena (lookup apodo apodos) (\nombre -> lookup nombre agenda)

main :: IO ()
main = do
  print (telefono "Eva" agenda, telefono "Luis" agenda, lookup "Luis" agenda == telefono "Luis" agenda)
  print (fromMaybe "no está" (lookup "Eva" agenda), maybe "no está" (\t -> "llama al " ++ t) (lookup "Ana" agenda))
  print (map primero [[3, 1], [], [7]])
  print (map (divide 12) [4, 0, 5], either length (* 10) (divide 12 0), either length (* 10) (divide 12 4))
  print ([Nothing] ++ map Just [False, True], length ([Left b | b <- [False, True]] ++ [Right s | s <- [Rojo, Ambar, Verde]]))
  print (telefonoDe "Lu", telefonoDe "Anita", telefonoDe "Pepe")
  print (ultimo [3, 1, 7], ultimo [], raiz 9, raiz (-4))
  print (posicion 'l' "hola", posicion 'z' "hola")
  print (saludo (Just "Ana"), saludo Nothing)
  print (map edad [-3, 200, 17])
  print (length ([Nothing] ++ map Just ([Nothing] ++ map Just [False, True])), length [Left b | b <- [False, True]] + length [Right b | b <- [False, True]])
  print (soloJust [Just 3, Nothing, Just 7], catMaybes [Just 3, Nothing, Just 7])
  print (map telefonoDe' ["Lu", "Anita", "Pepe"] == map telefonoDe ["Lu", "Anita", "Pepe"])
