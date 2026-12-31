-- Chapter 25, section 6: tasty-bench (from Hackage, in the book's store).
-- measureCpuTime repeats like defaultMain (until the deviation goes below 5%) and gives the seconds;
-- here only ratios are printed, which don't depend on the machine.
import Control.DeepSeq (force)
import Control.Exception (evaluate)
import Data.Char (isAlpha, toLower)
import Data.List (nub)
import qualified Data.Map.Strict as Map
import Test.Tasty (mkTimeout)
import Test.Tasty.Bench

vocabulary :: [String]
vocabulary = [ [a, b, c] | a <- ['a' .. 'j'], b <- ['a' .. 'j'], c <- ['a' .. 'j'] ]

text :: String
text = unwords [ vocabulary !! (k * 7919 `mod` (1 + k `mod` 1000)) | k <- [1 .. 60000 :: Int] ]

clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn t = words (map clean t)

slow :: [String] -> [(String, Int)]
slow ws = [ (w, length (filter (== w) ws)) | w <- nub ws ]

fast :: [String] -> [(String, Int)]
fast ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])

main :: IO ()
main = do
  ws <- evaluate (force (wordsIn text))
  let measure = measureCpuTime (mkTimeout 120000000) (RelStDev 0.05)
  l <- measure (nf slow ws)
  r <- measure (nf fast ws)
  w <- measure (whnf fast ws)
  putStrLn ("the slow one, more than 20 times the fast one: " ++ show (l > 20 * r))
  putStrLn ("whnf of the fast one, more than half of nf: " ++ show (w > 0.5 * r))
