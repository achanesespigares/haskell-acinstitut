import Data.Map

telefono :: Maybe String
telefono = lookup "Ana" [("Ana", "600 111 222")]

main :: IO ()
main = print telefono
