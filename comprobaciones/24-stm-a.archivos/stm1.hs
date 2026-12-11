import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

main :: IO ()
main = do
  saldo <- newTVarIO (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (atomically (modifyTVar' saldo (+ 1)))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readTVarIO saldo >>= print
