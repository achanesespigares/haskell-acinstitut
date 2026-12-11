-- Las dos formas de instalar QuickCheck de la nota del capítulo 23 (en las órdenes).
-- Este programa solo confirma que la propiedad del apartado 1 pasa.
import Test.QuickCheck

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

prop_dosVeces :: [Int] -> Bool
prop_dosVeces xs = alReves (alReves xs) == xs

main :: IO ()
main = do
  r <- quickCheckWithResult stdArgs { chatty = False } prop_dosVeces
  print (isSuccess r)
