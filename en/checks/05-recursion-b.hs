import System.Environment (getArgs)

sumTo :: Int -> Int
sumTo 0 = 0
sumTo n = n + sumTo (n - 1)

main :: IO ()
main = do
  args <- getArgs
  print (sumTo (if null args then 3 else -1))
