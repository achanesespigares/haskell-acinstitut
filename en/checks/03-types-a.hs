average :: Int -> Int -> Double
average a b = fromIntegral (a + b) / 2

dozens :: Int -> Int
dozens eggs = eggs `div` 12

loose :: Int -> Int
loose eggs = eggs `mod` 12

grains :: Int
grains = 2 ^ 64 - 1

many :: Integer
many = 2 ^ 64 - 1

main :: IO ()
main = do
  print (average 7 8)
  print (dozens 100)
  print (loose 100)
  print grains
  print many
  print (abs minBound :: Int)
  print ((2 - 10) `mod` 7)
  print ((2 - 10) `rem` 7)
  print (length "sun" + 2)
  print (length "sun" `div` 3)
  print (round 2.7, floor 2.7, ceiling 2.7, truncate 2.7)
  print (round (-2.7), floor (-2.7), ceiling (-2.7), truncate (-2.7))
  print (15 `mod` 12)
