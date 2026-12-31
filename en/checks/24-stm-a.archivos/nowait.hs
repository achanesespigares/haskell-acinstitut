import Control.Concurrent

main :: IO ()
main = do
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "dinner is ready")
  putStrLn "time to set the table"
