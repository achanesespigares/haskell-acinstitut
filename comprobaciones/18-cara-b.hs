import Data.List (foldl')
import qualified Data.Map as ML
import qualified Data.Map.Strict as MS
import System.Environment (getArgs)

-- Las fugas del capítulo 18, para medirlas con +RTS -s (y con -O, y con el perfil -hT).

suma :: Int -> [Int] -> Int
suma acc []       = acc
suma acc (x : xs) = suma (acc + x) xs

sumaBang :: Int -> [Int] -> Int
sumaBang !acc []       = acc
sumaBang !acc (x : xs) = sumaBang (acc + x) xs

sumaX :: Int -> [Int] -> Int
sumaX acc []        = acc
sumaX acc (!x : xs) = sumaX (acc + x) xs

mediaDos :: [Double] -> Double
mediaDos xs = sum xs / fromIntegral (length xs)

mediaUna :: [Double] -> Double
mediaUna xs = dividir (foldl' paso (0, 0) xs)
  where
    paso (!s, !n) x = (s + x, n + 1)
    dividir (s, n) = s / n

palabras :: [String]
palabras = [show (i `mod` 10) | i <- [1 .. 1000000 :: Int]]

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["suma"] -> print (suma 0 [1 .. 10000000])
    ["sumaBang"] -> print (sumaBang 0 [1 .. 10000000])
    ["sumaX"] -> print (sumaX 0 [1 .. 10000000])
    ["mediaDos"] -> print (mediaDos [1 .. 1e7])
    ["mediaUna"] -> print (mediaUna [1 .. 1e7])
    ["mapa"] -> print (ML.toList (foldl' (\m p -> ML.insertWith (+) p (1 :: Int) m) ML.empty palabras))
    ["mapaStrict"] -> print (MS.toList (foldl' (\m p -> MS.insertWith (+) p (1 :: Int) m) MS.empty palabras))
    _ -> print (suma 0 [12, 7, 30, 5], sumaBang 0 [12, 7, 30, 5], mediaDos [4, 6, 8], mediaUna [4, 6, 8])
