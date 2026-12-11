#!/usr/bin/env python3
"""trazar.py · compila cada programa del libro con GHC y lo reescribe paso a paso.

Para cada programas/NN-nombre-k.hs:
  1. lo copia a una carpeta fija (RUTA) y lo compila como lo harías tú (ORDEN). Lo que diga GHC se
     guarda tal cual y también en piezas (los errores en JSON: línea, columnas, código y mensaje).
     Si no compila, la traza se queda ahí.
  2. lo ejecuta en una pseudoterminal: lo que escribe y cómo termina.
  3. lo evalúa con herramientas/evaluador.mjs, que va reescribiendo cada expresión.
  4. comprueba el evaluador contra GHC, dos veces:
       · tiene que escribir lo mismo que el programa compilado;
       · tiene que usar las ecuaciones del programa en el mismo orden que el depurador de GHCi.
     Si algo no coincide, se para: ninguna traza sale de un evaluador que no hace lo que GHC.

Además pregunta a GHCi el tipo de cada trozo del programa (:all-types): el evaluador lo necesita para los
números, y los visualizadores de tipos lo enseñan.

Si el programa lleva una línea «-- visualizador: sin pasos», no se evalúa (solo se compila y se ejecuta).
Con «-- visualizador: {"nombres":true}», los nombres de where y de let salen en la memoria. Con
{"decide":true}, se cuenta cada pregunta que se hace para elegir ecuación o guarda. Con
{"arbol":"fib"}, se apunta el árbol de las llamadas a fib, y con {"calla":["-"]}, las restas entre números
no cuentan como paso. Con {"comparte":true}, la memoria dice
qué vagones de una lista son los de otro nombre. Con {"tipos":"corto"}, la traza no cuenta la ejecución, sino los tipos de la definición de corto. Esa línea la
pone herramientas/extraer.py, a partir de la clave "evaluador" del visualizador, y no llega al lector.

Uso:  python3 herramientas/trazar.py [programas/NOMBRE.hs ...]
"""
import json
import os
import pathlib
import pty
import re
import shutil
import signal
import subprocess
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
RUTA = pathlib.Path("/tmp/mirar-y-ver-haskell")
VERSION = "9.14.2"
GHC = pathlib.Path(os.environ.get("GHC_BIN", f"/opt/ghc-{VERSION}/bin"))
ORDEN = ["ghc", "programa.hs"]
CABAL = pathlib.Path(os.environ.get("CABAL_BIN", "/opt/cabal/bin"))
# RAIZ deja que las órdenes de una comprobación usen archivos del libro, como textos/quijote.txt.
ENTORNO = {"PATH": f"{GHC}:{CABAL}:" + os.environ["PATH"], "HOME": os.environ.get("HOME", "/root"), "LC_ALL": "C.UTF-8", "TERM": "dumb", "RAIZ": str(RAIZ)}
# Los paquetes de Hackage que usa el libro (QuickCheck, desde el 23) viven en un almacén de Cabal
# propio, aparte de lo que trae GHC. Se añade como base de paquetes extra: los programas siguen
# viendo lo de GHC y además ven esos paquetes. No se escribe en la orden que se enseña.
ALMACEN = pathlib.Path(os.environ.get("HASKELL_PAQUETES", "/opt/haskell-paquetes"))
PAQUETES = [a for db in sorted(ALMACEN.glob(f"ghc-{VERSION}*/package.db")) for a in ("-package-db", str(db))]


def ghc(*extra):
    return subprocess.run(ORDEN + PAQUETES + list(extra), cwd=RUTA, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=ENTORNO)


def prepara(fuente):
    if RUTA.exists():
        shutil.rmtree(RUTA)
    RUTA.mkdir(parents=True)
    shutil.copy(fuente, RUTA / "programa.hs")


