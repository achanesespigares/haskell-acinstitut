import qualified Data.Set as Set

a :: Set.Set Char
a = Set.fromList "mississippi"

b :: Set.Set Char
b = Set.fromList "missouri"

main :: IO ()
main = do
  print a
  print (Set.intersection a b, Set.member 'p' b)
