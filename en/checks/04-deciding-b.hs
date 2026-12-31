day :: Int -> String
day _ = "weekday"
day 6 = "Saturday"
day 7 = "Sunday"

main :: IO ()
main = putStrLn (day 6)
