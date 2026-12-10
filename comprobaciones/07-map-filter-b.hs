import System.Environment (getArgs)
import System.IO

main :: IO ()
main = do
  hSetBuffering stdout NoBuffering
  args <- getArgs
  if args == ["no-acaba"]
    then print (filter (< 5) [1 :: Int ..])
    else print (take 2 (map (* 10) [1 :: Int ..]))
