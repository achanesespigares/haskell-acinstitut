si :: Bool -> a -> a -> a
si True  a _ = a
si False _ b = b

main :: IO ()
main = print (si (3 > 2) 10 roto)

roto :: Int
roto = 7 `div` 0
