triple :: Int -> Int
triple x = 3 * x

average :: Double -> Double -> Double
average a b = (a + b) / 2

main :: IO ()
main = do
  print (triple (triple 2))
  print (average 7 8)
  print (average 7 (average 8 9))
