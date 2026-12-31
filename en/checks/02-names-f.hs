hypotenuse :: Double -> Double -> Double
hypotenuse a b = sqrt (a2 + b2)
  where
    a2 = a * a
    b2 = b * b

toPay :: Int -> Int
toPay price =
  let total = price * 3
      discount = total `div` 10
  in total - discount

total :: Int
total = 8 * 5

initial :: Int
initial = 100

afterPayment :: Int
afterPayment = initial - 30

afterDeposit :: Int
afterDeposit = afterPayment + 50

blinker :: [Bool]
blinker = True : False : blinker

bump :: Int -> Int
bump count = count + 1

main :: IO ()
main = do
  print (hypotenuse 3 4)
  print (toPay 20)
  print (total + total)
  print afterDeposit
  print (take 5 blinker)
  print (bump 4)
