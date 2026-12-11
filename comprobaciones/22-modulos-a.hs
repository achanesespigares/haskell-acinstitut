-- Los imports del apartado 3 y el ejercicio 3 del capítulo 22, arreglado de las dos formas.
-- Los programas de varios archivos están en 22-modulos-a.archivos/ y se compilan con las órdenes.
import Data.List hiding (insert)
import Data.Map (Map)
import qualified Data.Map as Map

telefono :: Maybe String
telefono = lookup "Ana" [("Ana", "600 111 222")]

precios :: Map String Int
precios = Map.fromList [("pan", 1), ("vino", 3)]

main :: IO ()
main = do
  print telefono
  print (sort [3, 1, 2 :: Int])
  print (Map.lookup "vino" precios)
