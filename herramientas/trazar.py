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

Si el programa lleva una línea «-- visualizador: sin pasos», no se evalúa (solo se compila y se ejecuta).
Con «-- visualizador: {"nombres":true}», los nombres de where y de let salen en la memoria. Esa línea la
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
ENTORNO = {"PATH": f"{GHC}:" + os.environ["PATH"], "HOME": os.environ.get("HOME", "/root"), "LC_ALL": "C.UTF-8", "TERM": "dumb"}


def ghc(*extra):
    return subprocess.run(ORDEN + list(extra), cwd=RUTA, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=ENTORNO)


def prepara(fuente):
    if RUTA.exists():
        shutil.rmtree(RUTA)
    RUTA.mkdir(parents=True)
    shutil.copy(fuente, RUTA / "programa.hs")


def compila(fuente):
    """(¿compila?, lo que dice GHC, sus errores y avisos en piezas)"""
    prepara(fuente)
    piezas = []
    r = subprocess.run(ORDEN + ["-v0", "-fdiagnostics-as-json", "-fno-code"], cwd=RUTA, capture_output=True, text=True, env=ENTORNO)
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


def paradas(n, acaba=True):
    """Dónde se va parando el depurador de GHCi: [(lin, col, lin, col), …]"""
    ordenes = ":step main\n" + ":step\n" * n
    # (con un cálculo que no acaba nunca, GHCi se queda esperando: se le corta y se mira hasta dónde ha llegado)
    r = subprocess.run(["timeout", "25" if acaba else "5", "ghci", "-v1", "-ignore-dot-ghci", "programa.hs"], cwd=RUTA, input=ordenes, capture_output=True, text=True, env=ENTORNO, timeout=120)
    out = []
    for m in re.finditer(r"Stopped in [\w.']+, programa\.hs:(?:\((\d+),(\d+)\)-\((\d+),(\d+)\)|(\d+):(\d+)(?:-(\d+))?)", r.stdout):
        g = m.groups()
        out.append(tuple(int(x) for x in g[:4]) if g[0] else (int(g[4]), int(g[5]), int(g[4]), int(g[6] or g[5])))
    return out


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
    suyas = paradas(len(e["pasos"]) * 8 + 60, e["fallo"] != "<<loop>>")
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
    m = re.search(r"^-- visualizador: (.*)\n", fuente, re.M)
    codigo = re.sub(r"^-- visualizador: .*\n", "", fuente, flags=re.M)
    limpio = RUTA.parent / (RUTA.name + "-fuente.hs")
    limpio.write_text(codigo, encoding="utf-8")
    ok, mensajes, piezas = compila(limpio)
    t = {"codigo": codigo, "compilacion": {"orden": " ".join(ORDEN), "mensajes": mensajes, "piezas": piezas, "ok": ok}}
    nota = "(no compila)"
    if ok:
        t["ejecucion"] = ejecuta(None)
        if m and m.group(1).startswith("{"):
            opciones = json.loads(m.group(1))
        if m and m.group(1).strip() == "sin pasos":
            nota = "(sin pasos)"
        else:
            e = evalua(limpio, opciones, t["ejecucion"])
            t.update(pasos=e["pasos"], fallo=e["fallo"])
            nota = f"{len(e['pasos'])} pasos; {e['comprobado']['ecuaciones']} ecuaciones comprobadas con GHCi, de {e['comprobado']['de']}"
    destino = RAIZ / "datos" / "trazas" / (ruta.stem + ".json")
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps(t, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("Traza:", ruta.stem, nota)


if __name__ == "__main__":
    for a in sys.argv[1:] or sorted(str(p) for p in (RAIZ / "programas").glob("*.hs")):
        traza(a)
