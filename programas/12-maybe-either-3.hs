import Data.Maybe (fromMaybe)

agenda :: [(String, String)]
agenda = [("Ana", "600 111 222"), ("Luis", "600 333 444")]

aviso :: Maybe String -> String
aviso Nothing  = "no está en la agenda"
aviso (Just t) = t

main :: IO ()
main = do
  putStrLn (aviso (lookup "Luis" agenda))
  putStrLn (fromMaybe "no está" (lookup "Eva" agenda))
