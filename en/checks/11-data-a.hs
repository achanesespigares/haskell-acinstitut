data Shape = Circle Double | Rectangle Double Double
  deriving (Show, Eq)

area :: Shape -> Double
area (Circle r)      = pi * r * r
area (Rectangle b h) = b * h

perimeter :: Shape -> Double
perimeter (Circle r)      = 2 * pi * r
perimeter (Rectangle b h) = 2 * (b + h)

isCircle :: Shape -> Bool
isCircle (Circle _) = True
isCircle _          = False

data TrafficLight = Red | Yellow | Green
  deriving (Show, Eq)

next :: TrafficLight -> TrafficLight
next s = case s of
  Red    -> Green
  Green  -> Yellow
  Yellow -> Red

previous :: TrafficLight -> TrafficLight
previous s = case s of
  Red    -> Yellow
  Yellow -> Green
  Green  -> Red

data Lamp = Off | On TrafficLight
  deriving Show

data Coin = Heads | Tails | Edge
  deriving Show

data Order = Pickup Int | Delivery String String

fee :: Order -> Double
fee (Pickup _)     = 0
fee (Delivery _ _) = 2.5

data Point = Point Double Double
  deriving (Show, Eq)

distance :: Point -> Point -> Double
distance (Point x1 y1) (Point x2 y2) = sqrt ((x2 - x1) ^ 2 + (y2 - y1) ^ 2)

data List = Empty | Car Int List

sumList :: List -> Int
sumList Empty        = 0
sumList (Car x rest) = x + sumList rest

asList :: List -> [Int]
asList Empty        = []
asList (Car x rest) = x : asList rest

data Expr = Num Int | Add Expr Expr | Mul Expr Expr

value :: Expr -> Int
value (Num n)   = n
value (Add a b) = value a + value b
value (Mul a b) = value a * value b

trafficLights :: [TrafficLight]
trafficLights = [Red, Yellow, Green]

main :: IO ()
main = do
  print (area (Rectangle 3 4), map area [Circle 1, Rectangle 2 3], pi :: Double)
  print [Circle 1, Rectangle 2 3]
  print (Point 1 2 == Point 2 1, Point 1 2 == Point 1 2)
  print ([(a, b) | a <- [False, True], b <- [False, True]], length [(a, b) | a <- [False, True], b <- trafficLights])
  print (length [(a, b) | a <- trafficLights, b <- trafficLights], [Heads, Tails, Edge], Off : map On trafficLights)
  print (perimeter (Rectangle 2 3), isCircle (Circle 5), isCircle (Rectangle 1 1))
  print (fee (Pickup 21), fee (Delivery "1 Main St" "600 000 000"))
  print (map (previous . next) trafficLights, map next trafficLights)
  print (distance (Point 0 0) (Point 3 4))
  print (sumList (Car 12 (Car 7 Empty)), asList (Car 12 (Car 7 Empty)))
  print (value (Add (Num 2) (Mul (Num 3) (Num 4))))
