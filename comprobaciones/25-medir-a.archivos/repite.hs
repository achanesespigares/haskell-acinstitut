import Control.Exception (evaluate)
import GHC.Clock (getMonotonicTime)

suma :: Int -> Int
suma n = sum [1 .. n]

cronometra :: IO a -> IO Double
cronometra accion = do
  t0 <- getMonotonicTime
  _ <- accion
  t1 <- getMonotonicTime
  return (t1 - t0)

main :: IO ()
main = do
  primera : resto <- mapM (\_ -> cronometra (evaluate (suma 10000000))) [1 .. 9 :: Int]
  -- con -O1: la primera, frente a la más lenta de las otras ocho
  print (primera > 10 * maximum resto)
