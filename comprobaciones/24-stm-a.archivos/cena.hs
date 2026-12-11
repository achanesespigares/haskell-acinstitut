import Control.Concurrent

main :: IO ()
main = do
  hecho <- newEmptyMVar
  _ <- forkIO (do
         threadDelay 100000
         putStrLn "ya está la cena"
         putMVar hecho ())
  putStrLn "me voy a poner la mesa"
  takeMVar hecho
