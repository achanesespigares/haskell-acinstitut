"""construye.py · monta el libro en inglés en en/_obra y, con --web, lo construye con MyST en /en.

    python3 en/construye.py                    capítulos, visualizadores y datos (sin web)
    python3 en/construye.py --web              además, la web en en/_obra/_build/html, lista para copiar a /en
    python3 en/construye.py --graba [14 15…]   vuelve a compilar, a ejecutar y a trazar con GHCi los programas en inglés (los de los
                                               capítulos y los de comprobaciones/) y guarda lo que dicen: las trazas y los ejemplos del
                                               laboratorio, en en/datos; y las comprobaciones, en en/checks. Si hay un Lean (en LEAN),
                                               también vuelve a comprobar las demostraciones y las guarda en en/demos y en/datos/demos
    python3 en/construye.py --comprobar        lo mismo, sin guardar nada: se para si algo no coincide con lo guardado

Los programas en inglés son los del español con otros nombres (codigo.py). Los graban las mismas herramientas (herramientas/*.py),
con el archivo program.hs en lugar de programa.hs. Lo grabado se guarda en el repositorio: al publicar no hace falta grabar nada.
Para grabar hace falta lo mismo que para el español (GHC 9.14.2, Cabal, QuickCheck, tasty-bench y Node; Lean 4.36, aparte).

Las medidas de tiempo del capítulo 25 no se repiten: son las del ordenador en el que se escribió el libro.
"""
import json, os, re, shutil, subprocess, sys
from pathlib import Path

EN = Path(__file__).resolve().parent
sys.path.insert(0, str(EN))
import codigo  # noqa: E402

RAIZ, OBRA = EN.parent, EN / "_obra"
GRABA = OBRA / "graba"
WIDGETS = [f"widgets/{n}.mjs" for n in ("traza-haskell", "demo-haskell", "laboratorio", "hilo", "rutas")]
EVALUADOR = "herramientas/evaluador.mjs"
TITULO_A_FONDO = 'content:"A fondo"', 'content:"In depth"'

# lo que cambia en cada herramienta: el nombre del programa, la carpeta y las palabras que quedan grabadas
PROGRAMA = (r'(?<=")(\./)?programa(?=")|\bprograma(?=\\?\.hs)', lambda m: (m[1] or "") + "program")
CAMBIOS = {
    "trazar.py": [PROGRAMA, (r"mirar-y-ver-haskell", "look-and-see-haskell")],
    "comprobar.py": [(r"\$ \./programa", "$ ./program"), (r"\(señal \{", "(signal {"), (r"\(código de salida \{", "(exit code {"),
                     (r"\(no compila\)", "(doesn't compile)")],
    "laboratorio.py": [(r'f"Capítulo \{', 'f"Chapter {')],
    "laboratorio_prueba.mjs": [(r"\$\{compilan\} ejemplos que compilan; el evaluador sin tipos escribe lo mismo que GHC en \$\{iguales\}, \$\{mismosPasos\} de ellos con los mismos pasos, uno a uno, que en su capítulo",
                                "${compilan} examples that compile; the evaluator without types prints the same as GHC in ${iguales}, ${mismosPasos} of them with the same steps, one by one, as in their chapter"),
                               (r'"    fuera: " \+ \(fuera\.join\(", "\) \|\| "ninguno"\)', '"    left out: " + (fuera.join(", ") || "none")'),
                               (r"\$\{errores\} ejemplos que no compilan; mismas piezas y mismo texto que en su capítulo: ", "${errores} examples that don't compile; same pieces and same text as in their chapter: "),
                               (r"\$\{teclado\} ejemplos con teclado; con el buzón escriben lo mismo: ", "${teclado} examples with keyboard input; with the mailbox they print the same: ")],
    "demostrar.py": [("-- Generado por herramientas/demostrar\\.py a partir de ", "-- Made by herramientas/demostrar.py from "), (r"\. No editar a mano\.", ". Don't edit it by hand.")],
    "extraer.py": [], "coincide.py": [], "evalua_programa.mjs": [],
}
# comprobaciones/13-arboles-a.hs → en/checks/13-trees-a.hs: el nombre del capítulo en inglés
CAPITULOS = {p.name[:2]: p.stem for p in (EN / "chapters").glob("[0-9]*.md")}


