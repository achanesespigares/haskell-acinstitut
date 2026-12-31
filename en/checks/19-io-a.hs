-- Exercises 2, 3 and 5 of chapter 19, one after another, with the input in 19-io-a.entrada.

main :: IO ()
main = do
  line <- getLine
  print (length line)
  a <- getLine
  b <- getLine
  putStrLn b
  putStrLn a
  x <- getLine
  y <- getLine
  print (read x + read y :: Int)
