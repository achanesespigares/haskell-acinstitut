todas :: [Bool] -> Bool
todas bs = foldr (&&) True bs

main :: IO ()
main = print (todas (map (< 3) [1 ..]))