def corre(*a, **k):
    subprocess.run([str(x) for x in a], check=True, **k)


def traduce(archivos, destino):
    corre(sys.executable, EN / "traduce.py", *[x for f in archivos for x in (RAIZ / f, EN / "textos" / f"{Path(f).name}.txt", destino / f)],
          stdout=subprocess.DEVNULL if "--graba" in sys.argv or "--comprobar" in sys.argv else None)


def en_ingles(nombre):
    """El nombre de una comprobación o de una demostración: 13-arboles-a.hs → 13-trees-a.hs; 10-ejercicios.lean → 10-exercises.lean."""
    if m := re.match(r"(\d\d)-ejercicios(\..+)$", nombre):
        return f"{m[1]}-exercises{m[2]}"
    if m := re.match(r"(\d\d)-.*?(-[a-z]\..+|\.(?:json|lean))$", nombre):
        return f"{CAPITULOS[m[1]]}{m[2]}"
    return re.sub(r"^laboratorio-", "lab-", nombre)


def nombres_de_archivos(t):
    """Los archivos de las comprobaciones que nombra un comentario: 24-stm-a.archivos se queda; 22-modulos-a.archivos, no."""
    return re.sub(r"\b\d\d-[a-z-]+-[a-z]\.(?:archivos|entrada)\b", lambda m: en_ingles(m[0]), t)


def monta():
    """El libro en inglés en en/_obra: capítulos, estilo, visualizadores y datos."""
    shutil.copytree(EN / "chapters", OBRA / "chapters")
    for f in ("index.md", "myst.yml"):
        shutil.copy(EN / f, OBRA / f)
    shutil.copytree(EN / "datos", OBRA / "datos")
    shutil.copytree(RAIZ / "estilo", OBRA / "estilo")
    css = OBRA / "estilo" / "ac-institut.css"
    texto = css.read_text(encoding="utf-8")
    if texto.count(TITULO_A_FONDO[0]) != 1:
        raise SystemExit("estilo/ac-institut.css: ya no está la cápsula «A fondo»")
    css.write_text(texto.replace(*TITULO_A_FONDO) + (EN / "estilo-en.css").read_text(encoding="utf-8"), encoding="utf-8")
    (OBRA / "node_modules").symlink_to(RAIZ / "node_modules")
    shutil.copy(RAIZ / "package.json", OBRA)
    traduce(WIDGETS + [EVALUADOR], OBRA)


def web():
    corre(RAIZ / "node_modules" / ".bin" / "myst", "build", "--html", cwd=OBRA, env={**os.environ, "BASE_URL": "/en"})
    html = OBRA / "_build" / "html"
    # lo mismo que hace el workflow con el español: las trazas y lo que el laboratorio carga en el navegador
    shutil.copytree(OBRA / "datos", html / "datos")
    for f in (EVALUADOR, "widgets/traza-haskell.mjs"):
        shutil.copy(OBRA / f, html / "datos")
    # todo lo que piden los visualizadores tiene que estar en la web
    pide = {(c.name, a) for c in (EN / "chapters").glob("*.md") for a in re.findall(r'"archivo":"([^"]+)"', c.read_text(encoding="utf-8"))}
    # y lo que enlazan los capítulos en el repositorio
    rutas = {(c.name, a) for c in (EN / "chapters").glob("*.md")
             for a in re.findall(r"github\.com/achanesespigares/haskell-acinstitut/(?:blob|tree)/main/([^)#]+)", c.read_text(encoding="utf-8"))}
    rotos = [f"{c}: {a}" for c, a in sorted(pide) if not (html / a).exists()] + [f"{c}: {a}" for c, a in sorted(rutas) if not (RAIZ / a).exists()]
    if rotos:
        raise SystemExit("archivos que no están: " + ", ".join(rotos))


