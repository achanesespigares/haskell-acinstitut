import Data.Map

phone :: Maybe String
phone = lookup "Ana" [("Ana", "600 111 222")]

main :: IO ()
main = print phone
