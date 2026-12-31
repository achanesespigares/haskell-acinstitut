basket :: Int -> Int
basket points = points + 2

halftime :: Int
halftime = 40

minute21 :: Int
minute21 = basket halftime

minute22 :: Int
minute22 = basket minute21

freeThrow :: Int -> Int
freeThrow points = points + 1

minute23 :: Int
minute23 = freeThrow minute22

main :: IO ()
main = print minute23
