"""codigo.py · traduce los programas del libro (los de los capítulos y los de comprobaciones/) con nombres.txt.

Solo cambia los nombres, los textos entre comillas y los comentarios: ni una instrucción ni una línea. Así cada programa inglés
es el español con otros nombres, y se puede comprobar (en/comprobaciones/bloques.py). Después vuelve a poner en columna lo que
estaba en columna (los = de unas ecuaciones, las flechas de un case, los comentarios).

    python3 en/codigo.py ARCHIVO [CAPITULO]     escribe la traducción de un .hs, un .ordenes u otro archivo de una comprobación
    from codigo import traduce, ordenes         traduce(texto, "07", avisa=lista)

nombres.txt: «español⟹inglés», una línea por nombre, texto entre comillas, carácter, comentario (-- …) o razón ({ … }).
  [07]         solo en ese capítulo y en sus comprobaciones; [07-2], solo en ese programa; [07a], solo en esa comprobación
  {Nodo}       solo en las ecuaciones donde sale «Nodo» (la d de un Nodo es r, y la d de una fracción sigue siendo d)
  $…           una frase de las órdenes de la terminal o de un bloque de texto, tal cual
"""
import re
import sys
from pathlib import Path

EN = Path(__file__).resolve().parent
TROZO = re.compile(r"(?P<com>--(?=[ \n]|$)[^\n]*|(?<=  )#(?= )[^\n]*|\{-(?!#).*?-\})|(?P<cad>\"(?:[^\"\\\n]|\\.)*\")"
                   r"|(?P<razon>\{ (?!\w+ = )[^{}\n]*[^\W\d_]{2}[^{}\n]* \})"
                   r"|(?P<nom>[^\W\d][\w']*)|(?P<car>'(?:[^'\\\n]|\\(?:\d+|x[0-9a-fA-F]+|.))')"
                   r"|(?P<num>\d[\w]*(?:\.\d\w*)?)|(?P<otro>.)", re.S)
F = EN / "comprobaciones" / "no-se-traducen.txt"
CONOCIDOS = {x for l in F.read_text(encoding="utf-8").splitlines() for x in ([l] if re.match(r"\"|--|'|\{ ", l) else l.split())} if F.exists() else set()


def lee():
    reglas = []                                                      # (ámbito o None, contexto o None, español, inglés)
    vistos = {}
    for n, l in enumerate((EN / "nombres.txt").read_text(encoding="utf-8").splitlines(), 1):
        if not l.strip() or l.startswith("# "):
            continue
        if l.count("⟹") != 1:
            raise SystemExit(f"nombres.txt:{n}: hace falta un «⟹» y solo uno")
        a, b = l.split("⟹")
        m = re.match(r"(?:\[([\w-]+(?:,[\w-]+)*)\])?(?:\{([^}]+)\})? ?(.*)", a, re.S) if a[0] == "[" or re.match(r"\{[^ ]", a) else None
        ambitos, contexto, k = (m.group(1).split(",") if m.group(1) else [None], m.group(2), m.group(3)) if m else ([None], None, a)
        for c in ambitos:
            if (c, contexto, k) in vistos:
                raise SystemExit(f"nombres.txt:{n}: «{k}» ya está en la línea {vistos[c, contexto, k]}")
            vistos[c, contexto, k] = n
            reglas.append((c, contexto, k, b))
    return reglas


REGLAS = lee()


def tabla(capitulo):
    """capitulo: «08», «08-3» (el programa de una traza) o «08a» (una comprobación): lo de todos, lo de su capítulo y, encima, lo suyo.
    Devuelve la tabla y las reglas que dependen de lo que haya en la ecuación."""
    c = capitulo or ""
    out, con = {}, []
    for ambito in dict.fromkeys((None, c[:2], c)):
        for a, x, k, b in REGLAS:
            if a == ambito:
                if x:
                    con.append((x, k, b))
                else:
                    out[k] = b
    return out, con


def ambito(ruta):
    """El capítulo de un programa: 08-plegar-3 → 08-3; 08-plegar-a → 08a."""
    r = Path(ruta)
    for x in [r.stem] + [p.stem for p in r.parents]:
        if m := re.match(r"(\d\d)-.*-([a-z])$", x):
            return m.group(1) + m.group(2)
        if m := re.match(r"(\d\d)-.*-(\d+)$", x):
            return f"{m.group(1)}-{m.group(2)}"
    return r.stem[:2] if r.stem[:2].isdigit() else None


BLOQUE = re.compile(r"^( *)(`{3,})([^\n]*)\n(.*?)^\1\2 *$", re.S | re.M)