def compila(fuente):
    """(¿compila?, lo que dice GHC, sus errores y avisos en piezas)"""
    prepara(fuente)
    piezas = []
    r = subprocess.run(ORDEN + PAQUETES + ["-v0", "-fdiagnostics-as-json", "-fno-code"], cwd=RUTA, capture_output=True, text=True, env=ENTORNO)
    for linea in (r.stdout + r.stderr).splitlines():
        if not linea.startswith("{"):
            continue
        e = json.loads(linea)
        s = e.get("span") or {}
        if not s:
            continue
        piezas.append({"nivel": e["severity"].lower(), "codigo": f"GHC-{e['code']:05d}" if e.get("code") else None,
                       "mensaje": e["message"][0], "linea": s["start"]["line"], "col": s["start"]["column"],
                       "hasta": s["end"]["column"] if s["end"]["line"] == s["start"]["line"] else None, "ayudas": e.get("hints", [])})
    prepara(fuente)
    r = ghc()
    return r.returncode == 0, r.stdout, piezas


def ejecuta(entrada, programa="./programa"):
    maestro, esclavo = pty.openpty()
    with open(entrada or os.devnull, "rb") as e:
        p = subprocess.Popen([programa], cwd=RUTA, stdin=e, stdout=esclavo, stderr=esclavo, env={"LC_ALL": "C.UTF-8"})
    os.close(esclavo)
    trozos = []
    while True:
        try:
            b = os.read(maestro, 4096)
        except OSError:
            break
        if not b:
            break
        trozos.append(b)
    os.close(maestro)
    rc = p.wait(timeout=20)
    out = {"salida": b"".join(trozos).decode("utf-8", "replace").replace("\r\n", "\n"), "codigo_salida": rc}
    if rc < 0:
        out.update(senal=signal.Signals(-rc).name, codigo_salida=None)
    return out


def conBuzon(lineas):
    """Para el depurador, un programa con getLine no puede leer del teclado: GHCi lee de ahí las órdenes.
    Se cambia cada getLine por buzon__ (del mismo largo), que da las líneas de la entrada una a una, y se pone una
    línea de import delante: por eso las líneas del depurador se cuentan una menos."""
    codigo = (RUTA / "programa.hs").read_text(encoding="utf-8")
    codigo = ("import qualified Data.IORef as R__; import qualified System.IO.Unsafe as U__\n" + re.sub(r"\bgetLine\b", "buzon__", codigo)
              + "\n\n{-# NOINLINE lineas__ #-}\nlineas__ :: R__.IORef [String]\nlineas__ = U__.unsafePerformIO (R__.newIORef " + json.dumps(lineas, ensure_ascii=False) + ")\n"
              + "buzon__ :: IO String\nbuzon__ = do { (l : ls) <- R__.readIORef lineas__; R__.writeIORef lineas__ ls; return l }\n")
    (RUTA / "buzon.hs").write_text(codigo, encoding="utf-8")


def paradas(n, acaba=True, lineas=None):
    """Dónde se va parando el depurador de GHCi: [(lin, col, lin, col), …]"""
    ordenes = ":step main\n" + ":step\n" * n
    fichero, menos = "programa.hs", 0
    if lineas is not None:
        conBuzon(lineas)
        fichero, menos = "buzon.hs", 1
    # (con un cálculo que no acaba nunca, GHCi se queda esperando: se le corta y se mira hasta dónde ha llegado)
    r = subprocess.run(["timeout", "25" if acaba else "5", "ghci", "-v1", "-ignore-dot-ghci", *PAQUETES, fichero], cwd=RUTA, input=ordenes, capture_output=True, text=True, env=ENTORNO, timeout=120)
    out = []
    for m in re.finditer(r"Stopped in [^,\s]+, " + re.escape(fichero) + r":(?:\((\d+),(\d+)\)-\((\d+),(\d+)\)|(\d+):(\d+)(?:-(\d+))?)", r.stdout):
        g = m.groups()
        t = tuple(int(x) for x in g[:4]) if g[0] else (int(g[4]), int(g[5]), int(g[4]), int(g[6] or g[5]))
        out.append((t[0] - menos, t[1], t[2] - menos, t[3]))
    return out


