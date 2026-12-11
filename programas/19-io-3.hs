roto :: Int
roto = 7 `div` 0

main :: IO ()
main = do
  putStrLn "antes"
  print roto
  putStrLn "después"
