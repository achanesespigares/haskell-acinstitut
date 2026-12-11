module Main (main) where

import Palabras (palabras)

main :: IO ()
main = putStrLn (map limpia "¡Hola!")
