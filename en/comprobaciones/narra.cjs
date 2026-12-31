// narra.cjs · recorre cada visualizador en inglés (trazas y demostraciones), paso a paso, y guarda todo lo que se lee en él.
//
//   node en/comprobaciones/narra.cjs SALIDA.txt [FRASES.txt] [14 15…]
//
// Lee en/_obra (hay que haber pasado antes en/construye.py). Avisa de lo que parece español y de un «undefined», y compara con el
// visualizador español: los mismos pasos. SALIDA.txt lleva todo; FRASES.txt, cada frase una sola vez, con los nombres y los números tapados.
const { chromium } = require("playwright");
const fs = require("fs"), path = require("path"), http = require("http");
const EN = path.resolve(__dirname, ".."), RAIZ = path.resolve(EN, ".."), OBRA = path.join(EN, "_obra");
const args = process.argv.slice(2), solo = args.filter(a => /^\d\d$/.test(a)), [salida, frases] = args.filter(a => !/^\d\d$/.test(a));
const RAROS = /[áéíóúñÁÉÍÓÚÑ¿¡«»]/, PALABRAS = /\b(el|la|los|las|del|una|unos|que|para|con|por|está|esta|este|sin|más|como|cuando|línea|fila|paso|pasos|siguiente|vacío|vacía|pendiente|valor|vale|se|su|undefined|programa|dentro)\b/;
const DEJADO = [/café/g, /afé/g, /fé/g, /'?é'?/g, /THE É/g, /"é"/g, /¡Ya, ya!/g, /[¡]/g, /\("ya", ?[^)]*\)/g];
// los dos visualizadores con otro texto (y por eso otros pasos): «oso» → «noon», «ñu» → «café»
const OTROS_PASOS = new Set(["19-io-4", "23-quickcheck-4"]);
const sirve = raiz => new Promise(ok => { const s = http.createServer((q, r) => { const f = path.join(raiz, decodeURIComponent(q.url.split("?")[0])); fs.readFile(f, (e, b) => { r.writeHead(e ? 404 : 200, { "Content-Type": f.endsWith("mjs") ? "text/javascript" : f.endsWith("json") ? "application/json" : "text/html" }); r.end(e ? "" : b); }); }).listen(0, () => ok(s)); });
const visores = (dir, c) => [...fs.readFileSync(path.join(dir, c), "utf8").matchAll(/```\{anywidget\} \.\.\/widgets\/((?:traza|demo)-haskell)\.mjs\n(.*?)\n\s*```/gs)].map(m => [m[1], JSON.parse(m[2])]);
const recorre = (pag, base, w, d) => pag.evaluate(async ([base, w, d]) => {
  const m = await import(base + "/widgets/" + w + ".mjs");
  const el = document.createElement("div"); document.body.innerHTML = ""; document.body.appendChild(el);
  if (m.dibuja) m.dibuja(el, d.config || {}, await (await fetch(base + "/" + d.archivo)).json());
  else m.default.render({ model: { get: k => d[k] }, el });
  for (let i = 0; i < 100 && !(el.querySelector(".paso") && el.querySelector("[class$=-cuenta]").textContent); i++) await new Promise(r => setTimeout(r, 20));
  const p = w === "traza-haskell" ? "th" : "dm", q = s => el.querySelector("." + p + "-" + s), lee = x => (x ? x.innerText.replace(/\s*\n\s*/g, " | ") : "");
  const limpia = h => h.replace(/<\/?code>/g, "`").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&amp;/g, "&");
  const out = { cab: [lee(q("tit")), lee(q("etq")), lee(q("idea")), ...[...el.querySelectorAll("." + p + "-barra span")].map(lee)].join(" · "), pasos: [], term: "" };
  const foto = () => out.pasos.push([lee(q("cuenta")), limpia(q("narr").innerHTML), p === "th" ? ["piz-tit", "piz-nota", "piz", "mem", "dec", "arb", "donde"].map(x => lee(q(x))).join(" ‖ ") : lee(q("casos")) + " ‖ " + lee(q("ind")) + " ‖ " + lee(q("lean"))]);
  foto();
  const b = el.querySelector(".paso");
  while (!b.disabled && out.pasos.length < 3000) { b.click(); foto(); }
  out.term = p === "th" ? q("term").textContent : ""; out.fin = b.disabled;
  return out;
}, [base, w, d]).catch(e => ({ cab: "ERROR " + e.message, pasos: [], term: "", fin: false }));
(async () => {
  const [si, se] = [await sirve(OBRA), await sirve(RAIZ)];
  const nav = await chromium.launch(), pi = await nav.newPage(), pe = await nav.newPage();
  await pi.goto(`http://127.0.0.1:${si.address().port}/index.md`).catch(() => {}); await pe.goto(`http://127.0.0.1:${se.address().port}/index.md`).catch(() => {});
  let todo = "", mal = 0, n = 0, v = 0;
  const vistos = [], unicas = new Map();
  const caps = d => fs.readdirSync(d).filter(f => /^\d\d/.test(f) && (!solo.length || solo.includes(f.slice(0, 2)))).sort();
  const [ei, ee] = [caps(path.join(EN, "chapters")), caps(path.join(RAIZ, "capitulos"))];
  for (const [i, cap] of ei.entries()) {
    const [a, b] = [visores(path.join(EN, "chapters"), cap), visores(path.join(RAIZ, "capitulos"), ee[i])];
    for (const [j, [w, d]] of a.entries()) {
      const x = await recorre(pi, `http://127.0.0.1:${si.address().port}`, w, d), y = await recorre(pe, `http://127.0.0.1:${se.address().port}`, b[j][0], b[j][1]);
      v++; n += x.pasos.length;
      const avisa = t => { mal++; vistos.push(d.archivo.replace(/^.*\//, "") + ": " + t.slice(0, 330)); };
      if (!x.fin) avisa("no llega al final · " + x.cab);
      if (x.pasos.length !== y.pasos.length && !OTROS_PASOS.has(d.archivo.replace(/^.*\/|\.json/g, ""))) avisa(`${y.pasos.length} pasos en español y ${x.pasos.length} en inglés`);
      todo += `\n════ ${d.archivo}\n${x.cab}\n` + x.pasos.map(p => `▸ ${p[0]} · ${p[1]}\n     ${p[2]}`).join("\n") + "\n   term: " + x.term.replace(/\n/g, "\n         ") + "\n";
      for (const t of new Set([x.cab, ...x.pasos.flat(), ...x.term.split("\n")])) {
        let s = t; for (const r of DEJADO) s = s.replace(r, " ");
        if (/^ERROR/.test(t) || RAROS.test(s) || PALABRAS.test(s)) avisa(t);
      }
      for (const p of x.pasos) { const k = p[1].replace(/`[^`]*`/g, "`…`").replace(/\d+/g, "0"); if (!unicas.has(k)) unicas.set(k, d.archivo.replace(/^.*\/|\.json/g, "") + " · " + p[1]); }
    }
  }
  fs.writeFileSync(salida, todo);
  if (frases) fs.writeFileSync(frases, [...unicas.values()].join("\n") + "\n");
  vistos.slice(0, 80).forEach(x => console.log("✗", x));
  console.log(`${v} visualizadores, ${n} pasos, ${unicas.size} frases distintas, ${mal} con algo que mirar`);
  await nav.close(); si.close(); se.close();
  process.exitCode = mal ? 1 : 0;
})();
