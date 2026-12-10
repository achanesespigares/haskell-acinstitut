divide :: Int -> Int -> Either String Int
divide _ 0 = Left "no se divide entre 0"
divide a b = Right (a `div` b)

main :: IO ()
main = print (map (divide 12) [4, 0, 5])
