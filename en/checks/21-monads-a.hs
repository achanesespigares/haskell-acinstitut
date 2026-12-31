-- What chapter 21 says and no viewer shows: the bag inside the bag and join
-- (section 5), lists (section 6) and exercises 1, 2, 3, 5, 6 and 8.
import Control.Monad (join)

nicknames :: [(String, String)]
nicknames = [("Lu", "Luis"), ("Anita", "Ana")]

contacts :: [(String, String)]
contacts = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

phoneOf :: String -> Maybe String
phoneOf nickname = join (fmap (\name -> lookup name contacts) (lookup nickname nicknames))

half :: Int -> Maybe Int
half n
  | even n    = Just (n `div` 2)
  | otherwise = Nothing

positive :: Int -> Maybe Int
positive x = if x > 0 then Just x else Nothing

main :: IO ()
main = do
  print (fmap (\name -> lookup name contacts) (lookup "Lu" nicknames))
  print (join (Just (Just 5 :: Maybe Int)), join (Just (Nothing :: Maybe Int)))
  print (lookup "Lu" nicknames >>= \name -> lookup name contacts)
  print (fmap length (Just "hello"), Just "hello" >>= \x -> return (length x))
  print (do { n <- [1, 2 :: Int]; c <- "ab"; return (n, c) })
  print [(n, c) | n <- [1, 2 :: Int], c <- "ab"]
  print (Just 3 >>= \x -> Just (x + 1 :: Int), Nothing >>= \x -> Just (x + 1 :: Int))
  print (Just 20 >>= half >>= half >>= half, Just 20 >>= half >>= half)
  print (Just 2 >>= \x -> Just 3 >>= \y -> return (x * y :: Int))
  print (do { x <- [1, 2, 3 :: Int]; y <- [x, 10 * x]; return y })
  print [y | x <- [1, 2, 3 :: Int], y <- [x, 10 * x]]
  print (phoneOf "Lu", phoneOf "Pepe")
  print (join [[1, 2], [3 :: Int]])
  print (mapM positive [3, 1, 2], mapM positive [3, -1, 2])
