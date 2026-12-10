-- visualizador: {"tipos": "grita"}
import Data.Char (toUpper)

grita :: String -> String
grita texto = map toUpper texto

main :: IO ()
main = putStrLn (grita "hola")
