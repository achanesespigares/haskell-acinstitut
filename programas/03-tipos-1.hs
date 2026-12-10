-- visualizador: {"tipos": "corto"}
corto :: Bool
corto = length "sol" < 5

main :: IO ()
main = print corto
