suma :: Int -> Int
suma 0 = 0
suma n = n + suma (n - 1)

misterio :: Int -> Int
misterio 0 = 1
misterio n = 2 * misterio (n - 1)

factorial :: Integer -> Integer
factorial 0 = 1
factorial n = n * factorial (n - 1)

potencia :: Integer -> Integer -> Integer
potencia _ 0 = 1
potencia x n = x * potencia x (n - 1)

cuentaAtras :: Int -> String
cuentaAtras 0 = "¡Despegue!"
cuentaAtras n = cuentaAtras (n - 1)

pares :: Int -> Int
pares n
  | n <= 0    = 0
  | otherwise = n + pares (n - 2)

sumaCifras :: Int -> Int
sumaCifras n
  | n < 10    = n
  | otherwise = n `mod` 10 + sumaCifras (n `div` 10)

repite :: Int -> String -> String
repite 0 _     = ""
repite n texto = texto ++ repite (n - 1) texto

fib :: Int -> Int
fib n = avanza 0 1 n

avanza :: Int -> Int -> Int -> Int
avanza a b 0 = a
avanza a b n = avanza b (a + b) (n - 1)

lento :: Int -> Int
lento 0 = 0
lento 1 = 1
lento n = lento (n - 1) + lento (n - 2)

llamadas :: Int -> Int
llamadas 0 = 1
llamadas 1 = 1
llamadas n = 1 + llamadas (n - 1) + llamadas (n - 2)

hanoi :: Integer -> Integer
hanoi 0 = 0
hanoi n = 2 * hanoi (n - 1) + 1

main :: IO ()
main = do
  print (suma 100, suma 1000, suma 1000000)
  print (misterio 4)
  print (factorial 5, factorial 20)
  print (potencia 2 10)
  putStrLn (cuentaAtras 10)
  print (pares 7, pares 8)
  print (sumaCifras 2026)
  putStrLn (repite 3 "ja")
  print (fib 90, fib 10, fib 20, fib 30, fib 40)
  print (map llamadas [4, 10, 20, 30])
  print (map (\n -> 2 * fib (n + 1) - 1) [4, 10, 20, 30, 40, 90])
  print (hanoi 3, hanoi 64, hanoi 64 `div` 31556952)
