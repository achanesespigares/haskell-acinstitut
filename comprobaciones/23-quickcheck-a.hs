-- Capítulo 23: cada afirmación sobre QuickCheck, con 50 semillas fijas (1 a 50).
-- QuickCheck elige los datos al azar; con la semilla fija, cada ejecución da lo mismo.
-- No se guarda la salida de una ejecución: se resume lo que el texto afirma de todas.
import Data.Char (isAlpha, isAscii, toLower)
import Data.List (nub, sort)
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)

alReves :: [Int] -> [Int]
alReves []       = []
alReves (x : xs) = alReves xs ++ [x]

prop_dosVeces :: [Int] -> Bool
prop_dosVeces xs = alReves (alReves xs) == xs

prop_girar :: [Int] -> [Int] -> Bool
prop_girar xs ys = alReves (xs ++ ys) == alReves xs ++ alReves ys

prop_girarBien :: [Int] -> [Int] -> Bool
prop_girarBien xs ys = alReves (xs ++ ys) == alReves ys ++ alReves xs

esPrimo :: Int -> Bool
esPrimo n = n > 1 && all (\d -> n `mod` d /= 0) (takeWhile (\d -> d * d <= n) [2 ..])

prop_euler :: Int -> Property
prop_euler n = n >= 0 ==> esPrimo (n * n + n + 41)

-- el Par tramposo del capítulo 20, sin shrink
data Par a = Par a a deriving (Show, Read, Eq)

instance Functor Par where
  fmap f (Par x y) = Par (f y) (f x)

instance Arbitrary a => Arbitrary (Par a) where
  arbitrary = Par <$> arbitrary <*> arbitrary

prop_fmapId :: Par Int -> Bool
prop_fmapId p = fmap id p == p

-- el mismo Par, con los dos shrink (apartado 6 y ejercicio 7)
newtype ParA = ParA (Par Int) deriving Show
newtype ParB = ParB (Par Int) deriving Show

instance Arbitrary ParA where
  arbitrary = ParA <$> (Par <$> arbitrary <*> arbitrary)
  shrink (ParA (Par x y)) = [ParA (Par a b) | (a, b) <- shrink (x, y)]

instance Arbitrary ParB where
  arbitrary = ParB <$> (Par <$> arbitrary <*> arbitrary)
  shrink (ParB (Par x y)) = [ParB (Par a y) | a <- shrink x] ++ [ParB (Par x b) | b <- shrink y]

-- las fracciones del capítulo 14
data Fraccion = Fraccion Int Int deriving (Show, Read)

instance Eq Fraccion where
  Fraccion a b == Fraccion c d = a * d == b * c

instance Arbitrary Fraccion where
  arbitrary = Fraccion <$> arbitrary <*> arbitrary

prop_trans :: Fraccion -> Fraccion -> Fraccion -> Property
prop_trans a b c = (a == b && b == c) ==> a == c

pequena :: Gen Fraccion
pequena = do
  a <- elements [0, 1, 2]
  b <- elements [0, 1, 2]
  return (Fraccion a b)

positiva :: Gen Fraccion
positiva = do
  a <- arbitrary
  b <- choose (1, 10)
  return (Fraccion a b)

transCon :: Gen Fraccion -> Property
transCon g = forAll g (\a -> forAll g (\b -> forAll g (\c -> (a == b && b == c) ==> a == c)))

-- las dos limpias
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

limpia2 :: Char -> Char
limpia2 c
  | c >= 'a' && c <= 'z' = c
  | c >= 'A' && c <= 'Z' = toLower c
  | otherwise            = ' '

palabras2 :: String -> [String]
palabras2 texto = words (map limpia2 texto)

prop_igual :: String -> Bool
prop_igual t = palabras t == palabras2 t

ordenada :: [Int] -> Bool
ordenada (x : y : zs) = x <= y && ordenada (y : zs)
ordenada _            = True

-- probar con 50 semillas y resumir
con :: Testable p => Int -> Int -> p -> IO Result
con veces s = quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False, maxSuccess = veces }

semillas :: Testable p => Int -> [Int] -> p -> IO [Result]
semillas veces ss p = mapM (\s -> con veces s p) ss

fallos :: [Result] -> [[String]]
fallos rs = [failingTestCase r | r@Failure{} <- rs]

cuenta :: String -> [Result] -> IO ()
cuenta nombre rs = putStrLn (nombre ++ ": " ++ show (length [() | Success{} <- rs]) ++ " OK, "
  ++ show (length (fallos rs)) ++ " fallan, " ++ show (length [() | GaveUp{} <- rs]) ++ " se rinden, de "
  ++ show (length rs))

distintos :: [Result] -> IO ()
distintos rs = putStrLn ("  contraejemplos: " ++ show (sort (nub (fallos rs))))

cumplen :: String -> ([String] -> Bool) -> [Result] -> IO ()
cumplen que p rs = putStrLn ("  " ++ que ++ ": " ++ show (length (filter p (fallos rs))) ++ " de " ++ show (length (fallos rs)))

