import Control.Concurrent

main :: IO ()
main = do
  a <- newMVar (100 :: Int)
  b <- newMVar (100 :: Int)
  hecho <- newEmptyMVar
  _ <- forkIO (do
         x <- takeMVar a
         threadDelay 1000
         y <- takeMVar b
         putMVar b (y + 10) >> putMVar a (x - 10)
         putMVar hecho ())
  _ <- forkIO (do
         x <- takeMVar a
         threadDelay 1000
         y <- takeMVar b
         putMVar a (x + 5) >> putMVar b (y - 5)
         putMVar hecho ())
  takeMVar hecho
  takeMVar hecho
  x <- readMVar a
  y <- readMVar b
  print (x, y)
