"""trazas.py · lo que grabaron GHC, GHCi y Lean, en los dos idiomas: ¿es el mismo programa con otros nombres?

    python3 en/comprobaciones/trazas.py [14 15…] [--todo]

Recorre cada archivo de datos/ y el suyo de en/datos/. Tienen que tener los mismos pasos, las mismas reglas, las mismas líneas y la
misma memoria; los nombres, los de nombres.txt. Las marcas de la pizarra son columnas, que cambian con el largo de los nombres: se
comprueba que haya las mismas y que señalen el trozo que les toca. Lo que sale es lo que hay que mirar.
"""
import json
import re
import sys
from pathlib import Path

EN = Path(__file__).resolve().parent.parent
RAIZ = EN.parent
sys.path.insert(0, str(EN))
import codigo  # noqa: E402

solo = [a for a in sys.argv[1:] if a[0] != "-"]
# lo que escriben las herramientas del libro
FRASES = {"programa": "program", "código de salida": "exit code"}
COLUMNAS = {"col", "colfin", "columna", "hasta"}
# las frases (las traduce la tabla de textos/), lo que se escribe y los nombres de archivo no se enseñan
TEXTO = {"titulo", "para", "cierre", "dice", "por", "id", "fuente", "huella", "mensajes", "salida", "escribe"}


def igual(a, b, amb):
    if a == b or codigo.traduce(a, amb) == b or codigo.traduce(a, amb, alinear=False) == b or codigo.ordenes(a, amb) == b:
        return True
    limpio = lambda t: re.sub(r"\s+", " ", re.sub(r":\d+:\d+|\((\d+),\d+\)-\((\d+),\d+\)", "", t)).strip()  # noqa: E731
    for x, y in FRASES.items():
        a = re.sub(rf"\b{x}\b", y, a)
    return limpio(codigo.traduce(a, amb, alinear=False)) == limpio(b)


def mira(a, b, ruta, amb, out):
    if type(a) is not type(b):
        out.append((ruta, a, b))
    elif isinstance(a, dict):
        for k in {**a, **b}:
            if k not in a or k not in b:
                out.append((f"{ruta}.{k}", a.get(k, "∅"), b.get(k, "∅")))
            elif k == "marcas":
                if [m[0] for m in a[k]] != [m[0] for m in b[k]]:
                    out.append((f"{ruta}.marcas", a[k], b[k]))
                elif "expr" in a:
                    for x, y in zip(a[k], b[k]):
                        p, q = a["expr"][x[1]:x[2]], b["expr"][y[1]:y[2]]
                        if not igual(p, q, amb):
                            out.append((f"{ruta}.marca", p, q))
            elif k not in COLUMNAS:
                mira(a[k], b[k], f"{ruta}.{k}", amb, out)
    elif isinstance(a, str) and ruta.split(".")[-1].split("[")[0] in TEXTO:
        pass
    elif isinstance(a, list):
        if len(a) != len(b):
            out.append((f"{ruta}#", len(a), len(b)))
        for i, (x, y) in enumerate(zip(a, b)):
            mira(x, y, f"{ruta}[{i}]", amb, out)
    elif isinstance(a, str):
        if not igual(a, b, amb):
            out.append((ruta, a, b))
    elif a != b:
        out.append((ruta, a, b))


total = distintos = pasos = 0
for p in sorted((EN / "datos").rglob("[0-9]*.json")):
    if solo and p.name[:2] not in solo:
        continue
    total += 1
    n = re.search(r"-(\d+)\.json$", p.name)[1]
    es = next(q for q in (RAIZ / p.parent.relative_to(EN)).glob(f"{p.name[:2]}-*-{n}.json"))
    a, b = (json.loads(f.read_text(encoding="utf-8")) for f in (es, p))
    pasos += len(b.get("pasos", []))
    out = []
    mira(a, b, "", f"{p.name[:2]}-{n}", out)
    if out:
        distintos += 1
        tipos = {}
        for r, x, y in out:
            tipos.setdefault(re.sub(r"\[\d+\]", "", r), []).append((str(x)[:90], str(y)[:90]))
        print(p.stem)
        for k, v in tipos.items():
            pares = list(dict.fromkeys(v))
            print(f"    {k} ({len(v)}): " + " · ".join(f"{x} → {y}" for x, y in pares[: None if "--todo" in sys.argv else 4]))
print(f"{total} grabaciones, {pasos} pasos, {distintos} con algo que mirar")
