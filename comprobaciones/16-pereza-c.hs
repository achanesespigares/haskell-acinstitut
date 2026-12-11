import Data.List (foldl')
import System.Environment (getArgs)

-- Ejercicio 7: la media con una pareja. foldl' abre la pareja, pero no lo de dentro.

media :: [Double] -> Double
media xs = s / n
  where
    (s, n) = foldl' paso (0, 0) xs
    paso (s, n) x = (s + x, n + 1)

media' :: [Double] -> Double
media' xs = s / n
  where
    (s, n) = foldl' paso (0, 0) xs
    paso (s, n) x = let s' = s + x
                        n' = n + 1
                    in seq s' (seq n' (s', n'))

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["pareja"] -> print (media [1 .. 1e7])
    ["arreglada"] -> print (media' [1 .. 1e7])
    _ -> print (media [1, 2, 3, 4], media' [1, 2, 3, 4])
