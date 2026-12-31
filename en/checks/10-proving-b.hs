import System.Environment (getArgs)
import System.IO

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

main :: IO ()
main = do
  hSetBuffering stdout NoBuffering
  args <- getArgs
  if args == ["never-ends"]
    then print (take 3 (rev (rev [1 ..])))
    else print (take 3 [1 :: Int ..])
