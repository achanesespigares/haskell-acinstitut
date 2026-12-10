data Semaforo = Rojo | Ambar | Verde

siguiente :: Semaforo -> Semaforo
siguiente s = case s of
  Rojo  -> Verde
  Verde -> Ambar
  Ambar -> Rojo

nombre :: Semaforo -> String
nombre Rojo  = "rojo"
nombre Ambar = "ámbar"
nombre Verde = "verde"

main :: IO ()
main = putStrLn (nombre (siguiente Rojo))
