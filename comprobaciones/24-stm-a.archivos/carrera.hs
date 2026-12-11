import Control.Concurrent
import Control.Monad (replicateM_)
import Data.IORef

main :: IO ()
main = do
  saldo <- newIORef (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (do s <- readIORef saldo; writeIORef saldo (s + 1))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readIORef saldo >>= print
