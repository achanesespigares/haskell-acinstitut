module Hucha (Hucha(..), vacia, mete, saca, cuanto) where

newtype Hucha = Hucha Int

vacia :: Hucha
vacia = Hucha 0

mete :: Int -> Hucha -> Hucha
mete n (Hucha m) = Hucha (m + max 0 n)

saca :: Int -> Hucha -> Maybe Hucha
saca n (Hucha m)
  | n > m     = Nothing
  | otherwise = Just (Hucha (m - n))

cuanto :: Hucha -> Int
cuanto (Hucha m) = m
