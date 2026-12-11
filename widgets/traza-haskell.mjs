// traza-haskell.mjs · el visualizador de Haskell (AC Institut · anywidget)
// Dos vistas de lo mismo. La pizarra: la expresión, que se va cambiando por otra igual hasta que no
// queda nada que cambiar. La memoria: qué se ha calculado de cada nombre y qué sigue pendiente.
// Si el programa no compila, enseña lo que ha visto GHC sobre la línea en la que lo ha visto.
// Si la traza trae un árbol (D.arbol), dibuja las llamadas a una función, según se van haciendo.
// Si la traza cuenta las preguntas (regla.dec), enseña las ecuaciones o guardas que se van probando.
// Y si la traza trae tipos (D.tipos), enseña cómo se juntan los tipos de los trozos de una definición.
// Todo sale de datos/trazas/NOMBRE.json, que escribe herramientas/trazar.py (y que comprueba contra
// GHC y contra el depurador de GHCi): el visualizador no calcula nada, solo lo cuenta.
const ESTILOS = `
.th{ --acento:#7A1F36; --suave:#F6F0EE; --oscuro:#5A1628; --banda:#6B6B6B; --filete:#9A9A9A; --fila:#D4D4D4;
  --fondo:#F4F4F4; --sub:#333; --tinta:#111; --si:#2D5A48; --sisuave:#E1EDE6; --toca:#F2DDE2;
  --titulo:"Montserrat","Helvetica Neue",Arial,sans-serif; --texto:"Arimo","Liberation Sans",Arial,sans-serif;
  --mono:"IBM Plex Mono",ui-monospace,Menlo,monospace;
  font:400 15px/1.55 var(--texto); color:var(--tinta); background:#fff; display:flex; flex-direction:column; gap:16px;
  padding:16px; border:1px solid var(--fila); border-radius:10px; margin:1.25rem 0; }
.th *{ box-sizing:border-box; min-width:0; }
.th p{ margin:0; }
.th-cab{ display:flex; justify-content:space-between; align-items:baseline; gap:10px; flex-wrap:wrap; }
.th-tit{ font:700 18px/1.2 var(--titulo); }
.th-etq{ font:600 10.5px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--acento);
  border:1.5px solid var(--acento); border-radius:6px; padding:5px 8px; }
.th-idea{ border-left:4px solid var(--acento); padding:2px 0 2px 12px; color:var(--sub); }
.th-caja{ border:2px solid var(--tinta); background:#fff; }
.th-caja[hidden]{ display:none; }
.th-barra{ background:var(--tinta); color:#fff; padding:6px 12px; font:600 10.5px/1.2 var(--titulo); letter-spacing:.12em;
  text-transform:uppercase; display:flex; justify-content:space-between; gap:2px 8px; flex-wrap:wrap; }
.th-barra.vino{ background:var(--acento); }
.th pre{ margin:0; border:0; border-radius:0; overflow-x:auto; }
pre.th-codigo{ font:400 14px/1.85 var(--mono); background:var(--fondo); color:var(--tinta); padding:6px 0; }
.th .ln{ display:flex; align-items:center; white-space:pre; padding-right:12px; border-left:4px solid transparent; min-width:max-content; }
.th .ln .fl{ width:20px; flex:none; text-align:center; font-size:11px; color:var(--acento); }
.th .ln .no{ width:2.4ch; flex:none; text-align:right; color:#767676; margin-right:12px; }
.th .ln.activa{ border-left-color:var(--acento); background:var(--toca); }
.th .ln.error{ background:#F3E3E6; border-left-color:var(--acento); }
.th .ln.marca{ color:var(--acento); font-weight:600; line-height:1.45; background:#F9EEF0; }
.th .kw{ color:var(--acento); font-weight:600; } .th .ty{ color:var(--oscuro); } .th .str{ color:#4A5A2A; }
.th .num{ color:#1E4A6B; } .th .com{ color:#767676; font-style:italic; } .th .op{ color:#7A5A1F; }
.th-piz{ padding:14px 14px 16px; overflow-x:auto; }
.th-piz .r{ display:flex; align-items:baseline; font:500 15px/1.35 var(--mono); padding:5px 0; min-width:max-content; white-space:pre; color:#5E5E5E; }
.th-piz .r .ig{ width:2.4ch; flex:none; color:var(--acento); font-weight:700; }
.th-piz .r.ya{ color:var(--tinta); font-weight:600; font-size:17px; padding:9px 0 3px; }
.th-piz .r .toca{ background:var(--toca); color:var(--oscuro); box-shadow:0 0 0 2px var(--toca); border-radius:2px; }
.th-piz .r.ya .toca{ background:#EBC9D1; box-shadow:0 0 0 2px #EBC9D1; }
.th-piz .r.ya .nuevo{ color:var(--si); }
.th-piz .r.ya .comp{ text-decoration:underline dotted 3px var(--acento); text-underline-offset:8px; }
.th-piz .puntos{ color:var(--filete); font:500 14px/1 var(--mono); padding:2px 0 2px 3ch; }
.th-tip .r, .th-tip .r.ya{ flex-wrap:wrap; min-width:0; row-gap:8px; font-size:15px; padding:5px 0; }
.th-tip .r .fuera{ color:#8E8E8E; }
.th-tip .r .pz{ color:var(--tinta); font-weight:600; }
.th-tip .r.ya .pz{ background:var(--toca); box-shadow:0 0 0 2px var(--toca); border-radius:2px; }
.th-tip .r .dp{ color:var(--filete); padding:0 1ch; }
.th-tip .t{ font:600 13px/1.2 var(--mono); padding:3px 8px; border-radius:999px; border:1.5px solid #8A8A8A; background:#F2F2F2; color:#333; }
.th-tip .t-Int,.th-tip .t-Integer{ background:#E2ECF5; border-color:#1E4A6B; color:#1E4A6B; }
.th-tip .t-Double{ background:var(--sisuave); border-color:var(--si); color:#1E4033; }
.th-tip .t-String,.th-tip .t-Char{ background:#F7EED8; border-color:#8A6414; color:#5C430C; }
.th-tip .t-Bool{ background:#EFE6F5; border-color:#5E3A7D; color:#4A2C63; }
.th-tip .fl2{ color:var(--filete); padding:0 5px; font:600 16px/1 var(--texto); }
.th-tip .mal{ color:var(--acento); font:700 13px/1.2 var(--titulo); padding:0 8px; }
.th-dec{ padding:10px 12px 12px; overflow-x:auto; }
.th-dec .de{ font:600 14px/1.4 var(--mono); padding:0 0 8px; white-space:pre; }
.th-dec .p{ display:grid; grid-template-columns:26px minmax(max-content,auto) minmax(max-content,1fr); gap:0 12px; align-items:center; padding:5px 8px; border-left:4px solid transparent; min-width:max-content; font:500 14px/1.35 var(--mono); white-space:pre; color:#767676; }
.th-dec .p i{ font:700 14px/1 var(--titulo); font-style:normal; text-align:center; }
.th-dec .p.no, .th-dec .p.si{ color:var(--tinta); }
.th-dec .p.no i{ color:var(--acento); } .th-dec .p.si i{ color:var(--si); }
.th-dec .p.ya{ border-left-color:var(--acento); background:var(--toca); }
.th-dec .p.ya.si{ border-left-color:var(--si); background:var(--sisuave); }
.th-dec .p small{ font:400 13px/1.3 var(--texto); color:var(--sub); }
.th-dec .p small code{ font:500 13px/1 var(--mono); }
.th-dec .nada{ color:#5E5E5E; font-style:italic; }
.th-arb{ padding:12px; overflow-x:auto; }
.th-arb svg{ display:block; width:100%; height:auto; margin:0 auto; }
.th-arb .rama{ stroke:var(--filete); stroke-width:2; fill:none; }
.th-arb rect{ fill:#fff; stroke:var(--filete); stroke-width:2; stroke-dasharray:5 4; }
.th-arb .ok rect{ fill:var(--sisuave); stroke:var(--si); stroke-dasharray:none; }
.th-arb .otra rect{ stroke:var(--acento); stroke-width:3; }
.th-arb text{ font:600 15px var(--mono); fill:var(--tinta); text-anchor:middle; }
.th-arb .val{ font-weight:700; fill:var(--si); }
.th-arb .nueva rect{ stroke-width:4; }
.th-mem{ padding:12px; display:flex; flex-direction:column; gap:10px; }
.th-nom{ display:grid; grid-template-columns:minmax(64px,max-content) minmax(0,1fr); gap:6px 14px; align-items:center; }
.th-nom > b{ font:700 14px/1.2 var(--mono); }
.th-nom small{ display:block; font:400 12px/1.4 var(--texto); color:#5E5E5E; }
.th-cel{ display:flex; flex-wrap:wrap; gap:6px; align-items:stretch; }
.th-v{ min-width:54px; min-height:42px; padding:5px 12px; border-radius:6px; display:flex; flex-direction:column; justify-content:center; align-items:center; text-align:center;
  font:700 16px/1.2 var(--mono); background:var(--sisuave); border:2px solid var(--si); color:#1E4033; overflow-wrap:anywhere; }
.th-v.p{ background:#fff; border:2px dashed var(--filete); color:#5E5E5E; font:500 12.5px/1.3 var(--mono); }
.th-v.p i{ font:600 10px/1.3 var(--titulo); letter-spacing:.06em; text-transform:uppercase; font-style:normal; }
.th-v.cambia{ box-shadow:0 0 0 3px #BFD9CB; }
.th-v.fin{ background:var(--fondo); border-color:var(--fila); color:#5E5E5E; font-weight:500; }
.th-v.comp{ background:#fff; border:2px solid var(--acento); color:var(--acento); font:600 13px/1.25 var(--titulo); }
.th-v.arbol{ display:block; text-align:left; font:500 13.5px/1.75 var(--mono); padding:6px 10px; background:#fff; border-color:var(--fila); max-width:100%; overflow-wrap:anywhere; }
.th-rama{ display:inline-block; border:2px solid var(--acento); color:var(--acento); border-radius:5px; padding:0 6px; font:600 12px/1.5 var(--titulo); white-space:nowrap; }
.th-v.par{ flex-direction:row; gap:6px; padding:5px 8px; background:#fff; border-color:var(--fila); }
.th-narr{ min-height:4.4em; padding:10px 12px; background:var(--suave); border-left:4px solid var(--acento); }
.th-narr code{ font:500 13px/1 var(--mono); background:#fff; color:var(--tinta); padding:2px 5px; border-radius:4px; }
pre.th-term{ padding:10px 12px; font:400 13px/1.45 var(--mono); background:#1B1B1B; color:#EDEDED; min-height:3em; white-space:pre; }
pre.th-term .prompt{ color:#9A9A9A; } pre.th-term .lee{ color:#F2D48F; } pre.th-term .err{ color:#F2A7B6; } pre.th-term .fin{ color:#9A9A9A; font-style:italic; } pre.th-term .nuevo{ background:#3A4A40; }
.th-mandos{ display:flex; gap:8px; flex-wrap:wrap; align-items:center; }
.th-mandos button{ font:600 14px/1 var(--titulo); min-height:40px; padding:0 14px; border:2px solid var(--tinta); background:#fff; color:var(--tinta); border-radius:6px; cursor:pointer; }
.th-mandos button.pri{ background:var(--acento); border-color:var(--acento); color:#fff; }
.th-mandos button:disabled{ opacity:.4; cursor:default; }
.th-mandos button:focus-visible{ outline:3px solid var(--acento); outline-offset:2px; }
.th-cuenta{ font:500 12.5px/1 var(--mono); color:var(--banda); margin-left:auto; }
@media (max-width:480px){ .th{ padding:12px; } .th-piz .r{ font-size:13.5px; } .th-piz .r.ya{ font-size:15px; } .th-tip .r, .th-tip .r.ya{ font-size:14px; } .th-nom{ grid-template-columns:minmax(0,1fr); } .th-dec .p{ gap:2px 8px; padding:5px 4px; grid-template-columns:20px minmax(max-content,1fr); } .th-dec .p small{ grid-column:2; } .th-dec .p small:empty{ display:none; } }
`;

