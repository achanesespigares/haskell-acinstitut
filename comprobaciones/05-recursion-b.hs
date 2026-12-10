import System.Environment (getArgs)

suma :: Int -> Int
suma 0 = 0
suma n = n + suma (n - 1)

main :: IO ()
main = do
  datos <- getArgs
  print (suma (if null datos then 3 else -1))
