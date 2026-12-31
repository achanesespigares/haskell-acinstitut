weather :: Int -> String
weather degrees
  | degrees < 10 = "cold"
  | degrees > 25 = "hot"

main :: IO ()
main = do
  putStrLn (weather 30)
  putStrLn (weather 18)
