data Fraccion = Fraccion Int Int

instance Eq Fraccion where
  Fraccion a b == Fraccion c d = a * d == b * c

main :: IO ()
main = print (Fraccion 1 2 == Fraccion 2 4, Fraccion 1 2 /= Fraccion 2 4)