const PLANTILLA = `
<div class="th-cab"><p class="th-tit"></p><span class="th-etq"></span></div>
<p class="th-idea"></p>
<div class="th-caja"><div class="th-barra vino"><span>Programa</span><span class="th-donde"></span></div><pre class="th-codigo"></pre></div>
<div class="th-caja c-piz"><div class="th-barra"><span class="th-piz-tit">Pizarra</span><span class="th-piz-nota"></span></div><div class="th-piz"></div></div>
<div class="th-caja c-arb"><div class="th-barra"><span class="th-arb-tit">Llamadas</span><span>borde granate: ya se había hecho</span></div><div class="th-arb"></div></div>
<div class="th-caja c-dec"><div class="th-barra"><span>Preguntas</span><span>de arriba abajo, hasta el primer sí</span></div><div class="th-dec"></div></div>
<div class="th-caja c-mem"><div class="th-barra"><span>Memoria</span><span>lo calculado y lo pendiente</span></div><div class="th-mem"></div></div>
<p class="th-narr" aria-live="polite"></p>
<div class="th-caja"><div class="th-barra"><span>Terminal</span><span>ghc y el programa</span></div><pre class="th-term"></pre></div>
<div class="th-mandos"><button class="atras" aria-label="Paso atrás">◀</button><button class="pri paso">Paso ▶</button>
  <button class="repro">Reproducir</button><button class="reini">Reiniciar</button><span class="th-cuenta"></span></div>
`;

