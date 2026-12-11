-- El laboratorio manda los programas al Playground con este mismo GHC.
import Data.Version (showVersion)
import System.Info (fullCompilerVersion)

main :: IO ()
main = putStrLn ("GHC " ++ showVersion fullCompilerVersion)
