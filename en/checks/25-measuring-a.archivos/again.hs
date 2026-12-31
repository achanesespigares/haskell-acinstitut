import Control.Exception (evaluate)
import GHC.Clock (getMonotonicTime)

sumTo :: Int -> Int
sumTo n = sum [1 .. n]

stopwatch :: IO a -> IO Double
stopwatch action = do
  t0 <- getMonotonicTime
  _ <- action
  t1 <- getMonotonicTime
  return (t1 - t0)

main :: IO ()
main = do
  first : rest <- mapM (\_ -> stopwatch (evaluate (sumTo 10000000))) [1 .. 9 :: Int]
  -- with -O1: the first one, against the slowest of the other eight
  print (first > 10 * maximum rest)
