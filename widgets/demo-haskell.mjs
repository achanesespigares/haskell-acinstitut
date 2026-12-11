// demo-haskell.mjs · el visualizador de demostraciones (AC Institut · anywidget)
// Una demostración es una pizarra con letras: cada renglón es igual al anterior, y al lado va la razón.
// Si es por inducción, hay dos pizarras: la del caso [] y la del caso x : xs, con su hipótesis.
// Todo sale de datos/demos/NOMBRE.json, que escribe herramientas/demostrar.py solo si Lean 4 ha
// comprobado cada renglón: el visualizador no demuestra nada, solo lo cuenta.
// En el capítulo:  {"archivo":"datos/demos/10-demostrar-2.json","config":{"etiqueta":"…","idea":"…","notas":{"3":"…"}}}
const ESTILOS = `
.dm{ --acento:#7A1F36; --suave:#F6F0EE; --oscuro:#5A1628; --banda:#6B6B6B; --fila:#D4D4D4; --fondo:#F4F4F4;
  --sub:#333; --tinta:#111; --si:#2D5A48; --sisuave:#E1EDE6; --toca:#F2DDE2;
  --titulo:"Montserrat","Helvetica Neue",Arial,sans-serif; --texto:"Arimo","Liberation Sans",Arial,sans-serif;
  --mono:"IBM Plex Mono",ui-monospace,Menlo,monospace;
  font:400 15px/1.55 var(--texto); color:var(--tinta); background:#fff; display:flex; flex-direction:column; gap:16px;
  padding:16px; border:1px solid var(--fila); border-radius:10px; margin:1.25rem 0; }
.dm *{ box-sizing:border-box; min-width:0; }
.dm p{ margin:0; }
.dm-cab{ display:flex; justify-content:space-between; align-items:baseline; gap:10px; flex-wrap:wrap; }
.dm-tit{ font:700 18px/1.2 var(--titulo); }
.dm-etq{ font:600 10.5px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--acento);
  border:1.5px solid var(--acento); border-radius:6px; padding:5px 8px; }
.dm-idea{ border-left:4px solid var(--acento); padding:2px 0 2px 12px; color:var(--sub); }
.dm-caja{ border:2px solid var(--tinta); background:#fff; }
.dm-barra{ background:var(--tinta); color:#fff; padding:6px 12px; font:600 10.5px/1.2 var(--titulo); letter-spacing:.12em;
  text-transform:uppercase; display:flex; justify-content:space-between; gap:2px 8px; flex-wrap:wrap; }
.dm-barra.vino{ background:var(--acento); }
.dm-enun{ padding:12px 14px; display:flex; flex-direction:column; gap:4px; }
.dm-enun code{ font:600 17px/1.4 var(--mono); white-space:pre-wrap; }
.dm-enun small{ color:var(--sub); font-size:13.5px; }
.dm-caso[data-futuro]{ opacity:.45; }
.dm-hip{ margin:10px 14px 0; padding:7px 10px; border:1.5px dashed var(--si); background:var(--sisuave); border-radius:6px;
  font:500 14px/1.4 var(--mono); color:var(--si); white-space:pre-wrap; }
.dm-hip b{ font:700 10px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; display:block; margin-bottom:5px; }
.dm-piz{ padding:10px 14px 14px; overflow-x:auto; }
.dm-r{ display:grid; grid-template-columns:2.4ch max-content minmax(14ch,1fr); column-gap:14px; align-items:baseline;
  font:500 15px/1.35 var(--mono); padding:5px 0; color:#5E5E5E; min-width:max-content; }
.dm-r .ig{ color:var(--acento); font-weight:700; }
.dm-r .ex{ white-space:pre; }
.dm-r .por{ font:400 12.5px/1.35 var(--texto); color:var(--banda); white-space:nowrap; }
.dm-r .por::before{ content:"{ "; } .dm-r .por::after{ content:" }"; } .dm-r .por:empty::before, .dm-r .por:empty::after{ content:""; }
.dm-r.ya{ color:var(--tinta); font-weight:600; }
.dm-r.ya .ex{ background:var(--toca); box-shadow:0 0 0 3px var(--toca); border-radius:2px; }
.dm-r.ya .por{ color:var(--acento); font-weight:600; }
.dm-r.hip .por{ color:var(--si); }
.dm-fin{ padding:0 14px 12px; font:700 13px/1.3 var(--titulo); color:var(--si); }
.dm-narr{ min-height:4.4em; padding:10px 12px; background:var(--suave); border-left:4px solid var(--acento); }
.dm-narr code{ font:500 13px/1 var(--mono); background:#fff; color:var(--tinta); padding:2px 5px; border-radius:4px; }
.dm-lean{ font:500 12.5px/1.4 var(--texto); color:var(--banda); }
.dm-mandos{ display:flex; gap:8px; flex-wrap:wrap; align-items:center; }
.dm-mandos button{ font:600 14px/1 var(--titulo); min-height:40px; padding:0 14px; border:2px solid var(--tinta); background:#fff; color:var(--tinta); border-radius:6px; cursor:pointer; }
.dm-mandos button.pri{ background:var(--acento); border-color:var(--acento); color:#fff; }
.dm-mandos button:disabled{ opacity:.4; cursor:default; }
.dm-mandos button:focus-visible{ outline:3px solid var(--acento); outline-offset:2px; }
.dm-cuenta{ font:500 12.5px/1 var(--mono); color:var(--banda); margin-left:auto; }
@media (max-width:480px){ .dm{ padding:12px; } .dm-r{ grid-template-columns:2.4ch max-content; font-size:13.5px; row-gap:1px; }
  .dm-r .por{ grid-column:2; white-space:normal; } .dm-enun code{ font-size:15px; } .dm-hip{ font-size:13px; } }
`;