def bloques(texto, capitulo):
    """Todos los bloques de un capítulo, en orden: (match, ámbito). El ámbito es «14-4» si es el programa de la traza 14-clases-4
    (el que va justo antes de su visualizador), y «14» si no."""
    out, previo = [], None
    for m in BLOQUE.finditer(texto):
        out.append([m, capitulo])
        if m.group(3).strip() == "haskell":
            previo = out[-1]
        elif "anywidget" in m.group(3) and previo and (a := re.search(r'"archivo":"[^"]*?-(\d+)\.json"', m.group(4))):
            previo[1], previo = f"{capitulo}-{a.group(1)}", None
    return [tuple(x) for x in out]


def ecuaciones(t):
    """El texto, partido en ecuaciones: una línea y las que siguen, más a la derecha."""
    out, base = [], None
    for l in t.splitlines(keepends=True):
        s = len(l) - len(l.lstrip(" "))
        if not l.strip() or (out and base is not None and s > base):
            if out:
                out[-1] += l
            else:
                out.append(l)
            continue
        out.append(l)
        base = s
    return out


def traduce(t, capitulo=None, avisa=None, alinear=True):
    tab, con = tabla(capitulo)

    def trozo(parte):
        suya = {**tab, **{k: b for x, k, b in con if x in parte}} if con else tab

        def cambia(m):
            s, g = m.group(), m.lastgroup
            if s in suya:
                return suya[s]
            if g == "nom" and s.rstrip("'") in suya and s.rstrip("'") != s:      # acc', una letra más
                return suya[s.rstrip("'")] + s[len(s.rstrip("'")):]
            if g == "nom" and "_" in s and s not in CONOCIDOS and re.fullmatch(r"_?\w+", s):
                p = [suya.get(x, x) for x in s.split("_")]
                if "_".join(p) != s:
                    return "_".join(p)
            if avisa is not None and g not in ("otro", "num") and s not in CONOCIDOS and (g != "cad" or re.search(r"[^\W\d_]", re.sub(r"%[-\d.]*[a-zA-Z]|\\.", " ", s))):
                avisa.append((g, s))
            return s
        return TROZO.sub(cambia, parte)

    marcas, base = [], t
    for k in sorted((k for k in tab if k.startswith("$")), key=len, reverse=True):
        if k[1:] in t:
            marcas.append(tab[k])
            t = t.replace(k[1:], f"\x00{len(marcas) - 1}\x01")
    nuevo = "".join(trozo(x) for x in ecuaciones(t))
    nuevo = re.sub(r"\x00(\d+)\x01", lambda m: marcas[int(m.group(1))], nuevo)
    nuevo = alinea(base, nuevo) if alinear and nuevo != base else nuevo
    # GHC rellena el nombre del módulo hasta 16 letras: «Compiling Words            ( Words.hs, …»
    return re.sub(r"(\] Compiling )(\S+) +(?=\( )", lambda m: f"{m[1]}{m[2]:<16} ", nuevo)


CELDA = re.compile(r"--(?=[ \n]|$).*|\{ [^{}]*[^\W\d_]{2}[^{}]* \}|(?:\"(?:[^\"\\]|\\.)*\"|[^\s\"]|\")+")
FIJO = re.compile(r"(?:=|->|<-|\||::|==|--.*|\{ .*|\+|=>|/=)$", re.S)


