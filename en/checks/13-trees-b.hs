data Tree a = Empty | Node (Tree a) a (Tree a)

insert :: a -> Tree a -> Tree a
insert x Empty = Node Empty x Empty
insert x (Node l y r)
  | x < y     = Node (insert x l) y r
  | x > y     = Node l y (insert x r)
  | otherwise = Node l y r

main :: IO ()
main = print 1
