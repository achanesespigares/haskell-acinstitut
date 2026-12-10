main :: IO ()
main = print (take 2 (map (* 10) [1 ..]))
