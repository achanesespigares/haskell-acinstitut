import Control.Concurrent
import Control.Monad (replicateM_)

main :: IO ()
main = do
  saldo <- newMVar (0 :: Int)
  hecho <- newEmptyMVar
  let ingresa = replicateM_ 100000 (modifyMVar_ saldo (\s -> return (s + 1)))
  _ <- forkIO (ingresa >> putMVar hecho ())
  _ <- forkIO (ingresa >> putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  readMVar saldo >>= print
