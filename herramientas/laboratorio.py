"""laboratorio.py · los ejemplos del laboratorio: datos/laboratorio.json (AC Institut)

Los programas de los capítulos (programas/*.hs), con el título que tienen en su visualizador, agrupados por capítulo.
Para cada uno: el código (sin la línea «-- visualizador:»), las opciones del evaluador y lo que se teclea, si lo hay.
Se dejan fuera los que cuentan tipos ({"tipos": …}) y los que no tienen pasos: el laboratorio los ejecuta, pero
su visualizador necesita a GHCi.
"""
import json
import pathlib
import re

RAIZ = pathlib.Path(__file__).resolve().parent.parent


def main():
    titulos, capitulos = {}, {}
    for md in sorted((RAIZ / "capitulos").glob("*.md")):
        texto = md.read_text(encoding="utf-8")
        m = re.search(r'^title:\s*"?(.*?)"?\s*$', texto, re.M)
        num = md.stem.split("-")[0]
        for bloque in re.findall(r"```\{anywidget\} \.\./widgets/traza-haskell\.mjs\n(.*?)\n```", texto, re.S):
            w = json.loads(bloque)
            a = pathlib.Path(w["archivo"]).stem
            titulos[a] = (w.get("config") or {}).get("titulo") or a
            capitulos[a] = (f"Capítulo {int(num)} · " if num.isdigit() and int(num) else "") + (m.group(1) if m else md.stem)
    lista = []
    for p in sorted((RAIZ / "programas").glob("*.hs")):
        fuente = p.read_text(encoding="utf-8")
        m = re.search(r"^-- visualizador: (.*)\n", fuente, re.M)
        cabecera = m.group(1).strip() if m else ""
        opciones = json.loads(cabecera) if cabecera.startswith("{") else {}
        if opciones.get("tipos") or cabecera == "sin pasos" or p.stem not in titulos:
            continue
        x = {"nombre": p.stem, "capitulo": capitulos[p.stem], "titulo": titulos[p.stem],
             "codigo": re.sub(r"^-- visualizador: .*\n", "", fuente, flags=re.M)}
        if opciones:
            x["opciones"] = opciones
        teclado = p.with_suffix(".entrada")
        if teclado.exists():
            x["entrada"] = teclado.read_text(encoding="utf-8")
        lista.append(x)
    destino = RAIZ / "datos" / "laboratorio.json"
    destino.write_text(json.dumps(lista, ensure_ascii=False, indent=0) + "\n", encoding="utf-8")
    print(f"Laboratorio: {len(lista)} ejemplos de {len(set(x['capitulo'] for x in lista))} capítulos")


if __name__ == "__main__":
    main()
