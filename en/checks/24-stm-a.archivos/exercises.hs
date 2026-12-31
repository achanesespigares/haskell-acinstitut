import Control.Concurrent
import Control.Concurrent.STM
import Control.Exception
import Control.Monad (replicateM_)
import Data.IORef

withdraw :: TVar Int -> Int -> STM ()
withdraw bank n = do
  b <- readTVar bank
  if b < n then retry else writeTVar bank (b - n)

main :: IO ()
main = do
  -- exercise 2
  balance <- newIORef (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (atomicModifyIORef' balance (\b -> (b + 1, ())))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done >> takeMVar done
  readIORef balance >>= print
  -- exercise 8
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically ((withdraw d 50 >> withdraw c 50) `orElse` withdraw d 60)
  x <- readTVarIO c
  y <- readTVarIO d
  print (x, y)
  -- exercise 3
  h <- newTVarIO 30
  r <- try (atomically (withdraw h 50)) :: IO (Either BlockedIndefinitelyOnSTM ())
  print r
