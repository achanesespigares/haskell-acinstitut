import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad (replicateM_)

main :: IO ()
main = do
  balance <- newTVarIO (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (atomically (modifyTVar' balance (+ 1)))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readTVarIO balance >>= print
