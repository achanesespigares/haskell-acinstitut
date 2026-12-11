retira :: Int -> Int -> Either String Int
retira saldo c
  | c > saldo = Left "no llega"
  | otherwise = Right (saldo - c)

tres :: Int -> Either String Int
tres saldo = do
  s1 <- retira saldo 30
  s2 <- retira s1 50
  retira s2 40

main :: IO ()
main = do
  print (tres 120)
  print (tres 100)
