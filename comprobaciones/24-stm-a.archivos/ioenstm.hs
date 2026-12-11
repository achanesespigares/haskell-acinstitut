import Control.Concurrent.STM

main :: IO ()
main = do
  hucha <- newTVarIO (20 :: Int)
  atomically (do
    s <- readTVar hucha
    putStrLn "voy a sacar"
    writeTVar hucha (s - 5))
