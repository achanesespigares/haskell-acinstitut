double :: Int -> Int
double x = x + x

main :: IO ()
main = print (double 3 + 1, double (3 + 1), max 9 5 + 10, max 9 (5 + 10))
