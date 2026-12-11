-- Capítulo 25, apartado 6: tasty-bench (de Hackage, en el almacén del libro).
-- measureCpuTime repite como defaultMain (hasta que la desviación baja del 5 %) y da los segundos;
-- aquí solo se escriben relaciones, que no dependen de la máquina.
import Control.DeepSeq (force)
import Control.Exception (evaluate)
import Data.Char (isAlpha, toLower)
import Data.List (nub)
import qualified Data.Map.Strict as Map
import Test.Tasty (mkTimeout)
import Test.Tasty.Bench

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

main :: IO ()
main = do
  ws <- evaluate (force (palabras texto))
  let mide = measureCpuTime (mkTimeout 120000000) (RelStDev 0.05)
  l <- mide (nf lenta ws)
  r <- mide (nf rapida ws)
  w <- mide (whnf rapida ws)
  putStrLn ("la lenta, más de 20 veces la rápida: " ++ show (l > 20 * r))
  putStrLn ("whnf de la rápida, más de la mitad que nf: " ++ show (w > 0.5 * r))
