import Data.List (sort)

data Tree a = Empty | Node (Tree a) a (Tree a)

instance Foldable Tree where
  foldr _ z Empty        = z
  foldr f z (Node l x r) = foldr f (f x (foldr f z r)) l

insert :: Ord a => a -> Tree a -> Tree a
insert x Empty = Node Empty x Empty
insert x (Node l y r)
  | x < y     = Node (insert x l) y r
  | x > y     = Node l y (insert x r)
  | otherwise = Node l y r

members :: Tree Int
members = Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)

data Fraction = Fraction Int Int

instance Eq Fraction where
  Fraction a b == Fraction c d = a * d == b * c

instance Show Fraction where
  show (Fraction a b) = show a ++ "/" ++ show b

instance Ord Fraction where
  compare (Fraction a b) (Fraction c d) = compare (a * d) (b * c)

data FractionD = FractionD Int Int
  deriving (Eq, Show)

data Shape = Circle Double | Rectangle Double Double

data Segment = Segment Double Double

data Box = Box Double Double Double

class Measurable a where
  measure :: a -> Double
  big :: a -> Bool
  big x = measure x > 10

instance Measurable Shape where
  measure (Circle r)      = pi * r * r
  measure (Rectangle b h) = b * h

instance Measurable Segment where
  measure (Segment a b) = abs (b - a)

instance Measurable Box where
  measure (Box a b c) = a * b * c

data TrafficLight = Red | Yellow | Green

instance Show TrafficLight where
  show Red    = "red"
  show Yellow = "yellow"
  show Green  = "green"

data Angle = Degrees Int

instance Eq Angle where
  Degrees a == Degrees b = a `mod` 360 == b `mod` 360

largest :: Ord a => [a] -> Maybe a
largest []       = Nothing
largest (x : xs) = case largest xs of
  Nothing -> Just x
  Just m  -> Just (max x m)

main :: IO ()
main = do
  print (foldr (:) [] (insert "Eva" (Node Empty "Luis" Empty)), foldr (:) [] (foldr insert Empty [3, 1, 2 :: Int]))
  print (FractionD 1 2 == FractionD 2 4, FractionD 3 4)
  print (Fraction 1 2 == Fraction 2 4, Fraction 1 2 /= Fraction 2 4)
  print (Fraction 3 4)
  print (big (Rectangle 3 4), big (Segment 2 5), measure (Circle 1))
  print (sum members, length members, maximum members, elem 25 members, foldr (:) [] members)
  print Yellow
  print [Yellow, Red]
  print (Degrees 370 == Degrees 10, Degrees (-90) == Degrees 270, Degrees 90 == Degrees 270)
  print (largest [3, 8, 2 :: Int], largest "hello", largest ([] :: [Int]))
  print (big (Box 1 2 3), measure (Box 1 2 3))
  print (Fraction 1 2 == Fraction 0 0, Fraction 0 0 == Fraction 1 3, Fraction 1 2 == Fraction 1 3)
  print (maximum [Fraction 1 2, Fraction 2 3, Fraction 3 5], sort [Fraction 2 3, Fraction 1 2, Fraction 3 5])
