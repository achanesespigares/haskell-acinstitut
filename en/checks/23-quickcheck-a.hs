-- Chapter 23: each claim about QuickCheck, with 50 fixed seeds (1 to 50).
-- QuickCheck chooses the data at random; with a fixed seed, every run gives the same.
-- The output of one run isn't kept: what the text claims about all of them is summed up.
import Data.Char (isAlpha, isAscii, toLower)
import Data.List (nub, sort)
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)

rev :: [Int] -> [Int]
rev []       = []
rev (x : xs) = rev xs ++ [x]

prop_twice :: [Int] -> Bool
prop_twice xs = rev (rev xs) == xs

prop_reverse :: [Int] -> [Int] -> Bool
prop_reverse xs ys = rev (xs ++ ys) == rev xs ++ rev ys

prop_reverseGood :: [Int] -> [Int] -> Bool
prop_reverseGood xs ys = rev (xs ++ ys) == rev ys ++ rev xs

isPrime :: Int -> Bool
isPrime n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

prop_euler :: Int -> Property
prop_euler n = n >= 0 ==> isPrime (n * n + n + 41)

-- the cheating Pair from chapter 20, without shrink
data Pair a = Pair a a deriving (Show, Read, Eq)

instance Functor Pair where
  fmap f (Pair x y) = Pair (f y) (f x)

instance Arbitrary a => Arbitrary (Pair a) where
  arbitrary = Pair <$> arbitrary <*> arbitrary

prop_fmapId :: Pair Int -> Bool
prop_fmapId p = fmap id p == p

-- the same Pair, with both shrinks (section 6 and exercise 7)
newtype ParA = ParA (Pair Int) deriving Show
newtype ParB = ParB (Pair Int) deriving Show

instance Arbitrary ParA where
  arbitrary = ParA <$> (Pair <$> arbitrary <*> arbitrary)
  shrink (ParA (Pair x y)) = [ParA (Pair a b) | (a, b) <- shrink (x, y)]

instance Arbitrary ParB where
  arbitrary = ParB <$> (Pair <$> arbitrary <*> arbitrary)
  shrink (ParB (Pair x y)) = [ParB (Pair a y) | a <- shrink x] ++ [ParB (Pair x b) | b <- shrink y]

-- the fractions from chapter 14
data Fraction = Fraction Int Int deriving (Show, Read)

instance Eq Fraction where
  Fraction a b == Fraction c d = a * d == b * c

instance Arbitrary Fraction where
  arbitrary = Fraction <$> arbitrary <*> arbitrary

prop_trans :: Fraction -> Fraction -> Fraction -> Property
prop_trans a b c = (a == b && b == c) ==> a == c

small :: Gen Fraction
small = do
  a <- elements [0, 1, 2]
  b <- elements [0, 1, 2]
  return (Fraction a b)

positive :: Gen Fraction
positive = do
  a <- arbitrary
  b <- choose (1, 10)
  return (Fraction a b)

transCon :: Gen Fraction -> Property
transCon g = forAll g (\a -> forAll g (\b -> forAll g (\c -> (a == b && b == c) ==> a == c)))

-- the two cleans
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

clean2 :: Char -> Char
clean2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

wordsIn2 :: String -> [String]
wordsIn2 text = words (map clean2 text)

prop_same :: String -> Bool
prop_same t = wordsIn t == wordsIn2 t

sorted :: [Int] -> Bool
sorted (x : y : zs) = x <= y && sorted (y : zs)
sorted _            = True

-- test with 50 seeds and sum up
with :: Testable p => Int -> Int -> p -> IO Result
with times s = quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False, maxSuccess = times }

seeds :: Testable p => Int -> [Int] -> p -> IO [Result]
seeds times ss p = mapM (\s -> with times s p) ss

failures :: [Result] -> [[String]]
failures rs = [failingTestCase r | r@Failure{} <- rs]

count :: String -> [Result] -> IO ()
count name rs = putStrLn (name ++ ": " ++ show (length [() | Success{} <- rs]) ++ " OK, "
  ++ show (length (failures rs)) ++ " fail, " ++ show (length [() | GaveUp{} <- rs]) ++ " give up, out of "
  ++ show (length rs))

distinct :: [Result] -> IO ()
distinct rs = putStrLn ("  counterexamples: " ++ show (sort (nub (failures rs))))

satisfy :: String -> ([String] -> Bool) -> [Result] -> IO ()
satisfy que p rs = putStrLn ("  " ++ que ++ ": " ++ show (length (filter p (failures rs))) ++ " out of " ++ show (length (failures rs)))

zeroMiddle :: [String] -> Bool
zeroMiddle [_, b, _] = let Fraction _ d = read b in d == 0
zeroMiddle _         = False

