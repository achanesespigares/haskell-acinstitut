main :: IO ()
main = print (take 3 unos)

unos :: [Int]
unos = 1 : unos
