noMultiplo :: Int -> Int -> Bool
noMultiplo p x = x `mod` p /= 0

criba :: [Int] -> [Int]
criba (p : xs) = p : criba (filter (noMultiplo p) xs)

primos :: [Int]
primos = criba [2 ..]

main :: IO ()
main = print (take 4 primos)
