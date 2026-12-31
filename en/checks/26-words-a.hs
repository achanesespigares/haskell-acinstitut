import Data.Char (isAlpha, toLower)
import Data.List (nub)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)

-- the version in the chapter, with String
clean :: Char -> Char
clean c
  | isAlpha c = toLower c
  | otherwise = ' '

wordsIn :: String -> [String]
wordsIn text = words (map clean text)

frequencies :: [String] -> Map.Map String Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]

-- the slow count, the simple way (chapter 25)
slowCount :: [String] -> Map.Map String Int
slowCount ws = Map.fromList [ (w, length (filter (== w) ws)) | w <- nub ws ]

-- the version with Text
wordsInT :: T.Text -> [T.Text]
wordsInT text = T.words (T.map clean text)

frequenciesT :: [T.Text] -> Map.Map T.Text Int
frequenciesT ws = Map.fromListWith (+) [(w, 1) | w <- ws]

text :: Gen String
text = listOf (elements "aAáÁñÑ ,.¡!-\n")

prop_exact :: Property
prop_exact = forAll text (\t -> frequencies (wordsIn t) == slowCount (wordsIn t))

prop_total :: Property
prop_total = forAll text (\t -> sum (Map.elems (frequencies (wordsIn t))) == length (wordsIn t))

prop_text :: Property
prop_text = forAll text (\t ->
  Map.toList (frequencies (wordsIn t))
    == [ (T.unpack p, n) | (p, n) <- Map.toList (frequenciesT (wordsInT (T.pack t))) ])

count :: String -> Map.Map String Int
count t = frequencies (wordsIn t)

-- cut at k; with good, the letters at the cut go to the first half
cut :: Bool -> Int -> String -> (String, String)
cut good k t
  | good      = (a ++ rest, b')
  | otherwise = (a, b)
  where
    (a, b) = splitAt k t
    (rest, b') = span isAlpha b

prop_cut :: Bool -> Property
prop_cut good =
  forAllShrink text (shrinkList (const [])) (\t ->
    forAllShrink (choose (0, length t)) shrinkIntegral (\k ->
      let (a, b) = cut good k t
      in Map.unionWith (+) (count a) (count b) == count t))

-- with seed s, without printing anything
transfer :: Property -> Int -> IO Bool
transfer p s = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False } p
  return (isSuccess r)

howMany :: String -> Property -> IO ()
howMany name p = do
  oks <- mapM (transfer p) [1 .. 50]
  putStrLn (name ++ ": passes with " ++ show (length (filter id oks)) ++ " seeds out of 50")

-- what quickCheck prints, without the progress lines
report :: Property -> IO ()
report p = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen 1, 0), chatty = False } p
  putStr (output r)

main :: IO ()
main = do
  report prop_exact
  report prop_total
  howMany "prop_exact" prop_exact
  howMany "prop_total" prop_total
  howMany "prop_text" prop_text
  howMany "prop_cut good" (prop_cut True)
  howMany "prop_cut exact" (prop_cut False)
  report (prop_cut False)
