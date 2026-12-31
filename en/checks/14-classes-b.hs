import Data.List (sort)

data Fraction = Fraction Int Int
  deriving (Eq, Show)

main :: IO ()
main = print (sort [Fraction 2 3, Fraction 1 2])
