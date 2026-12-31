import Control.Concurrent

main :: IO ()
main = do
  a <- newMVar (100 :: Int)
  b <- newMVar (100 :: Int)
  done <- newEmptyMVar
  _ <- forkIO (do
         x <- takeMVar a
         threadDelay 1000
         y <- takeMVar b
         putMVar b (y + 10) >> putMVar a (x - 10)
         putMVar done ())
  _ <- forkIO (do
         y <- takeMVar b
         threadDelay 1000
         x <- takeMVar a
         putMVar a (x + 5) >> putMVar b (y - 5)
         putMVar done ())
  takeMVar done
  takeMVar done
  putStrLn "the end"
