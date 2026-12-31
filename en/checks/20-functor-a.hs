-- What chapter 20 says and no viewer shows: Either, the fmap fst from 15, the
-- lists and maps of section 1, pure, the combinations of section 6, what is still missing and exercises 1, 2, 3 (fixed),
-- 4, 5, 6, 7 and 8. Exercise 4 reads the line in 20-functor-a.entrada.
import qualified Data.Map as Map
import Data.Char (toUpper)

data Card = Card String Int String
  deriving Show

data Pair a = Pair a a
  deriving Show

instance Functor Pair where
  fmap f (Pair x y) = Pair (f y) (f x)

name :: String -> Either String String
name s
  | null s    = Left "name missing"
  | otherwise = Right s

age :: Int -> Either String Int
age n
  | n < 0     = Left "negative age"
  | otherwise = Right n

email :: String -> Either String String
email s
  | '@' `elem` s = Right s
  | otherwise    = Left "email without @"

doubleIfAny :: Maybe Int -> Maybe Int
doubleIfAny = fmap (* 2)

nicknames, contacts :: [(String, String)]
nicknames = [("Pepe", "José")]
contacts  = [("José", "600 111 222")]

main :: IO ()
main = do
  print (fmap (+ 1) (Right 5 :: Either String Int))
  print (fmap (+ 1) (Left "no data" :: Either String Int))
  print (fmap (* 2) [1, 2, 3 :: Int])
  print (fmap fst (Just ("the", 2 :: Int)), fmap fst (Nothing :: Maybe (String, Int)))
  print (fmap (* 2) (Map.fromList [("bread", 1), ("wine", 3 :: Int)]))
  print (pure 5 :: Maybe Int, pure 5 :: [Int], pure 5 :: Either String Int)
  print ([(+ 1), (* 2)] <*> [10, 20 :: Int])
  print (fmap (\n -> lookup n contacts) (lookup "Pepe" nicknames))
  print (doubleIfAny (Just 4), doubleIfAny Nothing)
  print ((+) <$> Just 3 <*> Just (4 :: Int))
  line <- fmap (map toUpper) getLine
  putStrLn line
  print ((,) <$> "ab" <*> [1, 2 :: Int])
  print (Card <$> name "Ana" <*> age 30 <*> email "ana.example.com")
  print (Card <$> name "Ana" <*> age 30 <*> email "ana@example.com")
  print (fmap id (Pair 1 2 :: Pair Int), id (Pair 1 2 :: Pair Int))
  print (fmap (+ 1) (* 2) (5 :: Int))
