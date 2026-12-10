data Fraccion = Fraccion Int Int
  deriving Eq

main :: IO ()
main = print (Fraccion 1 2 == Fraccion 2 4)
