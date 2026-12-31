import Control.Concurrent

main :: IO ()
main = do
  done <- newEmptyMVar
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "dinner is ready"
         putMVar done ())
  putStrLn "time to set the table"
  takeMVar done
