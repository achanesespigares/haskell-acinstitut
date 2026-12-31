import Data.Maybe (fromMaybe, catMaybes)

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

nicknames :: [(String, String)]
nicknames = [("Lu", "Luis"), ("Anita", "Ana")]

phone :: String -> [(String, String)] -> Maybe String
phone _ [] = Nothing
phone n ((name, tel) : rest)
  | n == name = Just tel
  | otherwise = phone n rest

first :: [Int] -> Maybe Int
first []      = Nothing
first (x : _) = Just x

divide :: Int -> Int -> Either String Int
divide _ 0 = Left "can't divide by 0"
divide a b = Right (a `div` b)

data TrafficLight = Red | Yellow | Green
  deriving Show

phoneOf :: String -> Maybe String
phoneOf nickname = case lookup nickname nicknames of
  Nothing   -> Nothing
  Just name -> lookup name contacts

lastOne :: [Int] -> Maybe Int
lastOne []       = Nothing
lastOne [x]      = Just x
lastOne (_ : xs) = lastOne xs

root :: Double -> Maybe Double
root x
  | x < 0     = Nothing
  | otherwise = Just (sqrt x)

position :: Char -> String -> Maybe Int
position _ [] = Nothing
position c (x : xs)
  | c == x    = Just 0
  | otherwise = case position c xs of
      Nothing -> Nothing
      Just p  -> Just (p + 1)

greeting :: Maybe String -> String
greeting = maybe "Hello, stranger" (\n -> "Hello, " ++ n)

age :: Int -> Either String Int
age n
  | n < 0     = Left "negative"
  | n > 130   = Left "too big"
  | otherwise = Right n

onlyJusts :: [Maybe Int] -> [Int]
onlyJusts []             = []
onlyJusts (Nothing : ms) = onlyJusts ms
onlyJusts (Just x : ms)  = x : onlyJusts ms

chain :: Maybe a -> (a -> Maybe b) -> Maybe b
chain Nothing  _ = Nothing
chain (Just x) f = f x

phoneOf' :: String -> Maybe String
phoneOf' nickname = chain (lookup nickname nicknames) (\name -> lookup name contacts)

main :: IO ()
main = do
  print (phone "Eva" contacts, phone "Luis" contacts, lookup "Luis" contacts == phone "Luis" contacts)
  print (fromMaybe "not found" (lookup "Eva" contacts), maybe "not found" (\t -> "call " ++ t) (lookup "Ana" contacts))
  print (map first [[3, 1], [], [7]])
  print (map (divide 12) [4, 0, 5], either length (* 10) (divide 12 0), either length (* 10) (divide 12 4))
  print ([Nothing] ++ map Just [False, True], length ([Left b | b <- [False, True]] ++ [Right s | s <- [Red, Yellow, Green]]))
  print (phoneOf "Lu", phoneOf "Anita", phoneOf "Pepe")
  print (lastOne [3, 1, 7], lastOne [], root 9, root (-4))
  print (position 'l' "hello", position 'z' "hello")
  print (greeting (Just "Ana"), greeting Nothing)
  print (map age [-3, 200, 17])
  print (length ([Nothing] ++ map Just ([Nothing] ++ map Just [False, True])), length [Left b | b <- [False, True]] + length [Right b | b <- [False, True]])
  print (onlyJusts [Just 3, Nothing, Just 7], catMaybes [Just 3, Nothing, Just 7])
  print (map phoneOf' ["Lu", "Anita", "Pepe"] == map phoneOf ["Lu", "Anita", "Pepe"])
