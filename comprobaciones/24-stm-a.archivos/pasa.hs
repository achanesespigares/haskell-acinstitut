import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

saca :: TVar Int -> Int -> STM ()
saca hucha n = do
  s <- readTVar hucha
  if s < n then retry else writeTVar hucha (s - n)

mete :: TVar Int -> Int -> STM ()
mete hucha n = modifyTVar' hucha (+ n)

pasa :: TVar Int -> TVar Int -> Int -> STM ()
pasa de a n = do
  saca de n
  mete a n

main :: IO ()
main = do
  a <- newTVarIO 100
  b <- newTVarIO 100
  hecho <- newEmptyMVar
  _ <- forkIO (replicateM_ 10000 (atomically (pasa a b 10)) >> putMVar hecho ())
  _ <- forkIO (replicateM_ 10000 (atomically (pasa b a 10)) >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  x <- readTVarIO a
  y <- readTVarIO b
  print (x, y, x + y)
  c <- newTVarIO 30
  d <- newTVarIO 100
  atomically (saca c 50 `orElse` saca d 50)
  x2 <- readTVarIO c
  y2 <- readTVarIO d
  print (x2, y2)