const PALABRAS = new Set("case class data deriving do else if import in infix infixl infixr instance let module newtype of then type where".split(" "));
const esc = s => String(s).replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const cod = s => "<code>" + esc(s) + "</code>";
const conCodigo = s => esc(s).replace(/`([^`]+)`/g, "<code>$1</code>");
const lista = xs => xs.length <= 1 ? xs.join("") : xs.slice(0, -1).join(", ") + " y " + xs[xs.length - 1];

// los mensajes de GHC salen en inglés, como en el ordenador del lector; la narración dice lo mismo en
// castellano. Lo que no está aquí se traduce en cada capítulo (config.traduce, por código)
const TRADUCE = [
  [/^Variable not in scope: (\S+)/, m => "nadie ha definido `" + m[1] + "`"],
  [/Expected: (.+)\s+Actual: (.+)/, m => "ahí tiene que ir algo de tipo `" + m[1].trim() + "`, y lo que hay es de tipo `" + m[2].trim() + "`"],
  [/^Couldn't match expected type[:\s‘]*(.+?)’?\s+with actual type[:\s‘]*(.+?)’?$/m, m => "ahí tiene que ir algo de tipo `" + m[1].trim() + "`, y lo que hay es de tipo `" + m[2].trim() + "`"],
  [/^No instance for ‘Num (.+?)’ arising from the literal ‘(.+?)’/, m => "`" + m[2] + "` es un número, y ahí tiene que ir algo de tipo `" + m[1] + "`"],
  [/^Multiple declarations of ‘(.+?)’/, m => "`" + m[1] + "` está definido dos veces"],
  [/^parse error/, () => "el programa está mal escrito: algo no se puede leer"],
];

function colorea(linea) {
  const re = /(--.*$)|("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)')|(\b\d[\d_]*(?:\.\d+)?\b)|(\p{L}[\p{L}\w']*)|(::|->|<-|=>|[=|\\])(?![!#$%&*+./<=>?@\\^|~:-])/gu;
  let out = "", ult = 0, m;
  while ((m = re.exec(linea))) {
    out += esc(linea.slice(ult, m.index));
    const t = m[0];
    const c = m[1] ? "com" : m[2] ? "str" : m[3] ? "num" : m[4] ? (PALABRAS.has(t) ? "kw" : /^\p{Lu}/u.test(t) ? "ty" : "") : "op";
    out += c ? '<span class="' + c + '">' + esc(t) + "</span>" : esc(t);
    ult = m.index + t.length;
  }
  return out + esc(linea.slice(ult));
}

function render({ model, el }) {
  const C = model.get("config") || {};
  const archivo = model.get("archivo");
  if (!archivo) { el.textContent = "Falta la traza: ejecuta herramientas/trazar.py sobre este programa."; return; }
  el.innerHTML = '<p style="font:500 13px/1.4 sans-serif;color:#6B6B6B;margin:0;padding:12px 0">Cargando el visualizador…</p>';
  return fetch(new URL("../" + archivo, import.meta.url))
    .then(r => { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(t => { el.innerHTML = ""; dibuja(el, C, t); })
    .catch(() => { el.textContent = "No se ha podido cargar el visualizador (" + archivo + ")."; });
}

function dibuja(el, C, D) {
  el.innerHTML = "<style>" + ESTILOS + '</style><div class="th">' + PLANTILLA + "</div>";
  const q = s => el.querySelector(s);
  const lineas = D.codigo.replace(/\n$/, "").split("\n");
  q(".th-tit").textContent = C.titulo || "";
  q(".th-etq").textContent = C.etiqueta || "";
  q(".th-idea").textContent = C.idea || "";
  if (!C.idea) q(".th-idea").style.display = "none";
  const notas = C.notas || {};

  const compila = D.compilacion.ok, pasos = compila ? D.pasos : [];
  const errores = D.compilacion.piezas.filter(p => p.nivel === "error");
  const T = D.tipos;
  const total = T ? T.filas.length + (compila ? 2 : 1) : compila ? pasos.length + 1 : errores.length + 1;
  const hayMem = compila && pasos.some(p => p.mem.length);
  if (T) { q(".th-piz-tit").textContent = "Tipos"; q(".th-piz").classList.add("th-tip"); q(".th-piz-nota").textContent = "antes de ejecutar nada"; }
  // las preguntas: la caja guarda siempre el mismo alto, el de la lista más larga
  const largas = pasos.map(p => p.regla.dec ? p.regla.dec.filas.length : 0), hayDec = Math.max(0, ...largas) > 0;
  q(".c-dec").hidden = !hayDec; q(".th-dec").style.minHeight = 52 + Math.max(0, ...largas) * 29 + "px";
  q(".c-arb").hidden = !D.arbol;
  if (D.arbol) q(".th-arb-tit").textContent = "Llamadas a " + D.arbol[0].txt.split(" ")[0];
  q(".c-piz").hidden = !compila && !T; q(".c-mem").hidden = !hayMem;
  let k = 0, timer = null;

  function pintaCodigo(linea, clase) {
    const vistos = compila ? [] : T ? (k === total - 1 ? errores : []) : errores.slice(0, k);
    q(".th-codigo").innerHTML = lineas.map((l, n) => {
      const act = n + 1 === linea, error = !compila && (!T || k === total - 1) && errores.some(p => p.linea === n + 1);
      let h = '<span class="ln' + (act ? " " + (clase || "activa") : error ? " error" : "") + '"><span class="fl">' + (act ? "▶" : error ? "!" : "") + '</span><span class="no">' + (n + 1) + "</span><span>" + (colorea(l) || " ") + "</span></span>";
      vistos.filter(p => p.linea === n + 1).forEach(p => {
        h += '<span class="ln marca"><span class="fl"></span><span class="no"></span><span>' + " ".repeat(p.col - 1) + "^".repeat(Math.max(1, (p.hasta || p.col + 1) - p.col)) + "</span></span>";
      });
      return h;
    }).join("");
  }

  // ── la pizarra ──
  function tinta(txt, marcas) {
    const por = Array.from({ length: txt.length }, () => new Set());
    marcas.forEach(([c, a, b]) => { for (let i = a; i < b; i++) por[i].add(c); });
    let h = "", i = 0;
    while (i < txt.length) {
      const cl = [...por[i]].sort().join(" "); let j = i;
      while (j < txt.length && [...por[j]].sort().join(" ") === cl) j++;
      h += cl ? '<span class="' + cl + '">' + esc(txt.slice(i, j)) + "</span>" : esc(txt.slice(i, j));
      i = j;
    }
    return h;
  }
  function pintaPizarra() {
    const n = Math.min(k, pasos.length - 1), s = pasos[n].s;
    const filas = [];
    for (let i = 0; i <= n; i++) {
      const p = pasos[i]; if (p.s !== s) continue;
      if (filas.length && filas[filas.length - 1].expr === p.expr) filas[filas.length - 1] = p; else filas.push(p);
    }
    const ult = filas.length - 1, corta = filas.length > 9 && !C.entera;
    const acabado = k >= pasos.length || pasos[n].escribe !== undefined;
    q(".th-piz").innerHTML = filas.map((p, i) => {
      if (corta && i > 0 && i < ult - 6) return i === 1 ? '<div class="puntos">⋮</div>' : "";
      const ya = i === ult;
      return '<div class="r' + (ya ? " ya" : "") + '"><span class="ig">' + (i ? "=" : "") + "</span><span>" +
        tinta(p.expr, ya ? (acabado ? [] : p.marcas) : p.marcas.filter(m => m[0] === "toca")) + "</span></div>";
    }).join("");
    q(".th-piz-nota").textContent = acabado ? "no queda nada que calcular" : pasos[n].marcas.some(m => m[0] === "comp") ? "punteado: un solo cálculo, en varios sitios" : "";
  }

  // ── el árbol de llamadas ──
  const arbol = (() => {
    if (!D.arbol) return null;
    const A = D.arbol.map((x, i) => ({ ...x, i, nace: i ? x.nace : 0 })), hijas = i => A.filter(x => x.madre === i).sort((a, b) => a.orden - b.orden);
    const ancho = Math.max(...A.map(x => x.txt.length)) * 9.2 + 18, paso = ancho + 12; let hoja = 0, hondo = 0;
    (function coloca(x, y) { x.y = y; hondo = Math.max(hondo, y); const h = hijas(x.i); h.forEach(c => coloca(c, y + 1)); x.x = h.length ? (h[0].x + h[h.length - 1].x) / 2 : hoja++; })(A.find(x => x.madre === null), 0);
    A.forEach(x => { x.otra = A.some(z => z.txt === x.txt && z.nace < x.nace); });
    return { A, ancho, paso, W: hoja * paso + 4, H: hondo * 78 + 56 };
  })();
  function pintaArbol() {
    const { A, ancho, paso, W, H } = arbol, n = Math.min(k, pasos.length - 1);
    const cx = x => x.x * paso + paso / 2 + 2, cy = x => x.y * 78 + 4, hay = A.filter(x => x.nace <= n);
    q(".th-arb").innerHTML = '<svg viewBox="0 0 ' + W + " " + H + '" style="max-width:' + Math.round(W * 1.1) + 'px" role="img" aria-label="' + esc(hay.map(x => x.txt + (x.vale <= n ? " = " + x.v : "")).join(", ")) + '">' +
      hay.filter(x => x.madre !== null).map(x => '<path class="rama" d="M' + cx(A[x.madre]) + " " + (cy(A[x.madre]) + 48) + "L" + cx(x) + " " + cy(x) + '"/>').join("") +
      hay.map(x => '<g class="' + (x.vale <= n ? "ok " : "") + (x.otra ? "otra " : "") + (k < pasos.length && x.nace === n ? "nueva" : "") + '"><rect x="' + (cx(x) - ancho / 2) + '" y="' + cy(x) + '" width="' + ancho + '" height="48" rx="8"/><text x="' + cx(x) + '" y="' + (cy(x) + (x.vale <= n ? 20 : 29)) + '">' + esc(x.txt) + "</text>" +
        (x.vale <= n ? '<text class="val" x="' + cx(x) + '" y="' + (cy(x) + 40) + '">' + esc(x.v) + "</text>" : "") + "</g>").join("") + "</svg>";
  }

  // ── las preguntas ──
  function pintaPreguntas() {
    const dec = k < pasos.length && pasos[k].regla.dec;
    if (!dec) { q(".th-dec").innerHTML = '<span class="nada">' + (k < pasos.length && pasos[k].regla.tipo === "empieza" ? "Todavía no se ha preguntado nada." : "En este paso no se pregunta nada.") + "</span>"; return; }
    const elegida = dec.filas.some(f => f.es === "si"), ult = dec.filas.map(f => !!f.es).lastIndexOf(true), parado = pasos[k].regla.tipo === "falla";
    q(".th-dec").innerHTML = '<div class="de">' + esc(dec.de) + "</div>" + dec.filas.map((f, i) => {
      const dice = f.es === "no" ? (f.patron !== undefined ? cod(f.con) + " no es " + cod(f.patron) : cod(f.con) + " es falso")
        : f.es === "si" ? (f.con ? cod(f.con) + " es verdad" : /otherwise$/.test(f.preg) ? "vale siempre" : "encaja") : elegida && i > ult ? "ya no se mira" : "";
      return '<div class="p ' + (f.es || "") + (i === ult && !parado ? " ya" : "") + '"><i>' + (f.es === "no" ? "✗" : f.es === "si" ? "✓" : "·") + "</i><span>" + esc(f.preg) + "</span><small>" + dice + "</small></div>";
    }).join("");
  }

  // ── los tipos ──
  const trozoT = f => T.expr.slice(f.a, f.b);
  const partes = t => { const xs = []; let n = 0, s = ""; for (const p of t.split(/( -> |[()[\]])/)) { if (p === "(" || p === "[") n++; if (p === ")" || p === "]") n--; if (p === " -> " && !n) { xs.push(s); s = ""; } else s += p; } return xs.concat(s); };
  const chapa = t => partes(t).map(x => '<span class="t t-' + esc(x.replace(/\W/g, "")) + '">' + esc(x) + "</span>").join('<span class="fl2">→</span>');
  function pintaTipos() {
    const vistas = T.filas.slice(0, Math.min(k, T.filas.length));
    q(".th-piz").innerHTML = !vistas.length ? '<div class="r ya"><span>' + esc(T.expr) + "</span></div>" : vistas.map((f, i) =>
      '<div class="r' + (i === vistas.length - 1 ? " ya" : "") + '"><span><span class="fuera">' + esc(T.expr.slice(0, f.a)) + '</span><span class="pz">' + esc(trozoT(f)) + '</span><span class="fuera">' + esc(T.expr.slice(f.b)) + '</span></span><span class="dp">::</span><span>' +
      chapa(f.tipo) + "</span>" + (f.falla ? '<span><span class="mal">✗ hace falta</span>' + (f.pide ? chapa(f.pide) : "otra cosa") + "</span>" : "") + "</div>").join("");
  }
  function narraTipos() {
    if (k === 0) return "Antes de crear el programa, GHC averigua de qué tipo es cada trozo de la definición de " + cod(T.nombre) + ". Vamos a verlo, de los trozos pequeños a los grandes.";
    if (k > T.filas.length) return "Todo encaja, y GHC crea el programa. Ahora sí se puede ejecutar: escribe " + cod(D.ejecucion.salida.trim()) + ".";
    const i = k - 1, f = T.filas[i], x = cod(trozoT(f)), ps = partes(f.tipo), fin = i === T.filas.length - 1;
    if (f.falla) return "Aquí algo <b>no encaja</b>: " + x + " es de tipo " + cod(f.tipo) + ", y en ese sitio hace falta algo de tipo " + cod(f.pide || "?") + ". GHC no crea el programa.";
    const firma = fin && new RegExp("^" + T.nombre + " :: (.*)$", "m").exec(D.codigo);
    const cola = firma && firma[1].trim() === f.tipo ? " Es lo que anunciaba la firma, " + cod(firma[0]) + "." : "";
    if (f.op) { const o = partes(f.op.tipo); return cod(f.op.txt) + (o[0] === o[1] ? " quiere algo de tipo " + cod(o[0]) + " a cada lado, y lo tiene" : " quiere " + cod(o[0]) + " a la izquierda y " + cod(o[1]) + " a la derecha, y lo tiene") + ". El resultado es de tipo " + cod(f.tipo) + "." + cola; }
    const fn = T.filas.slice(0, i).filter(g => g.a === f.a && partes(g.tipo).length > 1).pop();
    if (fn) { const arg = T.filas.slice(0, i).filter(g => g.a >= fn.b && g.b <= f.b).sort((g, h) => (h.b - h.a) - (g.b - g.a))[0]; return cod(trozoT(fn)) + " pedía algo de tipo " + cod(partes(fn.tipo)[0]) + ", y " + (arg ? cod(trozoT(arg)) : "lo que le dan") + " lo es. <b>Encajan</b>: " + x + " es de tipo " + cod(f.tipo) + "." + cola; }
    if (ps.length > 1) return x + " es una función: recibe algo de tipo " + lista(ps.slice(0, -1).map(cod)) + " y devuelve algo de tipo " + cod(ps[ps.length - 1]) + ".";
    return x + " es de tipo " + cod(f.tipo) + "." + cola;
  }

  // ── la memoria ──
  const linea = (r, arriba) => {
    if (r.comparte !== undefined) return '<span class="th-rama">→ ' + (r.rama ? "la rama de " : "los de ") + esc(r.comparte) + "</span>";
    if (r.p) return "<i>" + esc(r.txt) + "</i>";
    if (r.l) return "[" + r.l.map(x => linea(x, true)).join(", ") + (r.cola ? ", …" : "") + "]";
    if (r.a) { const t = (r.c ? esc(r.c) + " " : "") + r.a.map(x => linea(x, false)).join(r.c ? " " : ", "); return r.c ? (arriba ? t : "(" + t + ")") : "(" + t + ")"; }
    return esc(r.v);
  };
  const casilla = (r, antes) => {
    const nueva = antes !== undefined && JSON.stringify(antes) !== JSON.stringify(r) && !r.p;
    if (r.r !== undefined) return '<span class="th-v fin">↺ vuelve a ' + esc(r.r) + "</span>";
    if (r.comparte !== undefined) return '<span class="th-v comp">→ ' + (r.rama ? "la rama de " + esc(r.comparte) : r.desde ? "los de " + esc(r.comparte) + ", desde el " + (r.desde + 1) + ".º" : "los de " + esc(r.comparte)) + "</span>";
    if (r.p) return '<span class="th-v p"><i>pendiente</i>' + esc(r.txt) + "</span>";
    if (r.l) return r.l.map((x, i) => casilla(x, antes ? (antes.l || [])[i] || { p: 1 } : undefined)).join("") + (r.cola ? casilla(r.cola) : '<span class="th-v fin">fin</span>');
    if (r.a && r.c && r.a.some(x => x.a || x.comparte !== undefined)) return '<span class="th-v arbol' + (nueva ? " cambia" : "") + '">' + linea(r, true) + "</span>";      // un dato dentro de otro (un árbol): en una línea, como se escribe
    if (r.a) return '<span class="th-v par">' + (r.c ? esc(r.c) : "") + r.a.map((x, i) => casilla(x, antes && antes.a ? antes.a[i] : antes ? { p: 1 } : undefined)).join("") + "</span>";
    return '<span class="th-v' + (nueva ? " cambia" : "") + '">' + esc(r.v) + "</span>";
  };
  function pintaMemoria() {
    const n = Math.min(k, pasos.length - 1), a = n ? pasos[n - 1] : null;
    q(".th-mem").innerHTML = pasos[n].mem.map(r => {
      const w = a && a.mem.find(x => x.nombre === r.nombre);
      return '<div class="th-nom"><b>' + esc(r.nombre) + (r.de ? "<small>dentro de " + esc(r.de) + "</small>" : "") + '</b><div class="th-cel">' + casilla(r, k >= pasos.length ? undefined : w || undefined) + "</div></div>";
    }).join("") || '<span style="color:#5E5E5E;font-style:italic">Todavía no hay ningún nombre.</span>';
  }

  function pintaTerminal() {
    let h = '<span class="prompt">$ </span>' + esc(D.compilacion.orden) + "\n", malo = false;
    if (T && k < total - 1) { q(".th-term").innerHTML = h; return; }
    (D.compilacion.mensajes || "").replace(/\n+$/, "").split("\n").forEach(m => { if (/error:/.test(m)) malo = true; h += malo ? '<span class="err">' + esc(m) + "</span>\n" : esc(m) + "\n"; });
    if (!compila) { q(".th-term").innerHTML = h + '<span class="fin">(no se ha creado el programa)</span>'; return; }
    h += '<span class="prompt">$ </span>./programa\n';
    if (T) { q(".th-term").innerHTML = h + '<span class="nuevo">' + esc(D.ejecucion.salida) + '</span><span class="fin">(el programa ha terminado)</span>'; return; }
    let escrito = "";
    pasos.slice(0, k + 1).forEach((p, i) => {
      // lo que alguien teclea para getLine: en la terminal se ve, aunque no lo escriba el programa
      if (p.lee !== undefined) { h += '<span class="lee' + (i === k ? " nuevo" : "") + '">' + esc(p.lee) + "</span>"; return; }
      if (p.escribe === undefined) return; escrito += p.escribe; h += i === k ? '<span class="nuevo">' + esc(p.escribe) + "</span>" : esc(p.escribe); });
    const fin = k >= pasos.length || (pasos[k].regla.tipo === "falla");
    if (fin && D.fallo) h += '<span class="err">' + esc(D.ejecucion.salida.slice(escrito.length)) + "</span>";
    if (k >= pasos.length) h += '<span class="fin">(' + (D.fallo ? "el programa se ha parado; código de salida " + D.ejecucion.codigo_salida : "el programa ha terminado") + ")</span>";
    q(".th-term").innerHTML = h;
  }

  // ── la narración ──
  const trozo = (p, tipo) => { const m = p.marcas.find(x => x[0] === tipo); return m ? p.expr.slice(m[1], m[2]).replace(/^\((.*)\)$/, (t, d) => { let n = 0; for (const c of d) { if (c === "(") n++; if (c === ")" && --n < 0) return t; } return d; }) : ""; };
  function sigue(p) {
    const t = trozo(p, "toca");
    if (!t) { const n = p.mem.find(r => r.p && new RegExp("(^|[^\\w'])" + r.nombre + "($|[^\\w'])").test(p.expr)); return n && p.regla.tipo === "empieza" ? " Para eso hace falta saber qué hay en " + cod(n.nombre) + "." : ""; }
    // lo que hay que calcular es la línea entera: es una acción, y aún no se sabe cuál
    if (t === p.expr) return " Antes de cumplirla, hay que calcular qué acción es.";
    return " Ahora hace falta saber cuánto vale " + cod(t) + ".";
  }
  function narraError() {
    if (k === 0) return "GHC ha leído el programa entero y no lo acepta: " + (errores.length === 1 ? "hay un error" : "hay " + errores.length + " errores") + ". No hay programa que ejecutar. Avanza para ver qué ha visto.";
    const p = errores[k - 1]; let es = (C.traduce || {})[p.codigo] || "";
    if (!es) for (const [re, f] of TRADUCE) { const m = re.exec(p.mensaje); if (m) { es = f(m); break; } }
    return "Línea " + p.linea + ": GHC dice " + cod(p.mensaje.split("\n")[0]) + (es ? ", o sea: " + conCodigo(es) : "") + "." + (p.ayudas.length ? " Y propone un arreglo: " + cod(p.ayudas[0]) + "." : "");
  }
  function narra() {
    if (T) return narraTipos();
    if (!compila) return narraError();
    if (k === pasos.length) {
      const pend = (pasos[k - 1].mem || []).filter(r => r.p).map(r => cod(r.nombre));
      if (D.fallo) return "El programa se ha parado. El código de salida es " + cod(D.ejecucion.codigo_salida) + ": quiere decir que algo ha fallado.";
      return cod("main") + " ha terminado." + (pend.length ? " " + lista(pend) + (pend.length === 1 ? " se ha quedado sin calcular: nadie ha preguntado por ese nombre." : " se han quedado sin calcular: nadie ha preguntado por ellos.") : "");
    }
    const p = pasos[k], a = k ? pasos[k - 1] : null, r = p.regla;
    const compartido = p.marcas.filter(m => m[0] === "comp");
    const aviso = () => { if (!compartido.length) return ""; const t = p.expr.slice(compartido[0][1], compartido[0][2]).replace(/^\((.*)\)$/, "$1"); const veces = compartido.filter(m => p.expr.slice(m[1], m[2]).replace(/^\((.*)\)$/, "$1") === t).length; return veces > 1 ? " " + cod(t) + " sale " + (veces === 2 ? "dos" : veces) + " veces, pero es <b>un solo cálculo</b>." : ""; };
    switch (r.tipo) {
      case "empieza": {
        const m = p.expr.match(/^(print|putStrLn|putStr) (.*)$/s), ret = p.expr.match(/^(return|pure) (.*)$/s);
        if (ret) { const v = ret[2].replace(/^\((.*)\)$/s, "$1"); return (p.s === 0 ? "El programa empieza por " + cod("main") + ", y lo primero es" : "Ahora toca") + " " + cod(p.expr) + ". No hace nada con el mundo: solo da " + cod(v) + (/^(\(\)|-?[\d.]+(e-?\d+)?|"[^"]*"|'.'|[A-Z][\w']*)$/.test(v) ? "." : ", y sin calcularlo todavía."); }
        const que = m ? (m[1] === "print" ? "pide escribir cuánto vale " + cod(m[2].replace(/^\((.*)\)$/, "$1")) : "pide escribir un texto") + "." : p.expr === "getLine" ? "pide una línea al teclado, con " + cod("getLine") + "." : "tiene que hacer " + cod(p.expr) + ".";
        const t = trozo(p, "toca");
        return (p.s === 0 ? "El programa empieza por " + cod("main") + ", que " : "Ahora, " + cod("main") + " ") + que + (a && pasos[k + 1] && pasos[k + 1].regla.tipo === "sabido" ? "" : !t ? (m && m[1] !== "print" && !sigue(p) ? " El texto ya está: no hay nada que calcular." : sigue(p)) : m && m[1] === "print" && m[2].replace(/^\((.*)\)$/, "$1") === t ? "" : sigue(p));
      }
      case "prueba": {
        const fs = r.dec.filas, f = fs[fs.map(x => x.es === "no").lastIndexOf(true)], queda = fs.some(x => !x.es);
        return (f.patron !== undefined ? "¿Encaja " + cod(f.preg.replace(/\s+/g, " ")) + "? No: " + cod(f.con) + " no es " + cod(f.patron) + "." : "¿Es verdad " + cod(f.con) + "? No.") + (queda ? " Se prueba la siguiente." : " Y ya no queda ninguna por probar.");
      }
      case "ecuacion": {
        if (r.dec) {
          const fs = r.dec.filas, i = fs.findIndex(x => x.es === "si"), f = fs[i];
          const con = r.lig.filter(x => x.texto !== x.nombre).map(x => cod(x.nombre) + " = " + cod(x.texto));
          return (f.con ? "¿Es verdad " + cod(f.con) + "? <b>Sí</b>." : /otherwise$/.test(f.preg) ? cod("otherwise") + " quiere decir «en cualquier otro caso»: <b>vale siempre</b>." : "¿Encaja " + cod(f.preg.replace(/\s+/g, " ")) + "? <b>Sí</b>" + (con.length ? ", con " + lista(con) : "") + ".") +
            " Se usa la línea " + r.linea + (i < fs.length - 1 ? ", y las de debajo ya no se miran." : ".") + aviso() + sigue(p);
        }
        const con = r.lig.filter(x => x.texto !== x.nombre).map(x => cod(x.nombre) + " = " + cod(x.texto));
        const una = !/\n/.test(r.texto);
        return (r.linea && a && D.codigo.includes(r.texto) ? "Línea " + r.linea + ": s" : "S") + "e usa la ecuación " + (una ? cod(r.texto) : "de " + cod(r.nombre)) + (D.codigo.includes(r.texto) ? "" : ", de la biblioteca") + (r.inst ? (/^por defecto de /.test(r.inst) ? ", la que " + cod(r.inst.slice(15)) + " trae por defecto" : ", de la instancia " + cod(r.inst)) : "") + (con.length ? ", con " + lista(con) : "") + "." + aviso() + sigue(p);
      }
      case "print": return cod("print x") + " quiere decir " + cod("putStrLn (show x)") + ": para escribir el dato, " + cod("print") + " usa su " + cod("show") + ". Y este tipo tiene uno propio, el de su instancia." + aviso() + sigue(p);
      case "nombre": return (D.codigo.includes(r.texto) ? "Línea " + r.linea + ": " + cod(r.texto.replace(/\s+/g, " ")) + "." : cod(r.texto.replace(/\s+/g, " ")) + ", de la biblioteca.") + " Se cambia el nombre por lo que es." + aviso() + sigue(p);
      case "cuenta": {
        const n = p.marcas.filter(m => m[0] === "nuevo").length;
        if (r.nombre === "seq") return "El primer dato de " + cod("seq") + " ya está calculado, que es lo que " + cod("seq") + " exige. Se sigue con el segundo." + sigue(p);
        if (r.nombre === "enumFrom" || r.nombre === "enumFromTo") return cod(r.antes) + " entrega su primer elemento y deja el resto <b>pendiente</b>: " + cod(r.despues) + "." + sigue(p);
        return cod(r.antes) + " es " + cod(r.despues) + "." + (n > 1 ? " Se calcula <b>una sola vez</b>, y cambia en los " + (n === 2 ? "dos" : n) + " sitios a la vez." : "") + sigue(p);
      }
      case "sabido": return lista(r.nombres.map(x => cod(x.nombre) + " ya se sabe: es " + cod(x.vale))) + ". No hay que volver a calcular" + (r.nombres.length > 1 ? "los" : "lo") + "." + sigue(p);
      case "si": return "La condición es " + cod(r.si ? "True" : "False") + ": queda lo que va detrás de " + cod(r.si ? "then" : "else") + "." + sigue(p);
      case "caso": return "Línea " + r.linea + ": este es el caso que encaja." + sigue(p);
      case "lambda": if (r.sec) return cod(r.antes) + " quiere decir " + cod(r.despues) + "." + aviso() + sigue(p); return "Se aplica la función" + (r.lig.length ? ", con " + lista(r.lig.map(x => cod(x.nombre) + " = " + cod(x.texto))) : "") + "." + aviso() + sigue(p);
      case "lee": return cod("getLine") + " espera a que alguien escriba una línea y pulse Intro. Aquí se escribe " + cod(r.texto) + ", y eso es lo que da: un " + cod("String") + ".";
      case "escribe": return (a && a.s === p.s && a.regla.tipo === "empieza" ? "" : "Ya no queda nada que calcular. ") + "Escribe " + cod(r.texto.replace(/\n$/, "")) + " en la terminal.";
      case "falla": if (/^Non-exhaustive/.test(r.texto)) return "Se han probado todas, y <b>ninguna vale</b>. Para " + cod(r.dec ? r.dec.de : trozo(p, "toca")) + " no hay respuesta, así que el programa se para.";
        if (r.texto === "<<loop>>") { const b = a && a.regla.tipo === "nombre" ? cod(a.regla.nombre) : "ese nombre"; return "Para saber cuánto vale " + b + " hace falta saber cuánto vale… " + b + ". El cálculo <b>se muerde la cola</b>: el programa se da cuenta, se para y escribe " + cod(r.texto) + "."; } return cod(trozo(a || p, "toca") || p.expr) + " no se puede calcular. El programa se para aquí, y el motivo sale en la terminal: " + cod(r.texto) + ".";
    }
    return "";
  }

  function pinta() {
    if (T) { pintaCodigo(T.linea, !compila && k === total - 1 ? "error" : "activa"); q(".th-donde").textContent = k === total - 1 ? (compila ? "compila" : "no compila") : ""; pintaTipos(); }
    else if (!compila) { const e = k ? errores[k - 1] : null; pintaCodigo(e ? e.linea : null, "error"); q(".th-donde").textContent = "no compila"; }
    else {
      const fin = k === pasos.length, r = fin ? {} : pasos[k].regla;
      pintaCodigo(r.linea && D.codigo.includes(r.texto || "\u0000") ? r.linea : !fin && (k === 0 || r.tipo === "empieza" || r.tipo === "escribe" || r.tipo === "lee") ? donde(pasos[k]) : null);
      q(".th-donde").textContent = fin ? (D.fallo ? "se ha parado" : "ha terminado") : "";
      pintaPizarra(); if (arbol) pintaArbol(); if (hayDec) pintaPreguntas(); if (hayMem) pintaMemoria();
    }
    pintaTerminal();
    q(".th-narr").innerHTML = narra() + (notas[k + 1] ? " " + notas[k + 1] : "");
    q(".th-cuenta").textContent = "paso " + (k + 1) + " de " + total;
    q(".atras").disabled = k === 0;
    q(".paso").disabled = k === total - 1;
  }
  // la línea de main en la que está la acción número s
  const acciones = lineas.map((l, i) => [l, i + 1]).filter(([l]) => /(^main\s*=\s*(?!do\b)\S)|(^\s+(print|putStrLn|putStr)\b)/.test(l)).map(x => x[1]);
  // (las trazas nuevas traen la línea, p.l; las de antes, solo el número de acción)
  const donde = p => p.l || acciones[p.s] || (lineas.findIndex(l => /^main\s*=/.test(l)) + 1) || null;

  const para = () => { clearInterval(timer); timer = null; q(".repro").textContent = "Reproducir"; };
  q(".paso").onclick = () => { para(); if (k < total - 1) { k++; pinta(); } };
  q(".atras").onclick = () => { para(); if (k > 0) { k--; pinta(); } };
  q(".reini").onclick = () => { para(); k = 0; pinta(); };
  q(".repro").onclick = () => {
    if (timer) return para();
    if (k === total - 1) k = 0;
    q(".repro").textContent = "Pausa";
    timer = setInterval(() => { if (k >= total - 1) return para(); k++; pinta(); }, 2000);
  };
  pinta();
}

export { dibuja };
export default { render };
