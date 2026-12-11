doble :: Int -> Int
doble x = 2 * x

xs :: [Int]
xs = map doble [1, 2, 3]

main :: IO ()
main = do
  print (length xs)
  print (sum xs)
