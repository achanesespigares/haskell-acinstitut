from dataclasses import dataclass

@dataclass
class Num:
    n: int

@dataclass
class X:
    pass

@dataclass
class Mul:
    a: object
    b: object

@dataclass
class Exp:
    a: object

def diff(e):
    match e:
        case Num(_):
            return Num(0)
        case X():
            return Num(1)
        case Mul(f, g):
            return ("+", Mul(diff(f), g), Mul(f, diff(g)))

print(diff(Mul(X(), X())))
print(diff(Exp(X())))
