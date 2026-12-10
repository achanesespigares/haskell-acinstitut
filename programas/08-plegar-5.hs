import Data.List (foldl')

main :: IO ()
main = print (foldl' (+) 0 [12, 7, 30, 5])
