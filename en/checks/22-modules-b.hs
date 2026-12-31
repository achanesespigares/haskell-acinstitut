-- Exercise 5: which versions fit in ^>=0.8?
-- ^>= x.y accepts from x.y up to just before x.(y+1).
import Data.Version (makeVersion, showVersion)

fits :: (Int, Int) -> [Int] -> Bool
fits (x, y) v = makeVersion [x, y] <= makeVersion v && makeVersion v < makeVersion [x, y + 1]

main :: IO ()
main = mapM_ check [[0, 8, 1], [0, 9], [0, 7, 2], [0, 8, 1, 0]]
  where
    check v = putStrLn (showVersion (makeVersion v) ++ ": " ++ (if fits (0, 8) v then "fits" else "doesn't fit"))
