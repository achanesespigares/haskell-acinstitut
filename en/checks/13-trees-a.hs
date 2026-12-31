data Tree a = Empty | Node (Tree a) a (Tree a)
  deriving Show

members :: Tree Int
members = Node (Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty))
               40
               (Node (Node Empty 50 Empty) 60 (Node Empty 70 Empty))

lopsided :: Tree Int
lopsided = Node Empty 1 (Node Empty 2 (Node Empty 3 (Node Empty 4 Empty)))

size :: Tree a -> Int
size Empty        = 0
size (Node l _ r) = size l + 1 + size r

inOrder :: Tree a -> [a]
inOrder Empty        = []
inOrder (Node l x r) = inOrder l ++ [x] ++ inOrder r

isIn :: Int -> Tree Int -> Bool
isIn _ Empty = False
isIn x (Node l y r)
  | x < y     = isIn x l
  | x > y     = isIn x r
  | otherwise = True

-- how many nodes isIn looks at
questions :: Int -> Tree Int -> Int
questions _ Empty = 0
questions x (Node l y r)
  | x < y     = 1 + questions x l
  | x > y     = 1 + questions x r
  | otherwise = 1

insert :: Int -> Tree Int -> Tree Int
insert x Empty = Node Empty x Empty
insert x (Node l y r)
  | x < y     = Node (insert x l) y r
  | x > y     = Node l y (insert x r)
  | otherwise = Node l y r

balanced :: [a] -> Tree a
balanced [] = Empty
balanced xs = Node (balanced (take m xs)) (xs !! m) (balanced (drop (m + 1) xs))
  where
    m = length xs `div` 2

sumTree :: Tree Int -> Int
sumTree Empty        = 0
sumTree (Node l x r) = sumTree l + x + sumTree r

height :: Tree a -> Int
height Empty        = 0
height (Node l _ r) = 1 + max (height l) (height r)

smallest :: Tree Int -> Maybe Int
smallest Empty            = Nothing
smallest (Node Empty x _) = Just x
smallest (Node l _ _)     = smallest l

mirror :: Tree a -> Tree a
mirror Empty        = Empty
mirror (Node l x r) = Node (mirror r) x (mirror l)

fromList :: [Int] -> Tree Int
fromList = foldr insert Empty

findPhone :: String -> Tree (String, String) -> Maybe String
findPhone _ Empty = Nothing
findPhone n (Node l (name, tel) r)
  | n < name  = findPhone n l
  | n > name  = findPhone n r
  | otherwise = Just tel

mapTree :: (a -> b) -> Tree a -> Tree b
mapTree _ Empty        = Empty
mapTree f (Node l x r) = Node (mapTree f l) (f x) (mapTree f r)

isSearchTree :: Tree Int -> Bool
isSearchTree t = let xs = inOrder t in and (zipWith (<) xs (drop 1 xs))

contacts :: Tree (String, String)
contacts = Node (Node Empty ("Ana", "600 111 222") Empty) ("Luis", "600 333 444") (Node Empty ("Pau", "600 555 666") Empty)

main :: IO ()
main = do
  print (size members, inOrder members, map (`isIn` members) [50, 35])
  print (questions 50 members, questions 70 members, questions 35 members, questions 4 lopsided)
  let old = Node (Node Empty 10 Empty) 20 (Node Empty 30 Empty)
  print (insert 25 old)
  print (inOrder old, inOrder (insert 25 old))
  print (fromList [4, 3, 2, 1], height (fromList [4, 3, 2, 1]))
  print (height (balanced [1 .. 1000000 :: Int]), size (balanced [1 .. 1000000 :: Int]))
  print (height (foldl (flip insert) Empty [1 .. 10000]))
  print (sum [2 ^ n | n <- [0 .. 19 :: Int]] :: Int, 2 ^ (20 :: Int) - 1 :: Int)
  print (sumTree members, height members, height lopsided, smallest members, smallest (Empty :: Tree Int))
  print (inOrder (mirror members))
  print (inOrder (fromList [30, 10, 50, 20, 10]))
  let thousand = fromList [1 .. 1000]
  print (questions 1000 thousand, questions 1 thousand, height thousand)
  print (findPhone "Pau" contacts, findPhone "Eva" contacts, "Ana" < "Luis")
  print (isSearchTree members, isSearchTree (mapTree negate members), inOrder (mapTree (* 2) members))
