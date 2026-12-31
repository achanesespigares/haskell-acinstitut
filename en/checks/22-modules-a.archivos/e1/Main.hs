import qualified Data.Map.Strict as Map
import Words (wordsIn)

main :: IO ()
main = print (Map.toList (frequencies (wordsIn "the the")))
