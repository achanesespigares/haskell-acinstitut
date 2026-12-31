import Data.List (foldl')
import System.Environment (getArgs)

main :: IO ()
main = do
  args <- getArgs
  let n = 10000000 :: Int
  case args of
    ["foldl"]  -> print (foldl (+) 0 [1 .. n])
    ["foldl'"] -> print (foldl' (+) 0 [1 .. n])
    ["never-ends"] -> print (foldl (\_ x -> x) 0 [1 :: Int ..])
    _          -> print (foldl' (+) 0 [1 .. 10 :: Int])
