import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

withdraw :: TVar Int -> Int -> STM ()
withdraw bank n = do
  b <- readTVar bank
  if b < n then retry else writeTVar bank (b - n)

deposit :: TVar Int -> Int -> STM ()
deposit bank n = modifyTVar' bank (+ n)

transfer :: TVar Int -> TVar Int -> Int -> STM ()
transfer from to n = do
  withdraw from n
  deposit to n

main :: IO ()
main = do
  a <- newTVarIO 100
  b <- newTVarIO 100
  done <- newEmptyMVar
  _ <- forkIO (replicateM_ 10000 (atomically (transfer a b 10)) >> putMVar done ())
  _ <- forkIO (replicateM_ 10000 (atomically (transfer b a 10)) >> putMVar done ())
  takeMVar done
  takeMVar done
  x <- readTVarIO a
  y <- readTVarIO b
  print (x, y, x + y)
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically (withdraw c 50 `orElse` withdraw d 50)
  x2 <- readTVarIO c
  y2 <- readTVarIO d
  print (x2, y2)
