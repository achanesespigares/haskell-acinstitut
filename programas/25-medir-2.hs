main :: IO ()
main = do
  let xs = map (* 2) [1, 2, 3]
  print (length xs)
