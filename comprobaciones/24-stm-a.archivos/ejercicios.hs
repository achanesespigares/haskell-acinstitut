import Control.Concurrent
import Control.Concurrent.STM
import Control.Exception
import Control.Monad (replicateM_)
import Data.IORef

saca :: TVar Int -> Int -> STM ()
saca hucha n = do
  s <- readTVar hucha
  if s < n then retry else writeTVar hucha (s - n)

main :: IO ()
main = do
  -- ejercicio 2
  saldo <- newIORef (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (atomicModifyIORef' saldo (\s -> (s + 1, ())))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho >> takeMVar hecho
  readIORef saldo >>= print
  -- ejercicio 8
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically ((saca d 50 >> saca c 50) `orElse` saca d 60)
  x <- readTVarIO c
  y <- readTVarIO d
  print (x, y)
  -- ejercicio 3
  h <- newTVarIO 30
  r <- try (atomically (saca h 50)) :: IO (Either BlockedIndefinitelyOnSTM ())
  print r
