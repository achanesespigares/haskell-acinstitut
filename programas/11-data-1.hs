-- visualizador: {"tipos": "grande"}
data Figura = Circulo Double | Rectangulo Double Double

grande :: Figura
grande = Rectangulo 10 20

main :: IO ()
main = print 1
