import Debug.Trace (trace)

-- Exercise 8: how many times the box of double 5 is opened (compiled without -O, like the whole book).

double :: Int -> Int
double x = trace "computing" (2 * x)

main :: IO ()
main = do
  print (double 5 + double 5)
  let y = double 5
  print (y + y)
