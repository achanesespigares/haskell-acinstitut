main :: IO ()
main = do
  print ((+) <$> Just 3 <*> Just 4)
  print ((+) <$> Just 3 <*> Nothing)
