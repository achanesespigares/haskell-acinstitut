module Main (main) where

import Words (wordsIn)

main :: IO ()
main = putStrLn (map clean "Hello!")
