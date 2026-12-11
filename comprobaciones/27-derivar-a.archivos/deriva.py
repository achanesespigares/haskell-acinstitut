from dataclasses import dataclass

@dataclass
class Num:
    n: int

@dataclass
class X:
    pass

@dataclass
class Por:
    a: object
    b: object

@dataclass
class Exp:
    a: object

def deriva(e):
    match e:
        case Num(_):
            return Num(0)
        case X():
            return Num(1)
        case Por(f, g):
            return ("+", Por(deriva(f), g), Por(f, deriva(g)))

print(deriva(Por(X(), X())))
print(deriva(Exp(X())))