medioCero :: [String] -> Bool
medioCero [_, b, _] = let Fraccion _ d = read b in d == 0
medioCero _         = False

distintosPar :: [String] -> Bool
distintosPar [p] = let Par x y = read p :: Par Int in x /= y
distintosPar _   = False

letraRara :: [String] -> Bool
letraRara [t] = case read t of
  [c] -> isAlpha c && not (isAscii c)
  _   -> False
letraRara _ = False

main :: IO ()
main = do
  let todas = [1 .. 50]
  putStrLn "-- 1 · La primera propiedad"
  semillas 100 todas prop_dosVeces >>= cuenta "prop_dosVeces"

  putStrLn "-- 2 · Un contraejemplo, encogido"
  rs <- semillas 100 todas prop_girar
  cuenta "prop_girar" rs
  distintos rs
  print (alReves ([0] ++ [1]), alReves [0] ++ alReves [1], prop_girar [0] [1])
  semillas 100 todas prop_girarBien >>= cuenta "prop_girarBien"

  putStrLn "-- 3 · Lo que no ve"
  rs <- semillas 100 todas prop_euler
  cuenta "prop_euler" rs
  distintos rs
  print (40 * 40 + 40 + 41, 41 * 41, 49 * 49 + 49 + 41, 47 * 53 :: Int)
  semillas 10000 [1 .. 5] (\n -> n < (1000 :: Int)) >>= cuenta "n < 1000, con 10000 pruebas"
  semillas 10000 [1 .. 5] (\n -> abs n <= (99 :: Int)) >>= cuenta "|n| <= 99, con 10000 pruebas"

  putStrLn "-- 4 · Las leyes, a prueba"
  rs <- semillas 100 todas prop_fmapId
  cuenta "prop_fmapId (sin shrink)" rs
  cumplen "con dos números distintos" distintosPar rs
  putStrLn ("  encogidas: " ++ show (sum [numShrinks r | r@Failure{} <- rs]))
  print (fmap id (Par 0 1 :: Par Int), prop_fmapId (Par 0 1))
  rs <- semillas 100 todas prop_trans
  cuenta "prop_trans" rs
  cumplen "con la fracción del medio de denominador 0" medioCero rs

  putStrLn "-- 5 · La grieta del 22"
  rs <- semillas 100 todas prop_igual
  cuenta "prop_igual" rs
  cumplen "un solo carácter, letra y no ASCII" letraRara rs
  print (palabras "El ñu", palabras2 "El ñu")
  print (show "\15034", isAlpha '\15034', limpia '\15034', limpia2 '\15034')
  print (length (filter isAscii ['\0' ..]), '\127')

  putStrLn "-- 6 · Dentro de QuickCheck"
  rs <- semillas 100 todas (transCon pequena)
  cuenta "transitiva con pequena" rs
  cumplen "con la fracción del medio de denominador 0" medioCero rs
  rs <- semillas 100 todas (\(ParA p) -> prop_fmapId p)
  cuenta "prop_fmapId con el shrink de las parejas" rs
  distintos rs

  putStrLn "-- Conexiones"
  print (27 ^ 5 + 84 ^ 5 + 110 ^ 5 + 133 ^ 5 :: Integer, 144 ^ 5 :: Integer)

  putStrLn "-- Ejercicios"
  rs <- semillas 100 todas (\xs -> alReves xs == xs)
  cuenta "1 · alReves xs == xs" rs
  distintos rs
  semillas 100 todas (\xs ys -> length (xs ++ ys) == length xs + length (ys :: [Int])) >>= cuenta "2 · longitudes"
  semillas 100 todas (\xs -> ordenada (sort xs)) >>= cuenta "3 · ordenada (sort xs)"
  semillas 100 todas (\xs -> ordenada ((\_ -> []) (xs :: [Int]))) >>= cuenta "3 · ordenada ((\\_ -> []) xs)"
  print (palabras "Año nuevo", palabras2 "Año nuevo")
  semillas 100 todas (\n -> n * n >= (0 :: Int)) >>= cuenta "5 · n * n >= 0"
  print (3037000500 * 3037000500 :: Int)
  rs <- semillas 100 todas (\p -> fmap ((+ 1) . (* 2)) p == fmap (+ 1) (fmap (* 2) (p :: Par Int)))
  cuenta "6 · segunda ley con el Par tramposo" rs
  cumplen "con dos números distintos" distintosPar rs
  print (fmap ((+ 1) . (* 2)) (Par 0 1 :: Par Int), fmap (+ 1) (fmap (* 2) (Par 0 1 :: Par Int)))
  rs <- semillas 100 todas (\(ParB p) -> prop_fmapId p)
  cuenta "7 · prop_fmapId con el shrink de dos listas" rs
  distintos rs
  semillas 100 todas (transCon positiva) >>= cuenta "8 · transitiva con positiva"
