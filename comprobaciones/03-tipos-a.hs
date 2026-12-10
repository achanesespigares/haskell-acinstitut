media :: Int -> Int -> Double
media a b = fromIntegral (a + b) / 2

docenas :: Int -> Int
docenas huevos = huevos `div` 12

sueltos :: Int -> Int
sueltos huevos = huevos `mod` 12

granos :: Int
granos = 2 ^ 64 - 1

muchos :: Integer
muchos = 2 ^ 64 - 1

main :: IO ()
main = do
  print (media 7 8)
  print (docenas 100)
  print (sueltos 100)
  print granos
  print muchos
  print (abs minBound :: Int)
  print ((2 - 10) `mod` 7)
  print ((2 - 10) `rem` 7)
  print (length "sol" + 2)
  print (length "sol" `div` 3)
  print (round 2.7, floor 2.7, ceiling 2.7, truncate 2.7)
  print (round (-2.7), floor (-2.7), ceiling (-2.7), truncate (-2.7))
  print (15 `mod` 12)
