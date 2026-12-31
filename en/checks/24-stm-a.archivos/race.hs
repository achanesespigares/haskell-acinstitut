import Control.Concurrent
import Control.Monad (replicateM_)
import Data.IORef

main :: IO ()
main = do
  balance <- newIORef (0 :: Int)
  done <- newEmptyMVar
  let deposits = replicateM_ 100000 (do b <- readIORef balance; writeIORef balance (b + 1))
  _ <- forkIO (deposits >> putMVar done ())
  _ <- forkIO (deposits >> putMVar done ())
  takeMVar done
  takeMVar done
  readIORef balance >>= print
