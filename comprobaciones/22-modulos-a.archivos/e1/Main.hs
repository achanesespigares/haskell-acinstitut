import qualified Data.Map.Strict as Map
import Palabras (palabras)

main :: IO ()
main = print (Map.toList (frecuencias (palabras "la la")))
