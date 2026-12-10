import Data.List (sort)

data Fraccion = Fraccion Int Int
  deriving (Eq, Show)

main :: IO ()
main = print (sort [Fraccion 2 3, Fraccion 1 2])
