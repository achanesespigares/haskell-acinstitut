-- visualizador: {"tipos": "todas"}
todas :: [Bool] -> Bool
todas bs = foldr (&&) True bs

main :: IO ()
main = print (todas [True, False, True])
