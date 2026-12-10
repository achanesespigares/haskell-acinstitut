x :: Int
x = 3

suma :: Int -> Int
suma x = x + 10

main :: IO ()
main = do
  print (suma 1)
  print x
