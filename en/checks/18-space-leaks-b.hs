import Data.List (foldl')
import qualified Data.Map as ML
import qualified Data.Map.Strict as MS
import System.Environment (getArgs)

-- The leaks of chapter 18, to measure them with +RTS -s (and with -O, and with the -hT profile).

addUp :: Int -> [Int] -> Int
addUp acc []       = acc
addUp acc (x : xs) = addUp (acc + x) xs

addUpBang :: Int -> [Int] -> Int
addUpBang !acc []       = acc
addUpBang !acc (x : xs) = addUpBang (acc + x) xs

addUpX :: Int -> [Int] -> Int
addUpX acc []        = acc
addUpX acc (!x : xs) = addUpX (acc + x) xs

averageTwo :: [Double] -> Double
averageTwo xs = sum xs / fromIntegral (length xs)

averageOne :: [Double] -> Double
averageOne xs = divide (foldl' step (0, 0) xs)
  where
    step (!s, !n) x = (s + x, n + 1)
    divide (s, n) = s / n

wordsIn :: [String]
wordsIn = [show (i `mod` 10) | i <- [1 .. 1000000 :: Int]]

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["addUp"] -> print (addUp 0 [1 .. 10000000])
    ["addUpBang"] -> print (addUpBang 0 [1 .. 10000000])
    ["addUpX"] -> print (addUpX 0 [1 .. 10000000])
    ["averageTwo"] -> print (averageTwo [1 .. 1e7])
    ["averageOne"] -> print (averageOne [1 .. 1e7])
    ["map"] -> print (ML.toList (foldl' (\m p -> ML.insertWith (+) p (1 :: Int) m) ML.empty wordsIn))
    ["mapStrict"] -> print (MS.toList (foldl' (\m p -> MS.insertWith (+) p (1 :: Int) m) MS.empty wordsIn))
    _ -> print (addUp 0 [12, 7, 30, 5], addUpBang 0 [12, 7, 30, 5], averageTwo [4, 6, 8], averageOne [4, 6, 8])
