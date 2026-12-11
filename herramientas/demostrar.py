#!/usr/bin/env python3
"""demostrar.py · comprueba con Lean 4 las demostraciones del libro, renglón a renglón.

Cada capítulo con demostraciones tiene demostraciones/NN-nombre.json:

    {"lean_defs": "…definiciones en Lean que imitan las de Haskell…",
     "demos": [
       {"id": "10-demostrar-1",
        "enunciado": "(doble . (+ 1)) x = 2 * x + 2",       ← lo que lee el lector, en Haskell
        "para": "para cualquier número x",
        "lean_vars": "(x : Int)",
        "lean_enunciado": "compone doble (fun y => y + 1) x = 2 * x + 2",
        "induccion": "xs",                                  ← o null, si no es por inducción
        "casos_de": "m", "lean_casos": ["none", "some x"],  ← (en vez de inducción) por casos: uno por patrón
        "casos": [
          {"titulo": "…", "hipotesis": "…" (solo en el paso de inducción),
           "pasos": [{"e": "en Haskell", "l": "en Lean", "por": "la razón", "t": "la táctica de Lean"}]}
        ]}]}

El primer paso de cada caso es la expresión de partida (sin «por»). Cada paso siguiente es una
igualdad con el anterior, y se comprueba con su táctica («rfl» si no se dice otra). Con inducción,
el primer caso es el de la lista vacía y el segundo el de x : xs (la hipótesis se llama ih).

Escribe demostraciones/NN-nombre.lean (para que se pueda leer y repetir) y lo pasa por Lean. Si Lean
lo acepta, guarda datos/demos/<id>.json para el visualizador widgets/demo-haskell.mjs, con la huella
del .json de origen. Si Lean protesta, se para y no escribe nada: ninguna demostración llega al
lector sin que Lean haya comprobado cada uno de sus renglones.

Lean no está en la integración continua (pesa mucho): esto se ejecuta aquí, a mano, como las
capturas. Lean: ~/.elan/bin/lean (o LEAN), versión 4.36.

Las soluciones de los ejercicios, escritas a mano en demostraciones/NN-ejercicios.lean, solo se
comprueban.

Uso:  python3 herramientas/demostrar.py [demostraciones/NN-nombre.json ...]
      python3 herramientas/demostrar.py --huellas     (sin Lean: lo que hace la integración continua)
"""
import hashlib
import json
import os
import pathlib
import subprocess
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LEAN = os.environ.get("LEAN", str(pathlib.Path.home() / ".elan/bin/lean"))


def cadena(pasos, sangria):
    lineas = []
    for i, p in enumerate(pasos[1:]):
        izq = pasos[0]["l"] if i == 0 else "_"
        lineas.append(f"{sangria}{izq} = {p['l']} := by {p.get('t', 'rfl')}")
    return "calc\n" + "\n".join(lineas)


def teorema(n, d):
    cab = f"theorem demo{n} {d.get('lean_vars', '')} : {d['lean_enunciado']} :="
    if d.get("casos_de"):
        # por casos: un Maybe es Nothing o Just x, y basta con demostrarlo en cada uno
        ramas = "".join(f"  | {pat} => {cadena(c['pasos'], '      ')}\n" for pat, c in zip(d["lean_casos"], d["casos"]))
        return cab + f" by\n  cases {d.get('lean_casos_de', d['casos_de'])} with\n" + ramas.rstrip("\n")
    if not d.get("induccion"):
        return cab + " " + cadena(d["casos"][0]["pasos"], "  ")
    vacio, paso = d["casos"]
    x = d.get("lean_cabeza", "x")
    return (cab + f" by\n  induction {d['induccion']} with\n"
            f"  | nil => {cadena(vacio['pasos'], '      ')}\n"
            f"  | cons {x} {d['induccion']} ih => {cadena(paso['pasos'], '      ')}")


def comprueba(ruta):
    ruta = pathlib.Path(ruta)
    fuente = ruta.read_bytes()
    datos = json.loads(fuente)
    lean = ["-- Generado por herramientas/demostrar.py a partir de " + ruta.name + ". No editar a mano.",
            datos.get("lean_defs", "").strip(), ""]
    lean += [teorema(i + 1, d) + "\n" for i, d in enumerate(datos["demos"])]
    salida = ruta.with_suffix(".lean")
    salida.write_text("\n".join(lean), encoding="utf-8")
    r = subprocess.run([LEAN, str(salida)], capture_output=True, text=True)
    version = subprocess.run([LEAN, "--version"], capture_output=True, text=True).stdout.strip()
    if r.returncode != 0 or "sorry" in r.stdout + r.stderr:
        sys.exit(f"{ruta.name}: Lean no lo acepta\n{r.stdout}{r.stderr}")
    huella = hashlib.sha256(fuente).hexdigest()[:16]
    destino = RAIZ / "datos" / "demos"
    destino.mkdir(parents=True, exist_ok=True)
    for d in datos["demos"]:
        vista = {k: v for k, v in d.items() if not k.startswith("lean")}
        for c in vista["casos"]:
            c["pasos"] = [{k: v for k, v in p.items() if k in ("e", "por", "dice")} for p in c["pasos"]]
        vista["comprobado"] = {"lean": version, "fuente": ruta.name, "huella": huella}
        (destino / (d["id"] + ".json")).write_text(json.dumps(vista, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        renglones = sum(len(c["pasos"]) - 1 for c in d["casos"])
        print(f"Demostración: {d['id']} · {renglones} igualdades comprobadas por Lean")


def ejercicios(ruta):
    """Las soluciones de los ejercicios van en NN-ejercicios.lean, escritas a mano: solo se comprueban."""
    r = subprocess.run([LEAN, str(ruta)], capture_output=True, text=True)
    if r.returncode != 0 or "sorry" in r.stdout + r.stderr:
        sys.exit(f"{ruta.name}: Lean no lo acepta\n{r.stdout}{r.stderr}")
    n = len([l for l in ruta.read_text(encoding="utf-8").splitlines() if l.startswith("theorem ")])
    print(f"Ejercicios: {ruta.name} · {n} teoremas comprobados por Lean")


def huellas():
    """Sin Lean (en la integración continua): cada demostración publicada tiene que venir del .json de
    ahora, el que Lean comprobó. Si alguien cambia el .json y no vuelve a pasar Lean, falla."""
    mal = []
    for ruta in sorted((RAIZ / "demostraciones").glob("*.json")):
        fuente = ruta.read_bytes(); huella = hashlib.sha256(fuente).hexdigest()[:16]
        for d in json.loads(fuente)["demos"]:
            vista = RAIZ / "datos" / "demos" / (d["id"] + ".json")
            if not vista.exists() or json.loads(vista.read_text(encoding="utf-8"))["comprobado"]["huella"] != huella:
                mal.append(d["id"])
    if mal:
        sys.exit("Sin comprobar con Lean (o comprobadas con otro .json): " + ", ".join(mal))
    print("Demostraciones: todas vienen del .json que comprobó Lean")


if __name__ == "__main__":
    if sys.argv[1:] == ["--huellas"]:
        huellas(); sys.exit()
    rutas = [pathlib.Path(r) for r in sys.argv[1:]] or sorted((RAIZ / "demostraciones").glob("*.json")) + sorted((RAIZ / "demostraciones").glob("*-ejercicios.lean"))
    for r in rutas:
        ejercicios(r) if r.name.endswith("-ejercicios.lean") else comprueba(r)
