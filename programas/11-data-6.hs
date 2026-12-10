data Lista = Vacia | Vagon Int Lista

longitud :: Lista -> Int
longitud Vacia           = 0
longitud (Vagon _ resto) = 1 + longitud resto

main :: IO ()
main = print (longitud (Vagon 12 (Vagon 7 Vacia)))
