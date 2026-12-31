import Control.Concurrent
import Control.Concurrent.STM

withdraw :: TVar Int -> Int -> STM ()
withdraw bank n = do
  b <- readTVar bank
  if b < n then retry else writeTVar bank (b - n)

main :: IO ()
main = do
  bank <- newTVarIO 20
  done <- newEmptyMVar
  _ <- forkIO (do
         atomically (withdraw bank 50)
         putStrLn "Took out 50"
         putMVar done ())
  threadDelay 100000
  putStrLn "Putting in 40"
  atomically (modifyTVar' bank (+ 40))
  takeMVar done
  readTVarIO bank >>= print
