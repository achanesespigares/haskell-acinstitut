module Main (main) where

import Data.Char (isAlpha, toLower)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as T
import Words (frequencies, wordsIn, top)

main :: IO ()
main = do
  text  <- T.readFile "quijote.txt"
  let m = frequencies (wordsIn text)
      times w = Map.findWithDefault 0 (T.pack w) m
  -- the rules of the common specification give the same as isAlpha and toLower
  let letter c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '\xC0' && c <= '\xFF' && c /= '\xD7' && c /= '\xF7')
      lowercase c
        | c >= 'A' && c <= 'Z' = toEnum (fromEnum c + 32)
        | c >= '\xC0' && c <= '\xDE' && c /= '\xD7' = toEnum (fromEnum c + 32)
        | otherwise = c
  print (T.all (\c -> isAlpha c == letter c) text, T.all (\c -> toLower c == lowercase c) text)
  -- exercise 1
  print [ (w, times w) | w <- ["quijote", "sancho", "dulcinea", "rocinante"] ]
  -- exercise 2: without turning into lowercase
  let noLowercase = frequencies (T.words (T.map (\c -> if isAlpha c then c else ' ') text))
  print (Map.size noLowercase, Map.lookup (T.pack "que") noLowercase, Map.lookup (T.pack "Que") noLowercase)
  -- exercise 4: the ones that appear only once
  print (Map.size (Map.filter (== 1) m))
  -- exercise 5: the longest ones
  let longest = maximum (map T.length (Map.keys m))
  print (longest, filter ((== longest) . T.length) (Map.keys m))
  -- exercise 7: cutting exactly in half
  let (a, b) = T.splitAt (T.length text `div` 2) text
      exact = Map.unionWith (+) (frequencies (wordsIn a)) (frequencies (wordsIn b))
  print (T.length text `div` 2, T.takeEnd 4 a, T.take 9 b)
  print (sum (Map.elems exact), Map.size exact)
  print [ (w, Map.lookup (T.pack w) m, Map.lookup (T.pack w) exact) | w <- ["desa", "percebido", "desapercebido"] ]
  -- exercise 8: Zipf, from rank 2 to 1000
  let zipf = [ r * n | (r, (_, n)) <- zip [1 ..] (top 1000 m), r >= 2 ]
  print (minimum zipf, maximum zipf)
