import Data.List (foldl')

paso :: (Double, Double) -> Double -> (Double, Double)
paso (!s, !n) x = (s + x, n + 1)

dividir :: (Double, Double) -> Double
dividir (s, n) = s / n

media :: [Double] -> Double
media xs = dividir (foldl' paso (0, 0) xs)

main :: IO ()
main = print (media [4, 6, 8])
