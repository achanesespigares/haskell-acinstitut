-- Capítulo 25: lo que afirma el texto sobre medir, en comparaciones que no dependen de la máquina.
-- Los tiempos exactos del texto son de la máquina de pruebas; aquí se comprueban sus relaciones.
import Control.DeepSeq (NFData, force)
import Control.Exception (evaluate)
import Data.Char (isAlpha, toLower)
import Data.List (nub, sort, sortBy)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..), comparing)
import GHC.Clock (getMonotonicTime)
import Text.Printf (printf)

suma :: Int -> Int
suma n = sum [1 .. n]

cronometra :: IO a -> IO Double
cronometra accion = do
  t0 <- getMonotonicTime
  _ <- accion
  t1 <- getMonotonicTime
  return (t1 - t0)

mediana :: [Double] -> Double
mediana xs = sort xs !! (length xs `div` 2)

-- ejercicio 8: la versión buena, con las funciones y el dato
compara :: NFData b => (a -> b) -> (a -> b) -> a -> IO Double
compara f g x = do
  pares <- mapM (\_ -> do
             tf <- cronometra (evaluate (force (f x)))
             tg <- cronometra (evaluate (force (g x)))
             return (tf, tg)) [1 .. 9 :: Int]
  return (mediana (map fst pares) / mediana (map snd pares))

-- y la que falla, con dos acciones ya construidas
comparaAcciones :: IO a -> IO b -> IO Double
comparaAcciones a b = do
  pares <- mapM (\_ -> do
             ta <- cronometra a
             tb <- cronometra b
             return (ta, tb)) [1 .. 9 :: Int]
  return (mediana (map fst pares) / mediana (map snd pares))

vocabulario :: [String]
vocabulario = [ [a, b, c] | a <- ['a' .. 'j'], b <- ['a' .. 'j'], c <- ['a' .. 'j'] ]

texto :: String
texto = unwords [ vocabulario !! (k * 7919 `mod` (1 + k `mod` 1000)) | k <- [1 .. 60000 :: Int] ]

limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras t = words (map limpia t)

lenta :: [String] -> [(String, Int)]
lenta ws = [ (w, length (filter (== w) ws)) | w <- nub ws ]

rapida :: [String] -> [(String, Int)]
rapida ws = Map.toList (Map.fromListWith (+) [ (w, 1) | w <- ws ])

masFrecuentes :: [(String, Int)] -> [(String, Int)]
masFrecuentes = take 3 . sortBy (comparing (\(w, n) -> (Down n, w)))

main :: IO ()
main = do
  putStrLn "-- 1 · Un cronómetro"
  t0 <- getMonotonicTime
  let s = sum [1 .. 10000000 :: Int]
  t1 <- getMonotonicTime
  a <- cronometra (evaluate s)
  b <- cronometra (evaluate s)
  print (t1 - t0 < 0.001, a > 0.01, b < 0.001, s)
  r <- cronometra (return (suma 10000000))
  print (r < 0.001)

  putStrLn "-- 2 · Muchas veces"
  ts <- mapM (\k -> cronometra (evaluate (suma (10000000 + k)))) [1 .. 9]
  print (length ts, all (> 0.01) ts, minimum ts <= mediana ts && mediana ts <= maximum ts)
  let medidas = [0.10, 0.10, 0.11, 0.10, 0.95] :: [Double]
  printf "media %.3f, mediana %.3f\n" (sum medidas / 5) (mediana medidas)

  putStrLn "-- 3 · Solo la primera capa"
  let xs = map (* 2) [1 .. 1000000] :: [Int]
  e <- cronometra (evaluate xs)
  let ys = map (* 2) [1 .. 1000000] :: [Int]
  l <- cronometra (evaluate (length ys))
  let zs = map (* 2) [1 .. 1000000] :: [Int]
  f <- cronometra (evaluate (force zs))
  print (e < 0.001, e < l, l < f)

  putStrLn "-- 4 · El contador, lento y rápido"
  ws <- evaluate (force (palabras texto))
  print (length ws, length (nub ws))
  print (masFrecuentes (lenta ws) == masFrecuentes (rapida ws), sort (lenta ws) == rapida ws)
  print (masFrecuentes (rapida ws))
  c <- compara lenta rapida ws
  d <- comparaAcciones (evaluate (force (lenta ws))) (evaluate (force (rapida ws)))
  putStrLn ("con funciones, la lenta más de 20 veces: " ++ show (c > 20))
  putStrLn ("con acciones, entre 0,5 y 2 (no mide nada): " ++ show (d > 0.5 && d < 2))
