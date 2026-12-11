-- Ejercicio 5: ¿qué versiones caben en ^>=0.8?
-- ^>= x.y acepta desde la x.y hasta antes de la x.(y+1).
import Data.Version (makeVersion, showVersion)

cabe :: (Int, Int) -> [Int] -> Bool
cabe (x, y) v = makeVersion [x, y] <= makeVersion v && makeVersion v < makeVersion [x, y + 1]

main :: IO ()
main = mapM_ prueba [[0, 8, 1], [0, 9], [0, 7, 2], [0, 8, 1, 0]]
  where
    prueba v = putStrLn (showVersion (makeVersion v) ++ ": " ++ (if cabe (0, 8) v then "cabe" else "no cabe"))
