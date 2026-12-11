import Hucha

main :: IO ()
main = do
  let h = mete 20 (mete 30 vacia)
  print (cuanto h)
  print (fmap cuanto (saca 40 h))
  print (fmap cuanto (saca 60 h))
