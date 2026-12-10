dia :: Int -> String
dia _ = "laborable"
dia 6 = "sábado"
dia 7 = "domingo"

main :: IO ()
main = putStrLn (dia 6)
