cuadrados :: [Int]
cuadrados = map (^ 2) [1 ..]

main :: IO ()
main = print (takeWhile (< 30) cuadrados)
