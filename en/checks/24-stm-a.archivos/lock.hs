import Control.Concurrent
import Control.Monad (replicateM_)

main :: IO ()
main = do
  balance <- newMVar (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (modifyMVar_ balance (\b -> return (b + 1)))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readMVar balance >>= print
