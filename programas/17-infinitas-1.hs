main :: IO ()
main = print (take 3 (filter even [1 ..]))
