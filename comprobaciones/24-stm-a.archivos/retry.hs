import Control.Concurrent
import Control.Concurrent.STM

saca :: TVar Int -> Int -> STM ()
saca hucha n = do
  s <- readTVar hucha
  if s < n then retry else writeTVar hucha (s - n)

main :: IO ()
main = do
  hucha <- newTVarIO 20
  hecho <- newEmptyMVar
  _ <- forkIO (do
         atomically (saca hucha 50)
         putStrLn "Ya he sacado 50"
         putMVar hecho ())
  threadDelay 100000
  putStrLn "Meto 40"
  atomically (modifyTVar' hucha (+ 40))
  takeMVar hecho
  readTVarIO hucha >>= print