const esc = s => String(s).replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
// en la narración, lo que va entre comillas invertidas se escribe como código; y los trozos de Haskell
// que aparecen tal cual (con letras, paréntesis y operadores) se dejan como texto normal
const conCodigo = s => esc(s).replace(/`([^`]+)`/g, "<code>$1</code>").replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>");

function render({ model, el }) {
  const C = model.get("config") || {};
  const notas = C.notas || {};
  el.innerHTML = "<style>" + ESTILOS + '</style><div class="dm"><div class="dm-cab"><p class="dm-tit"></p><span class="dm-etq"></span></div>' +
    '<p class="dm-idea"></p><div class="dm-caja"><div class="dm-barra vino"><span>Lo que hay que demostrar</span><span class="dm-ind"></span></div><div class="dm-enun"></div></div>' +
    '<div class="dm-casos"></div><p class="dm-narr" aria-live="polite"></p><p class="dm-lean"></p>' +
    '<div class="dm-mandos"><button class="atras" aria-label="Paso atrás">◀</button><button class="pri paso">Paso ▶</button>' +
    '<button class="repro">Reproducir</button><button class="reini">Reiniciar</button><span class="dm-cuenta"></span></div></div>';
  const q = s => el.querySelector(s);
  return fetch(new URL("../" + model.get("archivo"), import.meta.url)).then(r => r.json()).then(D => {
    q(".dm-tit").textContent = C.titulo || D.titulo || "";
    q(".dm-etq").textContent = C.etiqueta || "demostración";
    q(".dm-idea").textContent = C.idea || ""; if (!C.idea) q(".dm-idea").style.display = "none";
    q(".dm-enun").innerHTML = "<code>" + esc(D.enunciado) + "</code><small>" + esc(D.para || "") + "</small>";
    q(".dm-ind").textContent = D.induccion ? "por inducción sobre " + D.induccion : D.casos_de ? "por casos sobre " + D.casos_de : "";
    q(".dm-lean").textContent = "Cada igualdad de esta demostración la ha comprobado " + (D.comprobado.lean.match(/Lean \(version [\d.]+/) ? "Lean " + D.comprobado.lean.match(/version ([\d.]+)/)[1] : "Lean") + ".";
    // los pasos, uno detrás de otro: el caso [] entero y después el caso x : xs
    const orden = []; D.casos.forEach((c, ci) => c.pasos.forEach((p, pi) => orden.push({ ci, pi, p })));
    const total = orden.length + 1; let k = 0, timer = null;
    const pinta = () => {
      const ya = k < orden.length ? orden[k] : null;
      q(".dm-casos").innerHTML = D.casos.map((c, ci) => {
        const vistos = c.pasos.filter((_, pi) => orden.findIndex(o => o.ci === ci && o.pi === pi) <= Math.min(k, orden.length - 1));
        const futuro = !vistos.length;
        return '<div class="dm-caja dm-caso"' + (futuro ? " data-futuro" : "") + '><div class="dm-barra"><span>' + esc(c.titulo) + "</span><span>" +
          (vistos.length === c.pasos.length ? "lado derecho: hecho" : "") + "</span></div>" +
          (c.hipotesis ? '<p class="dm-hip"><b>Hipótesis: ya vale para el resto</b>' + esc(c.hipotesis) + "</p>" : "") +
          '<div class="dm-piz">' + (futuro ? '<div class="dm-r"><span></span><span class="ex">…</span><span class="por"></span></div>' :
            vistos.map((p, i) => '<div class="dm-r' + (ya && ya.ci === ci && ya.pi === i ? " ya" : "") + (p.por === "hipótesis de inducción" ? " hip" : "") + '"><span class="ig">' + (i ? "=" : "") + '</span><span class="ex">' + esc(p.e) + '</span><span class="por">' + esc(p.por || "") + "</span></div>").join("")) +
          "</div>" + (vistos.length === c.pasos.length && (k === orden.length || orden[k].ci > ci) ? '<p class="dm-fin">✓ ' + (D.induccion || D.casos_de ? "Caso demostrado" : "Demostrado") + "</p>" : "") + "</div>";
      }).join("");
      const n = k + 1;
      q(".dm-narr").innerHTML = (ya ? conCodigo(ya.p.dice || (ya.p.por ? "Por " + ya.p.por + "." : "")) :
        D.casos_de ? "Los " + (D.casos.length === 2 ? "dos" : D.casos.length) + " casos están demostrados, y no hay más: " + conCodigo(D.cierre || "") :
        D.induccion ? "Los dos casos están demostrados. Para la lista vacía, vale. Y si vale para una lista, vale para la que tiene un vagón más. Así que vale para <b>todas</b> las listas finitas: de [] se llega a cualquiera enganchando vagones." :
          "Del lado izquierdo se ha llegado al derecho con igualdades. Vale para <b>cualquier</b> valor, porque no se ha usado ninguno.") + (notas[n] ? " " + notas[n] : "");
      q(".dm-cuenta").textContent = "paso " + n + " de " + total;
      q(".atras").disabled = k === 0; q(".paso").disabled = k === total - 1;
    };
    const para = () => { clearInterval(timer); timer = null; q(".repro").textContent = "Reproducir"; };
    q(".paso").onclick = () => { para(); if (k < total - 1) { k++; pinta(); } };
    q(".atras").onclick = () => { para(); if (k > 0) { k--; pinta(); } };
    q(".reini").onclick = () => { para(); k = 0; pinta(); };
    q(".repro").onclick = () => {
      if (timer) return para();
      if (k === total - 1) k = 0;
      q(".repro").textContent = "Pausa";
      timer = setInterval(() => { if (k >= total - 1) return para(); k++; pinta(); }, 2500);
    };
    pinta();
  });
}

export default { render };
