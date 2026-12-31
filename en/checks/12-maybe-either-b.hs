contacts :: [(String, String)]
contacts = [("Ana", "600 111 222")]

main :: IO ()
main = putStrLn (lookup "Ana" contacts ++ "!")
