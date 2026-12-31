double :: Int -> Int
double x = x + x

main :: IO ()
main = print (double (double 3))
