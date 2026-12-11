import Control.Concurrent

main :: IO ()
main = do
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "ya está la cena")
  putStrLn "me voy a poner la mesa"
