agenda :: [(String, String)]
agenda = [("Ana", "600 111 222")]

main :: IO ()
main = putStrLn (lookup "Ana" agenda ++ "!")
