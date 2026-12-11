siguiente :: Double -> Double -> Double
siguiente n x = (x + n / x) / 2

dentroDe :: Double -> [Double] -> Double
dentroDe eps (a : b : resto)
  | abs (a - b) <= eps = b
  | otherwise          = dentroDe eps (b : resto)

main :: IO ()
main = print (dentroDe 0.001 (iterate (siguiente 2) 1))
