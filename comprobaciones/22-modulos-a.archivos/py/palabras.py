__all__ = ["palabras"]

def _limpia(c):
    return c.lower() if c.isalpha() else " "

def palabras(texto):
    return "".join(map(_limpia, texto)).split()
