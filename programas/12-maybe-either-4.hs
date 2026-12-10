primero :: [Int] -> Maybe Int
primero []      = Nothing
primero (x : _) = Just x

main :: IO ()
main = print (map primero [[3, 1], [], [7]])
