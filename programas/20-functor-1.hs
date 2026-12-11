main :: IO ()
main = do
  print (fmap (* 2) (Just 3))
  print (fmap (* 2) Nothing)
