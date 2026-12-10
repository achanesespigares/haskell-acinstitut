import qualified Data.Map as Map
import System.CPUTime
import Text.Printf

main :: IO ()
main = do
  let n = 1000000 :: Int
      pares = [(k, k * 2) | k <- [1 .. n]]
      m = Map.fromList pares
  print (Map.size m, length pares)
  t0 <- getCPUTime
  print (sum [maybe 0 id (Map.lookup k m) | k <- [n, n - 1000 .. 1]])
  t1 <- getCPUTime
  print (sum [maybe 0 id (lookup k pares) | k <- [n, n - 100000 .. 1]])
  t2 <- getCPUTime
  printf "~mapa: una busqueda en %.2f microsegundos\n" (fromIntegral (t1 - t0) / 1e6 / 1001 :: Double)
  printf "~lista: una busqueda en %.2f milisegundos\n" (fromIntegral (t2 - t1) / 1e9 / 10 :: Double)
