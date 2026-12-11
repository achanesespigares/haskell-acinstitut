suma :: Int -> Int
suma n = sum [1 .. n]

main :: IO ()
main = do
  let s = suma 4
  print (s + s)