differentPair :: [String] -> Bool
differentPair [p] = let Pair x y = read p :: Pair Int in x /= y
differentPair _   = False

oddLetter :: [String] -> Bool
oddLetter [t] = case read t of
  [c] -> isAlpha c && not (isAscii c)
  _   -> False
oddLetter _ = False

main :: IO ()
main = do
  let allSeeds = [1 .. 50]
  putStrLn "-- 1 · The first property"
  seeds 100 allSeeds prop_twice >>= count "prop_twice"

  putStrLn "-- 2 · A counterexample, shrunk"
  rs <- seeds 100 allSeeds prop_reverse
  count "prop_reverse" rs
  distinct rs
  print (rev ([0] ++ [1]), rev [0] ++ rev [1], prop_reverse [0] [1])
  seeds 100 allSeeds prop_reverseGood >>= count "prop_reverseGood"

  putStrLn "-- 3 · What it doesn't see"
  rs <- seeds 100 allSeeds prop_euler
  count "prop_euler" rs
  distinct rs
  print (40 * 40 + 40 + 41, 41 * 41, 49 * 49 + 49 + 41, 47 * 53 :: Int)
  seeds 10000 [1 .. 5] (\n -> n < (1000 :: Int)) >>= count "n < 1000, with 10000 tests"
  seeds 10000 [1 .. 5] (\n -> abs n <= (99 :: Int)) >>= count "|n| <= 99, with 10000 tests"

  putStrLn "-- 4 · The laws, put to the test"
  rs <- seeds 100 allSeeds prop_fmapId
  count "prop_fmapId (without shrink)" rs
  satisfy "with two different numbers" differentPair rs
  putStrLn ("  shrunk: " ++ show (sum [numShrinks r | r@Failure{} <- rs]))
  print (fmap id (Pair 0 1 :: Pair Int), prop_fmapId (Pair 0 1))
  rs <- seeds 100 allSeeds prop_trans
  count "prop_trans" rs
  satisfy "with the middle fraction having denominator 0" zeroMiddle rs

  putStrLn "-- 5 · What was still missing in 22"
  rs <- seeds 100 allSeeds prop_same
  count "prop_same" rs
  satisfy "a single character, a letter and not ASCII" oddLetter rs
  print (wordsIn "The café", wordsIn2 "The café")
  print (show "\15034", isAlpha '\15034', clean '\15034', clean2 '\15034')
  print (length (filter isAscii ['\0' ..]), '\127')

  putStrLn "-- 6 · Inside QuickCheck"
  rs <- seeds 100 allSeeds (transCon small)
  count "transitive with small" rs
  satisfy "with the middle fraction having denominator 0" zeroMiddle rs
  rs <- seeds 100 allSeeds (\(ParA p) -> prop_fmapId p)
  count "prop_fmapId with the shrink of the pairs" rs
  distinct rs

  putStrLn "-- Connections"
  print (27 ^ 5 + 84 ^ 5 + 110 ^ 5 + 133 ^ 5 :: Integer, 144 ^ 5 :: Integer)

  putStrLn "-- Exercises"
  rs <- seeds 100 allSeeds (\xs -> rev xs == xs)
  count "1 · rev xs == xs" rs
  distinct rs
  seeds 100 allSeeds (\xs ys -> length (xs ++ ys) == length xs + length (ys :: [Int])) >>= count "2 · lengths"
  seeds 100 allSeeds (\xs -> sorted (sort xs)) >>= count "3 · sorted (sort xs)"
  seeds 100 allSeeds (\xs -> sorted ((\_ -> []) (xs :: [Int]))) >>= count "3 · sorted ((\\_ -> []) xs)"
  print (wordsIn "naïve idea", wordsIn2 "naïve idea")
  seeds 100 allSeeds (\n -> n * n >= (0 :: Int)) >>= count "5 · n * n >= 0"
  print (3037000500 * 3037000500 :: Int)
  rs <- seeds 100 allSeeds (\p -> fmap ((+ 1) . (* 2)) p == fmap (+ 1) (fmap (* 2) (p :: Pair Int)))
  count "6 · second law with the cheating Pair" rs
  satisfy "with two different numbers" differentPair rs
  print (fmap ((+ 1) . (* 2)) (Pair 0 1 :: Pair Int), fmap (+ 1) (fmap (* 2) (Pair 0 1 :: Pair Int)))
  rs <- seeds 100 allSeeds (\(ParB p) -> prop_fmapId p)
  count "7 · prop_fmapId with the shrink of two lists" rs
  distinct rs
  seeds 100 allSeeds (transCon positive) >>= count "8 · transitive with positive"
