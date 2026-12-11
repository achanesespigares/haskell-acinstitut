main :: IO ()
main = print (fst (3, roto))

roto :: Int
roto = 7 `div` 0