def demostraciones(destino, si):
    """demostraciones/*.json y *.lean en inglés: los textos, con en/textos/demostraciones.txt; los programas y los nombres, con codigo.py."""
    pares = {}
    for l in (EN / "textos" / "demostraciones.txt").read_text(encoding="utf-8").splitlines():
        if "⟹" in l and not l.startswith("# "):
            a, b = l.split("⟹")
            pares[a] = b
    sobran = set(pares)

    def frase(t):
        if t not in pares:
            raise SystemExit(f"demostraciones.txt: sin traducir: {t}")
        sobran.discard(t)
        return pares[t]

    def lean(t, cap):
        for a, b in pares.items():
            if a.startswith("-- ") and a in t:
                sobran.discard(a)
                t = t.replace(a, b)
        # (cada cosa por su lado: en el texto de Lean, codigo.py solo cambia nombres)
        return re.sub(r"[^\W\d]\w*", lambda m: LEAN.get(m[0]) or codigo.tabla(cap)[0].get(m[0], m[0]) if m[0] not in FIJOS_LEAN else m[0], t)
    for p in sorted((RAIZ / "demostraciones").iterdir()):
        cap = p.name[:2]
        if p.suffix == ".json":
            d = json.loads(p.read_text(encoding="utf-8"))
            d["lean_defs"] = lean(d["lean_defs"], cap)
            for x in d["demos"]:
                x["id"] = re.sub(r"^\d\d-[a-z-]+(?=-\d)", lambda m: CAPITULOS.get(m[0][:2], m[0]), x["id"])
                for k in ("titulo", "para", "cierre"):
                    if k in x:
                        x[k] = frase(x[k])
                for k in ("enunciado",):
                    x[k] = codigo.traduce(x[k], cap)
                for k in ("lean_vars", "lean_enunciado"):
                    x[k] = lean(x[k], cap)
                for c in x["casos"]:
                    c["titulo"] = frase(c["titulo"])
                    if "hipotesis" in c:
                        c["hipotesis"] = codigo.traduce(c["hipotesis"], cap)
                    for s in c["pasos"]:
                        s["e"], s["l"] = codigo.traduce(s["e"], cap), lean(s["l"], cap)
                        for k in ("por", "dice"):
                            if k in s:
                                s[k] = frase(s[k])
            t = json.dumps(d, ensure_ascii=False, indent=1) + "\n"
        elif p.name.endswith("-ejercicios.lean"):
            t = lean(p.read_text(encoding="utf-8"), cap)
        else:
            continue
        if si(p.name):
            (destino / en_ingles(p.name)).write_text(t, encoding="utf-8")
    if sobran:
        raise SystemExit("demostraciones.txt: ya no están en el original: " + " / ".join(sorted(sobran)))


# los nombres de las demostraciones en Lean que no son del libro
LEAN = {"une": "glue", "aplica": "apply", "compone": "compose", "enlazaM": "bindM", "devuelveM": "returnM", "suma": "sum"}
FIJOS_LEAN = {"a", "e", "y", "x", "o"}


def monta_graba(solo):
    """La misma estructura que el repositorio, con los programas en inglés, para que las herramientas la lean tal cual."""
    shutil.rmtree(GRABA, ignore_errors=True)
    for d in ("capitulos", "programas", "comprobaciones", "herramientas", "demostraciones", "datos/trazas", "widgets"):
        (GRABA / d).mkdir(parents=True)
    si = lambda n: not solo or n[:2] in solo  # noqa: E731
    for c in (EN / "chapters").glob("[0-9]*.md"):
        if si(c.name):
            shutil.copy(c, GRABA / "capitulos")
    for h, cambios in CAMBIOS.items():
        t = (RAIZ / "herramientas" / h).read_text(encoding="utf-8")
        for a, b in cambios:
            t, n = re.subn(a, b, t)
            if not n:
                raise SystemExit(f"herramientas/{h}: ya no está {a!r}")
        (GRABA / "herramientas" / h).write_text(t, encoding="utf-8")
    traduce([EVALUADOR, "widgets/laboratorio.mjs", "widgets/traza-haskell.mjs"], GRABA)
    (GRABA / "textos").symlink_to(RAIZ / "textos")
    demostraciones(GRABA / "demostraciones", si)

    def uno(p, destino, cap):
        t = p.read_text(encoding="utf-8")
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(nombres_de_archivos(codigo.traduce(t, cap) if p.suffix == ".hs" else codigo.ordenes(t, cap)), encoding="utf-8")
    for p in sorted((RAIZ / "comprobaciones").iterdir()):
        if not si(p.name) or p.suffix == ".txt" or (solo and p.name.startswith("lab")):
            continue
        cap = codigo.ambito(p)
        if p.is_file():
            uno(p, GRABA / "comprobaciones" / en_ingles(p.name), cap)
            continue
        for f in sorted(x for x in p.rglob("*") if x.is_file()):
            r = f.relative_to(p)
            uno(f, GRABA / "comprobaciones" / en_ingles(p.name) / Path(*[codigo.ordenes(x, cap) for x in r.parts]), cap)


