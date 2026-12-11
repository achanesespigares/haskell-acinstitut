import Data.Char (isAlpha, toLower)
import Data.List (nub)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import Test.QuickCheck
import Test.QuickCheck.Random (mkQCGen)

-- la versión del capítulo, con String
limpia :: Char -> Char
limpia c
  | isAlpha c = toLower c
  | otherwise = ' '

palabras :: String -> [String]
palabras texto = words (map limpia texto)

frecuencias :: [String] -> Map.Map String Int
frecuencias ps = Map.fromListWith (+) [(p, 1) | p <- ps]

-- la cuenta lenta, a lo sencillo (capítulo 25)
cuentaLenta :: [String] -> Map.Map String Int
cuentaLenta ps = Map.fromList [ (p, length (filter (== p) ps)) | p <- nub ps ]

-- la versión con Text
palabrasT :: T.Text -> [T.Text]
palabrasT texto = T.words (T.map limpia texto)

frecuenciasT :: [T.Text] -> Map.Map T.Text Int
frecuenciasT ps = Map.fromListWith (+) [(p, 1) | p <- ps]

texto :: Gen String
texto = listOf (elements "aAáÁñÑ ,.¡!-\n")

prop_exacta :: Property
prop_exacta = forAll texto (\t -> frecuencias (palabras t) == cuentaLenta (palabras t))

prop_total :: Property
prop_total = forAll texto (\t -> sum (Map.elems (frecuencias (palabras t))) == length (palabras t))

prop_text :: Property
prop_text = forAll texto (\t ->
  Map.toList (frecuencias (palabras t))
    == [ (T.unpack p, n) | (p, n) <- Map.toList (frecuenciasT (palabrasT (T.pack t))) ])

cuenta :: String -> Map.Map String Int
cuenta t = frecuencias (palabras t)

-- cortar en k; con bien, las letras del corte pasan a la primera mitad
partir :: Bool -> Int -> String -> (String, String)
partir bien k t
  | bien      = (a ++ resto, b')
  | otherwise = (a, b)
  where
    (a, b) = splitAt k t
    (resto, b') = span isAlpha b

prop_corte :: Bool -> Property
prop_corte bien =
  forAllShrink texto (shrinkList (const [])) (\t ->
    forAllShrink (choose (0, length t)) shrinkIntegral (\k ->
      let (a, b) = partir bien k t
      in Map.unionWith (+) (cuenta a) (cuenta b) == cuenta t))

-- con la semilla s, sin escribir nada
pasa :: Property -> Int -> IO Bool
pasa p s = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen s, 0), chatty = False } p
  return (isSuccess r)

cuantas :: String -> Property -> IO ()
cuantas nombre p = do
  oks <- mapM (pasa p) [1 .. 50]
  putStrLn (nombre ++ ": pasa con " ++ show (length (filter id oks)) ++ " semillas de 50")

-- lo que escribe quickCheck, sin las líneas de progreso
escribe :: Property -> IO ()
escribe p = do
  r <- quickCheckWithResult stdArgs { replay = Just (mkQCGen 1, 0), chatty = False } p
  putStr (output r)

main :: IO ()
main = do
  escribe prop_exacta
  escribe prop_total
  cuantas "prop_exacta" prop_exacta
  cuantas "prop_total" prop_total
  cuantas "prop_text" prop_text
  cuantas "prop_corte bien" (prop_corte True)
  cuantas "prop_corte justo" (prop_corte False)
  escribe (prop_corte False)
