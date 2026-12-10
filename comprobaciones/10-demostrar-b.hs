import System.Environment (getArgs)
import System.IO

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

main :: IO ()
main = do
  hSetBuffering stdout NoBuffering
  args <- getArgs
  if args == ["no-acaba"]
    then print (take 3 (alReves (alReves [1 ..])))
    else print (take 3 [1 :: Int ..])
