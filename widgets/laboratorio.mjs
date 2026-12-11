// laboratorio.mjs · el laboratorio de Haskell (AC Institut · anywidget)
//
// Tu programa, por dos caminos a la vez:
//   · GHC de verdad: viaja al Playground oficial (play.haskell.org), con el mismo GHC que el libro, que lo
//     compila y lo ejecuta. De allí vuelven los errores y lo que escribe.
//   · Paso a paso: el evaluador del libro (herramientas/evaluador.mjs) lo reescribe en el navegador, como en
//     los capítulos, y el visualizador de los capítulos (traza-haskell.mjs) lo dibuja.
// Solo se enseña el paso a paso si el evaluador escribe lo mismo que GHC. Si no, se enseña lo que dice GHC y
// se avisa: el evaluador sabe el Haskell del libro, no todo Haskell.
//
// Las funciones que tocan texto (conBuzon, piezasDe, renumera, compara) se exportan para comprobarlas con
// los programas del libro: herramientas/laboratorio_prueba.mjs.

export const PLAYGROUND = "https://play.haskell.org";
export const VERSION = "9.14.2";
const LIMITE = 1500;

// El Playground no tiene teclado. Como en herramientas/trazar.py, cada getLine se cambia por buzon__ (del mismo
// largo), que da las líneas escritas una a una, y se pone una línea de import delante.
export function conBuzon(codigo, lineas) {
  return "import qualified Data.IORef as R__; import qualified System.IO.Unsafe as U__\n" + codigo.replace(/\bgetLine\b/g, "buzon__")
    + "\n\n{-# NOINLINE lineas__ #-}\nlineas__ :: R__.IORef [String]\nlineas__ = U__.unsafePerformIO (R__.newIORef " + JSON.stringify(lineas) + ")\n"
    + "buzon__ :: IO String\nbuzon__ = do { (l : ls) <- R__.readIORef lineas__; R__.writeIORef lineas__ ls; return l }\n";
}

// Lo que se manda: una primera línea pide a GHC los errores en JSON (traen el texto de siempre en "rendered").
// Devuelve el programa y cuántas líneas se han puesto delante.
export function preparado(codigo, entrada) {
  const usaTeclado = /\bgetLine\b/.test(codigo) && !/^module\s/m.test(codigo);
  const cuerpo = usaTeclado ? conBuzon(codigo, (entrada || "").replace(/\n$/, "").split("\n")) : codigo;
  return { fuente: "{-# OPTIONS_GHC -fdiagnostics-as-json #-}\n" + cuerpo, delante: usaTeclado ? 2 : 1, usaTeclado };
}

// Los números de línea de lo que dice GHC, quitando las líneas puestas delante.
export function renumera(texto, delante) {
  return texto
    .replace(/Main\.hs:\((\d+),(\d+)\)-\((\d+),(\d+)\)/g, (_, a, b, c, e) => `programa.hs:(${a - delante},${b})-(${c - delante},${e})`)
    .replace(/Main\.hs:(\d+):/g, (_, l) => "programa.hs:" + (l - delante) + ":")
    .replace(/\(line (\d+)\)/g, (_, l) => "(line " + (l - delante) + ")")
    .replace(/^(\s*)(\d+)( \|)/gm, (_, s, l, r) => s + String(l - delante).padStart(l.length) + r);
}

// Los errores y avisos de GHC, como los guarda trazar.py: [{nivel, codigo, mensaje, linea, col, hasta, ayudas}],
// y el texto que se ve en la terminal.
export function piezasDe(ghcout, delante) {
  const piezas = [], textos = [];
  for (const l of (ghcout || "").split("\n")) {
    if (!l.startsWith("{")) { if (l.trim()) textos.push(l); continue; }
    let e; try { e = JSON.parse(l); } catch { continue; }
    if (e.rendered) textos.push(renumera(e.rendered.replace(/\n+$/, ""), delante));
    const s = e.span;
    if (!s) continue;
    piezas.push({ nivel: String(e.severity).toLowerCase(), codigo: e.code ? "GHC-" + String(e.code).padStart(5, "0") : null,
      mensaje: renumera((e.message || [""])[0], delante), linea: s.start.line - delante, col: s.start.column,
      hasta: s.end.line === s.start.line ? s.end.column : null, ayudas: (e.hints || []).map(h => renumera(h, delante)) });
  }
  return { piezas, mensajes: textos.length ? textos.join("\n") + "\n" : "" };
}

