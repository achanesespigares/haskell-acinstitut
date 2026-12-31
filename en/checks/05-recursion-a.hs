sumTo :: Int -> Int
sumTo 0 = 0
sumTo n = n + sumTo (n - 1)

mystery :: Int -> Int
mystery 0 = 1
mystery n = 2 * mystery (n - 1)

factorial :: Integer -> Integer
factorial 0 = 1
factorial n = n * factorial (n - 1)

power :: Integer -> Integer -> Integer
power _ 0 = 1
power x n = x * power x (n - 1)

countdown :: Int -> String
countdown 0 = "Liftoff!"
countdown n = countdown (n - 1)

evens :: Int -> Int
evens n
  | n <= 0    = 0
  | otherwise = n + evens (n - 2)

sumDigits :: Int -> Int
sumDigits n
  | n < 10    = n
  | otherwise = n `mod` 10 + sumDigits (n `div` 10)

copies :: Int -> String -> String
copies 0 _    = ""
copies n text = text ++ copies (n - 1) text

fib :: Int -> Int
fib n = advance 0 1 n

advance :: Int -> Int -> Int -> Int
advance a b 0 = a
advance a b n = advance b (a + b) (n - 1)

slow :: Int -> Int
slow 0 = 0
slow 1 = 1
slow n = slow (n - 1) + slow (n - 2)

calls :: Int -> Int
calls 0 = 1
calls 1 = 1
calls n = 1 + calls (n - 1) + calls (n - 2)

hanoi :: Integer -> Integer
hanoi 0 = 0
hanoi n = 2 * hanoi (n - 1) + 1

main :: IO ()
main = do
  print (sumTo 100, sumTo 1000, sumTo 1000000)
  print (mystery 4)
  print (factorial 5, factorial 20)
  print (power 2 10)
  putStrLn (countdown 10)
  print (evens 7, evens 8)
  print (sumDigits 2026)
  putStrLn (copies 3 "ha")
  print (fib 90, fib 10, fib 20, fib 30, fib 40)
  print (map calls [4, 10, 20, 30])
  print (map (\n -> 2 * fib (n + 1) - 1) [4, 10, 20, 30, 40, 90])
  print (hanoi 3, hanoi 64, hanoi 64 `div` 31556952)
