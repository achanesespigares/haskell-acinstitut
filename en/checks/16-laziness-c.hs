import Data.List (foldl')
import System.Environment (getArgs)

-- Exercise 7: the average with a pair. foldl' opens the pair, but not what's inside.

average :: [Double] -> Double
average xs = s / n
  where
    (s, n) = foldl' step (0, 0) xs
    step (s, n) x = (s + x, n + 1)

average' :: [Double] -> Double
average' xs = s / n
  where
    (s, n) = foldl' step (0, 0) xs
    step (s, n) x = let s' = s + x
                        n' = n + 1
                    in seq s' (seq n' (s', n'))

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["pair"] -> print (average [1 .. 1e7])
    ["fixed"] -> print (average' [1 .. 1e7])
    _ -> print (average [1, 2, 3, 4], average' [1, 2, 3, 4])
