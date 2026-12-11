caja :: Maybe Int
caja = if 3 > 2 then Just roto else Nothing

main :: IO ()
main = print (seq caja 5)

roto :: Int
roto = 7 `div` 0
