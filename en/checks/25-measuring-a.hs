-- Chapter 25: what the text claims about measuring, in comparisons that don't depend on the machine.
-- The exact times in the text are from the test machine; here their ratios are checked.
import Control.DeepSeq (NFData, force)
import Control.Exception (evaluate)
import Data.Char (isAlpha, toLower)
import Data.List (nub, sort, sortBy)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..), comparing)
import GHC.Clock (getMonotonicTime)
import Text.Printf (printf)

sumTo :: Int -> Int
sumTo n = sum [1 .. n]

stopwatch :: IO a -> IO Double
stopwatch action = do
  t0 <- getMonotonicTime
  _ <- action
  t1 <- getMonotonicTime
  return (t1 - t0)

median :: [Double] -> Double
median xs = sort xs !! (length xs `div` 2)

-- exercise 8: the good version, with the functions and the data
ratio :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double
ratio f g x = do
  pairs <- mapM (\_ -> do
             tf <- stopwatch (evaluate (force (f x)))
             tg <- stopwatch (evaluate (force (g x)))
             return (tf, tg)) [1 .. 9 :: Int]
  return (median (map fst pairs) / median (map snd pairs))

-- and the one that fails, with two actions already built
ratioOfActions :: IO a -> IO b -> IO Double
ratioOfActions a b  = do
  pairs <- mapM (\_ -> do
             ta <- stopwatch a
             tb <- stopwatch b
             return (ta, tb)) [1 .. 9 :: Int]
  return (median (map fst pairs) / median (map snd pairs))

vocabulary :: [String]
vocabulary = [ [a, b, c] | a <- ['a' .. 'j'], b <- ['a' .. 'j'], c <- ['a' .. 'j'] ]

text :: String
text = unwords [ vocabulary !! (k * 7919 `mod` (1 + k `mod` 1000)) | k <- [1 .. 60000 :: Int] ]

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn t = words (map clean t)

slow :: [String] -> [(String, Int)]
slow ws = [ (w, length (filter (== w) ws)) | w <- nub ws ]

fast :: [String] -> [(String, Int)]
fast ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])

mostFrequent :: [(String, Int)] -> [(String, Int)]
mostFrequent = take 3 . sortBy (comparing (\(w, n) -> (Down n, w)))

main :: IO ()
main = do
  putStrLn "-- 1 · A stopwatch"
  t0 <- getMonotonicTime
  let s = sum [1 .. 10000000 :: Int]
  t1 <- getMonotonicTime
  a <- stopwatch (evaluate s)
  b <- stopwatch (evaluate s)
  print (t1 - t0 < 0.001, a > 0.01, b < 0.001, s)
  r <- stopwatch (return (sumTo 10000000))
  print (r < 0.001)

  putStrLn "-- 2 · Many times"
  ts <- mapM (\k -> stopwatch (evaluate (sumTo (10000000 + k)))) [1 .. 9]
  print (length ts, all (> 0.01) ts, minimum ts <= median ts && median ts <= maximum ts)
  let measurements = [0.10, 0.10, 0.11, 0.10, 0.95] :: [Double]
  printf "mean %.3f, median %.3f\n" (sum measurements / 5) (median measurements)

  putStrLn "-- 3 · Only the first layer"
  let xs = map (* 2) [1 .. 1000000] :: [Int]
  e <- stopwatch (evaluate xs)
  let ys = map (* 2) [1 .. 1000000] :: [Int]
  l <- stopwatch (evaluate (length ys))
  let zs = map (* 2) [1 .. 1000000] :: [Int]
  f <- stopwatch (evaluate (force zs))
  print (e < 0.001, e < l, l < f)

  putStrLn "-- 4 · The counter, slow and fast"
  ws <- evaluate (force (wordsIn text))
  print (length ws, length (nub ws))
  print (mostFrequent (slow ws) == mostFrequent (fast ws), sort (slow ws) == fast ws)
  print (mostFrequent (fast ws))
  c <- ratio slow fast ws
  d <- ratioOfActions (evaluate (force (slow ws))) (evaluate (force (fast ws)))
  putStrLn ("with functions, the slow one takes more than 20 times as long: " ++ show (c > 20))
  putStrLn ("with actions, between 0.5 and 2 (it measures nothing): " ++ show (d > 0.5 && d < 2))
