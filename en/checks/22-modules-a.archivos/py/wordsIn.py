__all__ = ["wordsIn"]

def _clean(c):
    return c.lower() if c.isalpha() else " "

def wordsIn(text):
    return "".join(map(_clean, text)).split()
