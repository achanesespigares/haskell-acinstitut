data Fraccion = Fraccion Int Int

instance Show Fraccion where
  show (Fraccion a b) = show a ++ "/" ++ show b

main :: IO ()
main = print (Fraccion 3 4)
