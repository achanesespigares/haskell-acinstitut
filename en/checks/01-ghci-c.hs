main :: IO ()
main = print toPay

toPay :: Int
toPay = total - discount

total :: Int
total = price * units

discount :: Int
discount = 2

price :: Int
price = 5

units :: Int
units = 3
