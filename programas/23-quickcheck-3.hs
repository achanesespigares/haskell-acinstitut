data Par a = Par a a deriving (Show, Eq)

instance Functor Par where
  fmap f (Par x y) = Par (f y) (f x)

prop_fmapId :: Par Int -> Bool
prop_fmapId p = fmap id p == p

main :: IO ()
main = print (fmap id (Par 0 1), prop_fmapId (Par 0 1))
