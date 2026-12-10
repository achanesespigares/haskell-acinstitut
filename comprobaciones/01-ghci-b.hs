triple :: Int -> Int
triple x = 3 * x

media :: Double -> Double -> Double
media a b = (a + b) / 2

main :: IO ()
main = do
  print (triple (triple 2))
  print (media 7 8)
  print (media 7 (media 8 9))
