-- Chapter 24: the pure model of the note (section 2) and exercises 4 and 5.
-- The programs with threads are in 24-stm-a.archivos and are compiled with -threaded in the commands.
import Data.List (permutations, nub, sort)

data Step = MartaReads | MartaWrites | JoanReads | JoanWrites deriving (Show, Eq, Ord)

step :: (Int, Int, Int) -> Step -> (Int, Int, Int)
step (n, m, j) MartaReads  = (n, n, j)
step (n, m, j) JoanReads   = (n, m, n)
step (n, m, j) MartaWrites = (m + 10, m, j)
step (n, m, j) JoanWrites  = (j + 10, m, j)

note :: [Step] -> Int
note steps = first (foldl step (30, 0, 0) steps)

first :: (Int, Int, Int) -> Int
first (n, _, _) = n

before :: Step -> Step -> [Step] -> Bool
before a b ps = length (takeWhile (/= a) ps) < length (takeWhile (/= b) ps)

main :: IO ()
main = do
  print (note [MartaReads, MartaWrites, JoanReads, JoanWrites], note [MartaReads, JoanReads, MartaWrites, JoanWrites])
  print (note [MartaReads, JoanReads, JoanWrites, MartaWrites], note [JoanReads, JoanWrites, MartaReads, MartaWrites])
  let orders = nub [ps | ps <- permutations [MartaReads, MartaWrites, JoanReads, JoanWrites]
                       , before MartaReads MartaWrites ps, before JoanReads JoanWrites ps]
  print (length orders, length (filter (\ps -> note ps == 40) orders), length (filter (\ps -> note ps == 50) orders))
  mapM_ (\ps -> putStrLn (show ps ++ " -> " ++ show (note ps))) (sort orders)