// ¿Escribe el evaluador lo mismo que GHC? (la misma prueba que trazar.py, con la salida y los errores por separado)
export function compara(e, r) {
  if (e.fallo == null) return r.ec === 0 && e.salida === r.sout && !r.serr;
  return r.ec === 1 && r.sout.startsWith(e.salida) && r.serr.includes(e.fallo);
}

// La respuesta del Playground convertida en la traza de siempre (datos/trazas/*.json), con los pasos del evaluador.
export function traza(codigo, entrada, r, delante, e) {
  const { piezas, mensajes } = piezasDe(r.ghcout, delante);
  const ok = !piezas.some(p => p.nivel === "error");
  const t = { codigo, compilacion: { orden: "ghc programa.hs   (en el Playground)", mensajes, piezas, ok } };
  if (!ok) return t;
  t.ejecucion = { salida: r.sout + r.serr, codigo_salida: r.ec };
  if (entrada) t.entrada = entrada;
  if (e) { t.pasos = e.pasos; t.fallo = e.fallo; if (e.arbol) t.arbol = e.arbol; }
  return t;
}

const ESTILOS = `
.lab{ --acento:#7A1F36; --tinta:#111; --sub:#333; --fila:#D4D4D4; --fondo:#F4F4F4; --si:#2D5A48; --sisuave:#E1EDE6;
  --titulo:"Montserrat","Helvetica Neue",Arial,sans-serif; --texto:"Arimo","Liberation Sans",Arial,sans-serif;
  --mono:"IBM Plex Mono",ui-monospace,Menlo,monospace;
  font:400 15px/1.55 var(--texto); color:var(--tinta); display:flex; flex-direction:column; gap:14px; margin:1.25rem 0; }
.lab *{ box-sizing:border-box; min-width:0; }
.lab label{ font:600 10.5px/1.2 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--acento); display:block; margin-bottom:6px; }
.lab select{ font:400 14px/1.4 var(--texto); width:100%; padding:8px 10px; border:1.5px solid var(--tinta); border-radius:8px; background:#fff; color:var(--tinta); }
.lab textarea{ width:100%; font:400 14px/1.7 var(--mono); padding:10px 12px; border:2px solid var(--tinta); border-radius:0;
  background:var(--fondo); color:var(--tinta); resize:vertical; tab-size:2; white-space:pre; overflow-x:auto; }
.lab textarea.entrada{ min-height:3.6em; }
.lab-mandos{ display:flex; gap:10px; flex-wrap:wrap; }
.lab button{ font:600 15px/1 var(--titulo); padding:12px 16px; border-radius:8px; border:2px solid var(--tinta); background:#fff; color:var(--tinta); cursor:pointer; }
.lab button.pri{ background:var(--acento); border-color:var(--acento); color:#fff; }
.lab button:disabled{ opacity:.5; cursor:wait; }
.lab-estado{ margin:0; padding:10px 12px; border-left:4px solid var(--fila); color:var(--sub); }
.lab-estado.si{ border-left-color:var(--si); background:var(--sisuave); }
.lab-estado.aviso{ border-left-color:var(--acento); background:#F6F0EE; }
.lab-estado:empty{ display:none; }
.lab code{ font:400 .92em var(--mono); }
.lab-term{ border:2px solid var(--tinta); }
.lab-term .barra{ background:var(--tinta); color:#fff; padding:6px 12px; font:600 10.5px/1.2 var(--titulo); letter-spacing:.12em; text-transform:uppercase; }
.lab-term pre{ margin:0; padding:10px 12px; font:400 13.5px/1.6 var(--mono); background:#fff; white-space:pre-wrap; overflow-wrap:anywhere; }
.lab-term .err{ color:var(--acento); }
.lab-entrada[hidden]{ display:none; }
`;

