import Debug.Trace (trace)

-- Ejercicio 8: cuántas veces se abre la caja de doble 5 (compilado sin -O, como todo el libro).

doble :: Int -> Int
doble x = trace "calculo" (2 * x)

main :: IO ()
main = do
  print (doble 5 + doble 5)
  let y = doble 5
  print (y + y)
