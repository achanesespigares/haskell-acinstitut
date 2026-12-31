main = print vat
finalPrice p = p + vat
  where vat = p * 0.21
