module PiggyBank (PiggyBank(..), empty, putIn, takeOut, howMuch) where

newtype PiggyBank = PiggyBank Int

empty :: PiggyBank
empty = PiggyBank 0

putIn :: Int -> PiggyBank -> PiggyBank
putIn n (PiggyBank m) = PiggyBank (m + max 0 n)

takeOut :: Int -> PiggyBank -> Maybe PiggyBank
takeOut n (PiggyBank m)
  | n > m     = Nothing
  | otherwise = Just (PiggyBank (m - n))

howMuch :: PiggyBank -> Int
howMuch (PiggyBank m) = m