def graba(solo):
    monta_graba(solo)
    corre(sys.executable, "herramientas/extraer.py", cwd=GRABA, stdout=subprocess.DEVNULL)
    pasos = ["trazar"] + ([] if solo else ["laboratorio"]) + ["comprobar"]
    if os.environ.get("LEAN") and any((GRABA / "demostraciones").iterdir()):
        pasos.append("demostrar")
    for h in pasos:
        r = subprocess.run([sys.executable, f"herramientas/{h}.py"], cwd=GRABA, capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f"{h}.py: {r.stdout[-1500:]}\n{r.stderr[-3000:]}")
        print(f"{h}: {len(r.stdout.splitlines())}", flush=True)


def grabado(solo):
    """Dónde se guarda cada cosa que se acaba de grabar: {archivo de en/: archivo recién hecho}."""
    out = {EN / "datos" / "trazas" / p.name: p for p in sorted((GRABA / "datos" / "trazas").glob("*.json"))}
    c = GRABA / "comprobaciones"
    out |= {EN / "checks" / p.relative_to(c): p for p in sorted(c.rglob("*")) if p.is_file()}
    if (GRABA / "datos" / "demos").exists():
        out |= {EN / "datos" / "demos" / p.name: p for p in sorted((GRABA / "datos" / "demos").glob("*.json"))}
        out |= {EN / "demos" / p.name: p for p in sorted((GRABA / "demostraciones").iterdir())}
    return out if solo else out | {EN / "datos" / "laboratorio.json": GRABA / "datos" / "laboratorio.json"}


def coinciden(viejo, nuevo):
    """¿Dicen lo mismo, con las tolerancias de herramientas/coincide.py (tiempos y últimas cifras)?"""
    sys.path.insert(0, str(RAIZ / "herramientas"))
    import coincide as c
    a, b = viejo.read_bytes(), nuevo.read_bytes()
    if a == b:
        return True
    if viejo.suffix == ".json" and "trazas" in viejo.parts:
        return c.valores(json.loads(a), json.loads(b))
    return viejo.suffix == ".txt" and c.textos(*(c.sin_medidas(x.decode("utf-8")) for x in (a, b)))


if __name__ == "__main__":
    shutil.rmtree(OBRA, ignore_errors=True)
    OBRA.mkdir()
    if "--graba" in sys.argv or "--comprobar" in sys.argv:
        solo = [a for a in sys.argv[1:] if a[0] != "-"]
        graba(solo)
        nuevos = grabado(solo)
        cambian = [d for d, o in nuevos.items() if not d.exists() or not coinciden(d, o)]
        sin_lean = [] if os.environ.get("LEAN") else [EN / "datos" / "demos", EN / "demos"]
        sobran = [] if solo else [p for d in ("datos", "checks", "demos") for p in (EN / d).rglob("*") if p.is_file() and p not in nuevos
                                  and p != EN / "datos" / "coleccion.json" and not any(x in p.parents for x in sin_lean)]
        if "--graba" in sys.argv:
            for d in cambian:                                       # lo que no ha cambiado no se toca
                d.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(nuevos[d], d)
            for p in sobran:
                p.unlink()
            print(f"{len(nuevos)} archivos grabados, {len(cambian)} nuevos o cambiados, {len(sobran)} quitados")
        elif cambian or sobran:
            raise SystemExit("no coincide con lo guardado: " + ", ".join(p.relative_to(EN).as_posix() for p in cambian + sobran))
        else:
            print(f"{len(nuevos)} archivos, iguales que los guardados")
        if solo:
            raise SystemExit
    if "--comprobar" not in sys.argv:
        monta()
    if "--web" in sys.argv:
        web()
