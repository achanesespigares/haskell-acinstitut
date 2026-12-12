// laboratorio_prueba.mjs · comprueba el laboratorio con los programas del libro (AC Institut)
//   node herramientas/laboratorio_prueba.mjs      (necesita ghc en el PATH)
//
// En el laboratorio, el evaluador no tiene los tipos que GHCi le da a trazar.py, y lo que dice GHC llega del
// Playground en otra forma. Aquí se comprueba, con cada programa de los capítulos:
//   1 · que el evaluador, sin tipos, escribe lo mismo que GHC, y con los mismos pasos que el capítulo;
//   2 · que los errores que llegan en JSON se convierten en las mismas piezas y el mismo texto que en el capítulo;
//   3 · que el buzón que sustituye al teclado hace escribir al programa lo mismo que con el teclado.
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { evalua } from "./evaluador.mjs";
import { preparado, piezasDe, compara } from "../widgets/laboratorio.mjs";

const RAIZ = new URL("..", import.meta.url).pathname;
const ejemplos = JSON.parse(readFileSync(RAIZ + "datos/laboratorio.json", "utf8"));
const traza = x => JSON.parse(readFileSync(RAIZ + "datos/trazas/" + x.nombre + ".json", "utf8"));
const dir = mkdtempSync(join(tmpdir(), "laboratorio-"));
const ghc = (fuente, ...extra) => {
  writeFileSync(join(dir, "Main.hs"), fuente);
  return spawnSync("ghc", ["-v0", "-fforce-recomp", ...extra, "Main.hs"], { cwd: dir, encoding: "utf8", env: { ...process.env, LC_ALL: "C.UTF-8" } });
};

// 1 · el evaluador sin tipos
let compilan = 0, iguales = 0, mismosPasos = 0;
const fuera = [];
for (const x of ejemplos) {
  const t = traza(x);
  if (!t.compilacion.ok) continue;
  compilan++;
  const real = t.ejecucion.salida;
  let e = null;
  try { e = evalua(x.codigo, { ...(x.opciones || {}), limite: 1500, ...(x.entrada ? { entrada: x.entrada } : {}) }); } catch (err) { fuera.push(x.nombre + " (" + err.message + ")"); continue; }
  // la salida del capítulo junta lo que escribe y el error; el Playground los da por separado
  const r = e.fallo == null ? { ec: t.ejecucion.codigo_salida, sout: real, serr: "" }
    : { ec: t.ejecucion.codigo_salida, sout: real.slice(0, e.salida.length), serr: real.slice(e.salida.length) };
  if (!compara(e, r)) { fuera.push(x.nombre + " (escribe otra cosa)"); continue; }
  iguales++;
  // trazar.py quita rhs y mia de cada regla al guardar (solo le sirven para comparar con GHCi)
  e.pasos.forEach(p => { delete p.regla.rhs; delete p.regla.mia; });
  if (JSON.stringify(e.pasos) === JSON.stringify(t.pasos)) mismosPasos++; else console.log("    pasos distintos: " + x.nombre);
}
console.log(`1 · ${compilan} ejemplos que compilan; el evaluador sin tipos escribe lo mismo que GHC en ${iguales}, ${mismosPasos} de ellos con los mismos pasos, uno a uno, que en su capítulo`);
console.log("    fuera: " + (fuera.join(", ") || "ninguno"));

// 2 · los errores: del JSON de GHC a las piezas y al texto del capítulo
let errores = 0, igualesE = 0;
for (const x of ejemplos) {
  const t = traza(x);
  if (t.compilacion.ok) continue;
  errores++;
  const { fuente, delante } = preparado(x.codigo, x.entrada);
  const r = ghc(fuente, "-fno-code");
  const { piezas, mensajes } = piezasDe(r.stderr + r.stdout, delante);
  const limpia = s => s.split("\n").filter(l => !/^\[\d+ of \d+\]/.test(l)).join("\n").trim();
  const ok = JSON.stringify(piezas) === JSON.stringify(t.compilacion.piezas) && limpia(mensajes) === limpia(t.compilacion.mensajes);
  if (ok) igualesE++; else console.log("    distinto: " + x.nombre);
}
console.log(`2 · ${errores} ejemplos que no compilan; mismas piezas y mismo texto que en su capítulo: ${igualesE}`);

// 3 · el teclado
let teclado = 0, igualesT = 0;
for (const x of ejemplos) {
  if (!x.entrada) continue;
  teclado++;
  const { fuente } = preparado(x.codigo, x.entrada);
  const c = ghc(fuente, "-o", "programa");
  const r = spawnSync(join(dir, "programa"), [], { encoding: "utf8", input: "" });
  if (c.status === 0 && r.stdout + r.stderr === traza(x).ejecucion.salida) igualesT++; else console.log("    distinto: " + x.nombre);
}
console.log(`3 · ${teclado} ejemplos con teclado; con el buzón escriben lo mismo: ${igualesT}`);