def tipos():
    """El tipo de cada trozo, según GHCi: {(lin, col, lin, col): tipo}. Los errores de tipos no estorban (se dejan para luego)."""
    r = subprocess.run(["ghci", "-v1", "-ignore-dot-ghci", "-fdefer-type-errors", "-w", *PAQUETES], cwd=RUTA, capture_output=True, text=True, env=ENTORNO, timeout=60,
                       input=":set +c\n:load programa.hs\n:all-types\n")
    out = {}
    for m in re.finditer(r"programa\.hs:\((\d+),(\d+)\)-\((\d+),(\d+)\): (.*)", r.stdout):
        out[tuple(int(x) for x in m.groups()[:4])] = re.sub(r"\b(GHC\.[\w.]*|Main)\.(?=[A-Z])", "", m.group(5)).replace("[Char]", "String").strip()
    return out


def arbol(codigo, nombre, sabidos, piezas):
    """La definición de un nombre, trozo a trozo, de dentro afuera y de izquierda a derecha, con el tipo de cada uno."""
    n, linea = next((i, l) for i, l in enumerate(codigo.splitlines(), 1) if re.match(re.escape(nombre) + r"\b(?!\s*::)[^=]*=(?!=)", l))
    ini = re.search(r"=\s*", linea).end()
    expr = linea[ini:]
    dentro = {(c1 - 1 - ini, c2 - ini): t for (l1, c1, l2, c2), t in sabidos.items() if l1 == l2 == n and c1 - 1 >= ini}
    errores = [p for p in piezas if p["nivel"] == "error" and p["linea"] == n]
    filas = []
    for (a, b), t in sorted(dentro.items(), key=lambda x: (x[0][1], -x[0][0])):
        txt = expr[a:b]
        simbolo = not re.match(r'[\w"(\[\'-]', txt) or (a and expr[a - 1] == "`")
        if simbolo or (txt[0] == "(" and (a + 1, b - 1) in dentro):      # los operadores, con la cuenta entera; los paréntesis sobran
            continue
        f = {"a": a, "b": b, "tipo": t}
        # el operador de esta cuenta: el de tipo función que queda entre los dos lados
        for (c, e), u in dentro.items():
            s = expr[c:e]
            if a < c and e < b and (not re.match(r'[\w"(\[\'-]', s) or expr[c - 1] == "`") and not any(a <= x and y <= b and (x, y) != (a, b) and x <= c and e <= y and (x, y) != (c, e) for x, y in dentro):
                f["op"] = {"txt": s, "tipo": u}
        for p in errores:
            if (p["col"] - 1 - ini, (p["hasta"] or p["col"]) - 1 - ini) == (a, b):
                f["falla"] = p["mensaje"]
                m = re.search(r"expected type[:\s‘]*(.+?)’?\s+with actual type[:\s‘]*(.+?)’?$", p["mensaje"], re.M) or re.search(r"Expected: (.+)\s+Actual: (.+)", p["mensaje"])
                if m:
                    f["pide"], f["tipo"] = m.group(1).strip(), m.group(2).strip()
        filas.append(f)
        if "falla" in f:
            break
    if errores and "falla" not in filas[-1]:
        sys.exit(f"{nombre}: el error de GHC no cae en ningún trozo con tipo ({errores[0]['col']}–{errores[0]['hasta']})")
    return {"nombre": nombre, "linea": n, "expr": expr, "filas": filas}


