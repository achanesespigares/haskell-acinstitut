import PiggyBank

main :: IO ()
main = do
  let b = putIn 20 (putIn 30 empty)
  print (howMuch b)
  print (fmap howMuch (takeOut 40 b))
  print (fmap howMuch (takeOut 60 b))
