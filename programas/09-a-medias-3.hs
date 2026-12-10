todas :: [Bool] -> Bool
todas = foldr (&&) True

main :: IO ()
main = print (todas [True, False])