def evalua(ruta, opciones, ejecucion):
    r = subprocess.run(["node", str(RAIZ / "herramientas" / "evalua_programa.mjs"), str(ruta), json.dumps(opciones)], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"{ruta.name}: el evaluador no puede con el programa\n{r.stderr[-1500:]}")
    e = json.loads(r.stdout)
    # 1 · lo mismo que escribe GHC
    real = ejecucion["salida"]
    if e["fallo"] is None and e["salida"] != real:
        sys.exit(f"{ruta.name}: el evaluador escribe {e['salida']!r} y GHC {real!r}")
    if e["fallo"] is not None and not (real.startswith(e["salida"]) and e["fallo"] in real and ejecucion["codigo_salida"] == 1):
        sys.exit(f"{ruta.name}: el evaluador falla con {e['fallo']!r} y GHC da {real!r}")
    # 2 · las ecuaciones, en el mismo orden que GHCi
    mias = [tuple(p["regla"]["rhs"]) for p in e["pasos"] if p["regla"].get("rhs") and p["regla"].get("mia", True) and p["regla"]["tipo"] != "caso"]
    suyas = paradas(len(e["pasos"]) * 8 + 60, e["fallo"] != "<<loop>>", None if "entrada" not in opciones else opciones["entrada"].rstrip("\n").split("\n"))
    conoce = set(suyas)
    mias2 = [s for s in mias if s in conoce]
    suyas2 = [s for s in suyas if s in set(mias)]
    if mias2 != suyas2:
        sys.exit(f"{ruta.name}: las ecuaciones no salen en el orden de GHCi\n  aquí: {mias2}\n  GHCi: {suyas2}")
    e["comprobado"] = {"ecuaciones": len(mias2), "de": len(mias)}
    for p in e["pasos"]:
        for k in ("rhs", "mia"):
            p["regla"].pop(k, None)
    return e


def traza(ruta):
    ruta = pathlib.Path(ruta)
    fuente = ruta.read_text(encoding="utf-8")
    opciones = {}
    # lo que se teclea para getLine, si el programa lo necesita
    teclado = ruta.with_suffix(".entrada")
    entrada = teclado.read_text(encoding="utf-8") if teclado.exists() else None
    m = re.search(r"^-- visualizador: (.*)\n", fuente, re.M)
    codigo = re.sub(r"^-- visualizador: .*\n", "", fuente, flags=re.M)
    limpio = RUTA.parent / (RUTA.name + "-fuente.hs")
    limpio.write_text(codigo, encoding="utf-8")
    ok, mensajes, piezas = compila(limpio)
    t = {"codigo": codigo, "compilacion": {"orden": " ".join(ORDEN), "mensajes": mensajes, "piezas": piezas, "ok": ok}}
    nota = "(no compila)"
    if m and m.group(1).startswith("{"):
        opciones = json.loads(m.group(1))
    if opciones.get("tipos"):
        t["tipos"] = arbol(codigo, opciones["tipos"], tipos(), piezas)
        nota += f" ({len(t['tipos']['filas'])} tipos)"
    if ok and opciones.get("tipos"):
        t["ejecucion"] = ejecuta(None)
        t.update(pasos=[], fallo=None)
        nota = f"{len(t['tipos']['filas'])} tipos"
    elif ok:
        t["ejecucion"] = ejecuta(teclado if entrada is not None else None)
        if entrada is not None:
            t["entrada"] = entrada
            opciones["entrada"] = entrada
        if m and m.group(1).strip() == "sin pasos":
            nota = "(sin pasos)"
        else:
            e = evalua(limpio, {**opciones, "tipos": {",".join(map(str, k)): v for k, v in tipos().items()}}, t["ejecucion"])
            t.update(pasos=e["pasos"], fallo=e["fallo"])
            if e.get("arbol"):
                t["arbol"] = e["arbol"]
            nota = f"{len(e['pasos'])} pasos; {e['comprobado']['ecuaciones']} ecuaciones comprobadas con GHCi, de {e['comprobado']['de']}"
    destino = RAIZ / "datos" / "trazas" / (ruta.stem + ".json")
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps(t, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("Traza:", ruta.stem, nota)


if __name__ == "__main__":
    for a in sys.argv[1:] or sorted(str(p) for p in (RAIZ / "programas").glob("*.hs")):
        traza(a)