def alinea(es, en):
    """Con otros nombres, las columnas se mueven: lo que estaba en columna vuelve a estar en columna."""
    a, b = es.split("\n"), en.split("\n")
    if len(a) != len(b):
        return en
    ca = [[(m.start(), m.group()) for m in CELDA.finditer(x)] for x in a]
    cb = [[(m.start(), m.group()) for m in CELDA.finditer(x)] for x in b]
    buenas = [len(x) == len(y) and len(x) > 0 for x, y in zip(ca, cb)]
    margen = min((x[0][0] for x in ca if x), default=0)

    def hueco(i, k):
        return ca[i][k][0] - (ca[i][k - 1][0] + len(ca[i][k - 1][1])) if k else None
    padre = {}

    def raiz(x):
        while padre.setdefault(x, x) != x:
            x = padre[x]
        return x
    porfinal, grupos = set(), {}
    firma = [any(x == "::" for _, x in l) for l in ca]

    def juntas(i, k, j, q):
        """Dos celdas en la misma columna, ¿estaban en columna, o es casualidad?"""
        x, y, gi, gj = ca[i][k][1], ca[j][q][1], hueco(i, k), hueco(j, q)
        if gi >= 2 and gj >= 2:
            return True
        if firma[i] != firma[j]:
            return False
        fijas = bool(FIJO.match(x)) + bool(FIJO.match(y))
        if fijas == 2:
            return (x != "::" and not (x == "->" and firma[i])) or gi >= 2 or gj >= 2
        return fijas == 0 and (gi >= 2 or gj >= 2)
    for i in range(len(a) - 1):
        j = i + 1
        if not (buenas[i] and buenas[j]):
            continue
        for k, (c, x) in enumerate(ca[i]):
            for q, (c2, y) in enumerate(ca[j]):
                gi, gj = hueco(i, k), hueco(j, q)
                if c == c2 and c > margen:
                    if k and q and juntas(i, k, j, q):
                        padre[raiz((i, k))] = raiz((j, q))
                    elif k and not q and c - margen >= 6:
                        padre[raiz((i, k))] = raiz((j, q))
                    elif not k and not q and (i, k) in padre:
                        padre[raiz((i, k))] = raiz((j, q))
                    elif not k and q and (i, k) in padre:
                        padre[raiz((i, k))] = raiz((j, q))
                elif k and q and c + len(x) == c2 + len(y) and gi >= 2 and gj >= 2:
                    porfinal |= {(i, k), (j, q)}
                    padre[raiz((i, k))] = raiz((j, q))
    for x in list(padre):
        grupos.setdefault(raiz(x), []).append(x)
    grupos = {r: g for r, g in grupos.items() if len(g) > 1}
    de = {x: r for r, g in grupos.items() for x in g}
    pos = [[c for c, _ in x] for x in cb]

    def natural(i, k, g):
        return pos[i][k - 1] + len(cb[i][k - 1][1]) + g
    sueltas = [(ca[i][k][0], 1, (i, k)) for i in range(len(a)) if buenas[i] for k in range(len(ca[i])) if (i, k) not in de]
    orden = sueltas + [(min(ca[i][k][0] for i, k in g), 0, r) for r, g in grupos.items()]
    # cada celda, después de la que tiene a su izquierda
    pendientes, hechas = sorted(orden), set()
    while pendientes:
        for n, (c, s, r) in enumerate(pendientes):
            g = [r] if s else grupos[r]
            if all(k == 0 or (i, k - 1) in hechas for i, k in g):
                break
        else:
            return en
        pendientes.pop(n)
        if s:
            i, k = r
            pos[i][k] = ca[i][k][0] if k == 0 else natural(i, k, hueco(i, k))
        else:
            dentro = [(i, k) for i, k in g if k]
            h = min(hueco(i, k) for i, k in dentro) if dentro else 0
            if any(x in porfinal for x in g):
                fin = max(natural(i, k, h) + len(cb[i][k][1]) for i, k in dentro)
                for i, k in g:
                    pos[i][k] = fin - len(cb[i][k][1])
            else:
                col = max([natural(i, k, h) for i, k in dentro], default=ca[g[0][0]][g[0][1]][0])
                for i, k in g:
                    pos[i][k] = col
        hechas |= set(g)
    out = []
    for i, x in enumerate(b):
        if not buenas[i]:
            out.append(x)
            continue
        l = ""
        for k, (_, y) in enumerate(cb[i]):
            l = l.ljust(pos[i][k]) + y
        out.append(l + x[len(x.rstrip(" ")):])
    return "\n".join(out)


def ordenes(t, capitulo=None, avisa=None):
    """Las órdenes de la terminal de una comprobación, y sus archivos que no son de Haskell: las frases de la tabla que empiezan
    por «$» y, después, los textos entre comillas, los comentarios y los nombres."""
    tab, _ = tabla(capitulo)
    frases = {k[1:]: v for k, v in tab.items() if k.startswith("$")}
    for k, v in tab.items():
        if k[0] in "\"'" or k.startswith("--"):
            frases[k] = v
    marcas = []
    for k in sorted(frases, key=len, reverse=True):
        if k in t:
            marcas.append(frases[k])
            t = t.replace(k, f"\x00{len(marcas) - 1}\x01")

    def cambia(m):
        s = m.group()
        if s[0] in "\\\x00%":
            return s
        if s in tab:
            return tab[s]
        if s.rstrip("'") in tab:
            return tab[s.rstrip("'")] + s[len(s.rstrip("'")):]
        if "_" in s and "_".join(tab.get(x, x) for x in s.split("_")) != s:
            return "_".join(tab.get(x, x) for x in s.split("_"))
        if avisa is not None and s not in CONOCIDOS:
            avisa.append(("orden", s))
        return s
    t = re.sub(r"\\+[ntr\"0]|\x00\d+\x01|%[a-z]|[^\W\d][\w']*", cambia, t)
    while "\x00" in t:
        t = re.sub(r"\x00(\d+)\x01", lambda m: marcas[int(m.group(1))], t)
    return t


if __name__ == "__main__":
    f, avisos = Path(sys.argv[1]), []
    cap = sys.argv[2] if len(sys.argv) > 2 else ambito(f)
    t = f.read_text(encoding="utf-8")
    sys.stdout.write(traduce(t, cap, avisos) if f.suffix == ".hs" else ordenes(t, cap, avisos))
    for a in dict.fromkeys(avisos):
        print("·", *a, file=sys.stderr)
