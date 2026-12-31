x :: Int
x = 3

add :: Int -> Int
add x = x + 10

main :: IO ()
main = do
  print (add 1)
  print x