const esc = s => String(s).replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const BLANCO = 'main :: IO ()\nmain = print (2 + 3 * 4)\n';

async function render({ model, el }) {
  const url = f => new URL("../datos/" + f, import.meta.url);
  el.innerHTML = `<style>${ESTILOS}</style><div class="lab">
    <div><label for="lab-ej">Empieza por un ejemplo del libro</label><select id="lab-ej"><option value="">Programa nuevo</option></select></div>
    <div><label for="lab-cod">Tu programa</label><textarea id="lab-cod" class="codigo" rows="12" spellcheck="false" autocapitalize="off" autocomplete="off"></textarea></div>
    <div class="lab-entrada" hidden><label for="lab-ent">Lo que se teclea (una línea para cada getLine)</label><textarea id="lab-ent" class="entrada" rows="2" spellcheck="false"></textarea></div>
    <div class="lab-mandos"><button class="pri ejecuta">Ejecutar y ver paso a paso</button><button class="abre">Copiar y abrir el Playground</button></div>
    <p class="lab-estado" aria-live="polite"></p>
    <div class="lab-res"></div></div>`;
  const q = s => el.querySelector(s);
  const cod = q("#lab-cod"), ent = q("#lab-ent"), estado = q(".lab-estado"), res = q(".lab-res"), sel = q("#lab-ej");
  let opciones = {};
  const pon = (clase, html) => { estado.className = "lab-estado " + (clase || ""); estado.innerHTML = html; };
  const verEntrada = () => { q(".lab-entrada").hidden = !/\bgetLine\b/.test(cod.value); };
  cod.value = BLANCO;
  cod.addEventListener("input", verEntrada);
  cod.addEventListener("keydown", ev => {
    if (ev.key !== "Tab" || ev.shiftKey) return;
    ev.preventDefault();
    const a = cod.selectionStart, b = cod.selectionEnd;
    cod.value = cod.value.slice(0, a) + "  " + cod.value.slice(b);
    cod.selectionStart = cod.selectionEnd = a + 2;
  });

  // los ejemplos: los programas de los capítulos (datos/laboratorio.json, de herramientas/laboratorio.py)
  let ejemplos = [];
  fetch(url("laboratorio.json")).then(r => r.json()).then(lista => {
    ejemplos = lista;
    let grupo = null, cap = null;
    lista.forEach((x, i) => {
      if (x.capitulo !== cap) { cap = x.capitulo; grupo = document.createElement("optgroup"); grupo.label = x.capitulo; sel.appendChild(grupo); }
      const o = document.createElement("option"); o.value = String(i); o.textContent = x.titulo; grupo.appendChild(o);
    });
  }).catch(() => {});
  sel.addEventListener("change", () => {
    const x = ejemplos[+sel.value];
    cod.value = x ? x.codigo : BLANCO; ent.value = x && x.entrada ? x.entrada : ""; opciones = x ? x.opciones || {} : {};
    verEntrada(); res.innerHTML = ""; pon("", "");
  });
  cod.addEventListener("input", () => { opciones = {}; });

  const pide = async (ruta, cuerpo) => {
    const r = await fetch(PLAYGROUND + ruta, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(cuerpo) });
    if (!r.ok) throw new Error("el Playground contesta " + r.status);
    return r.json();
  };

  const terminal = (titulo, texto, err) => `<div class="lab-term"><div class="barra">${esc(titulo)}</div><pre>${err ? '<span class="err">' + esc(texto) + "</span>" : esc(texto)}</pre></div>`;

  q(".ejecuta").addEventListener("click", async () => {
    const codigo = cod.value.replace(/\s+$/, "") + "\n", entrada = /\bgetLine\b/.test(codigo) ? ent.value.replace(/\s+$/, "") + "\n" : null;
    const botones = el.querySelectorAll("button"); botones.forEach(b => (b.disabled = true));
    res.innerHTML = ""; pon("", "Enviando el programa a GHC " + VERSION + ", en el Playground…");
    // 1 · el evaluador del libro, aquí mismo
    let e = null, porque = "";
    try {
      const { evalua } = await import(url("evaluador.mjs"));
      e = evalua(codigo, { ...opciones, limite: LIMITE, ...(entrada ? { entrada } : {}) });
    } catch (x) { porque = String(x && x.message || x); }
    // 2 · GHC de verdad
    const { fuente, delante } = preparado(codigo, entrada);
    let r = null;
    try { r = await pide("/submit", { code: fuente, version: VERSION, opt: "O0", output: "run" }); } catch (x) { r = null; }
    const { dibuja } = await import(url("traza-haskell.mjs"));
    const caja = document.createElement("div");
    const C = { titulo: "Tu programa", etiqueta: "laboratorio" };
    try {
      if (!r) {
        if (!e) { pon("aviso", "No se ha podido llegar al Playground, y el evaluador del libro no sabe seguir este programa: " + esc(porque) + "."); return; }
        pon("aviso", "No se ha podido llegar al Playground: este paso a paso <strong>no está comprobado con GHC</strong>. Vuelve a probar en un momento.");
        res.appendChild(caja);
        dibuja(caja, C, { codigo, compilacion: { orden: "(sin GHC: no se ha podido llegar al Playground)", mensajes: "", piezas: [], ok: true },
          ejecucion: { salida: e.salida + (e.fallo ? "programa: " + e.fallo + "\n" : ""), codigo_salida: e.fallo ? 1 : 0 }, ...(entrada ? { entrada } : {}), pasos: e.pasos, fallo: e.fallo, ...(e.arbol ? { arbol: e.arbol } : {}) });
        return;
      }
      const t = traza(codigo, entrada, r, delante, null);
      if (!t.compilacion.ok) {
        pon("", "GHC no ha creado el programa. Recorre lo que ha visto, error a error.");
        res.appendChild(caja); dibuja(caja, C, t); return;
      }
      if (e && compara(e, r)) {
        pon("si", "Comprobado: GHC " + VERSION + " escribe lo mismo que el evaluador del libro. Sigue el programa paso a paso.");
        res.appendChild(caja); dibuja(caja, C, traza(codigo, entrada, r, delante, e)); return;
      }
      pon("aviso", (e ? "El evaluador del libro no escribe lo mismo que GHC con este programa"
        : "El evaluador del libro no sabe seguir este programa paso a paso (" + esc(porque) + ")")
        + ". Aquí tienes lo que dice GHC " + VERSION + ". El evaluador sabe el Haskell de los capítulos, no todo Haskell.");
      res.innerHTML = (t.compilacion.mensajes ? terminal("GHC " + VERSION, t.compilacion.mensajes) : "")
        + terminal("Lo que escribe el programa · código de salida " + r.ec, r.sout + r.serr || "(nada)", r.ec !== 0);
    } finally { botones.forEach(b => (b.disabled = false)); }
  });

  // El Playground no deja que otra página le guarde un programa (su /save no admite otras webs): se copia el
  // programa y se abre el Playground, para pegarlo allí.
  q(".abre").addEventListener("click", async () => {
    let copiado = false;
    try { await navigator.clipboard.writeText(cod.value); copiado = true; } catch {}
    window.open(PLAYGROUND, "_blank", "noopener");
    pon("", copiado ? "Tu programa está copiado: pégalo en el Playground, en lugar del que trae." : "Copia tu programa y pégalo en el Playground, en lugar del que trae.");
  });
}

export default { render };
