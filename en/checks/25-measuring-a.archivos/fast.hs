import Data.Char (isAlpha, toLower)
import Data.List (sortBy)
import qualified Data.Map.Strict as Map
import Data.Ord (comparing, Down (..))

-- a test text: 60,000 words, taken from 1000 different ones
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

frequencies :: [String] -> [(String, Int)]
frequencies ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])

mostFrequent :: [(String, Int)] -> [(String, Int)]
mostFrequent = take 3 . sortBy (comparing (\(w, n) -> (Down n, w)))

main :: IO ()
main = print (mostFrequent (frequencies (wordsIn text)))
