-- The lab sends the programs to the Playground with this same GHC.
import Data.Version (showVersion)
import System.Info (fullCompilerVersion)

main :: IO ()
main = putStrLn ("GHC " ++ showVersion fullCompilerVersion)
