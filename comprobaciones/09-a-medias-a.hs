import Data.Char (toUpper)

suma :: Int -> Int -> Int
suma x y = x + y

doble :: Int -> Int
doble x = 2 * x

grita :: String -> String
grita = map toUpper

total :: [Int] -> Int
total = foldr (+) 0

sinCeros :: [Int] -> [Int]
sinCeros = filter (/= 0)

cuadruple :: Int -> Int
cuadruple = doble . doble

primeroYSegundo :: Int -> Int -> (Int, Int)
primeroYSegundo x y = (x, y)

tique :: [Int]
tique = [12, 7, 30, 5]

main :: IO ()
main = do
  print (suma 10 5, map (suma 10) [1, 2, 3], (*) 3 4, ((*) 3) 5)
  print ((doble . (+ 1)) 5, ((+ 1) . doble) 5, map (doble . (+ 1)) [12, 7])
  print (map doble (map (+ 1) tique), map (\x -> doble (x + 1)) tique, map (doble . (+ 1)) tique)
  print (grita "hola", total tique, sinCeros [3, 0, 0, 5, 0], cuadruple 5)
  print $ length $ filter even [1 .. 10 :: Int]
  print (map (primeroYSegundo 0) [1, 2], map (flip primeroYSegundo 0) [1, 2])
  print (uncurry (+) (3, 4 :: Int), curry fst (1 :: Int) (2 :: Int))
  print ((length . show) (2026 :: Int), flip (-) 1 (10 :: Int), foldl (flip (:)) [] [1, 2, 3 :: Int])
