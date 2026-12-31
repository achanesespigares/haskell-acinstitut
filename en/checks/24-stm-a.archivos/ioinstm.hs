import Control.Concurrent.STM

main :: IO ()
main = do
  bank <- newTVarIO (20 :: Int)
  atomically (do
    b <- readTVar bank
    putStrLn "about to take out"
    writeTVar bank (b - 5))
