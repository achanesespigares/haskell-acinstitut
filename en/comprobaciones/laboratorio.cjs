// laboratorio.cjs · ejecuta en Chromium los ejemplos del laboratorio, hasta el último paso, y unos cuantos programas que se escriben en él.
// GHC lo pone ghc.mjs, que contesta como el Playground. Con la web servida:
//     node en/comprobaciones/laboratorio.cjs [http://localhost:8123/en] [--todos] [--de-verdad]
// Sin --todos, un ejemplo de cada capítulo. Con --de-verdad, los programas propios van al Playground de verdad (hace falta red).
const { chromium } = require("playwright");
const TODOS = process.argv.includes("--todos"), VERDAD = process.argv.includes("--de-verdad");
const BASE = process.argv.slice(2).find(a => a.startsWith("http")) || "http://localhost:8123/en";
const ES = /[¿«»]|[áíóúñ]|\b(línea|paso|pasos|aviso|función|ejecuta|del|los|las|una|que|con|para|compila|programa|código|terminado|evaluador|escribe|pizarra|undefined)\b/i;
const M = "main :: IO ()\nmain = ";
const PROPIOS = {
  "changed": M + "print (sum [1 .. 5])\n",
  "type error": M + 'print (length 5)\n',
  "not in scope": M + "print (dubble 5)\n",
  "syntax": M + "print (2 + \n",
  "warning-free unused": "f :: Int -> Int\nf x = x\n\nmain :: IO ()\nmain = print 3\n",
  "divide by zero": M + "print (7 `div` 0)\n",
  "no pattern": "f :: Int -> Int\nf 1 = 2\n\nmain :: IO ()\nmain = print (f 3)\n",
  "head": M + "print (head ([] :: [Int]))\n",
  "error": M + 'error "too bad"\n',
  "loop": "x :: Int\nx = x + 1\n\nmain :: IO ()\nmain = print x\n",
  "infinite": M + "print (length [1 ..])\n",
  "keyboard": 'main :: IO ()\nmain = do\n  n <- getLine\n  putStrLn ("Hello, " ++ n)\n',
  "keyboard, nothing typed": "main :: IO ()\nmain = do\n  a <- getLine\n  b <- getLine\n  putStrLn (a ++ b)\n",
  "records, not in the evaluator": "data P = P { name :: String, age :: Int } deriving Show\n\nmain :: IO ()\nmain = print (P { name = \"Ana\", age = 3 })\n",
  "library not in the evaluator": "import Data.Bits\n\nmain :: IO ()\nmain = print (popCount (7 :: Int))\n",
  "where and guards": "f :: Int -> String\nf n\n  | n > m = \"big\"\n  | otherwise = \"small\"\n  where m = 10\n\nmain :: IO ()\nmain = putStrLn (f 11)\n",
  "warning": "{-# OPTIONS_GHC -Wall #-}\nf :: Maybe Int -> Int\nf (Just x) = x\n\nmain :: IO ()\nmain = print (f (Just 2))\n",
};
(async () => {
  const { contesta } = await import("./ghc.mjs");
  const b = await chromium.launch();
  let mal = 0;
  for (const w of [1280, 390]) {
    const ctx = await b.newContext({ viewport: { width: w, height: 1000 } }), p = await ctx.newPage();
    let real = 0, cae = false;
    if (!VERDAD) await p.route("https://play.haskell.org/**", async r => {
      if (cae) return r.abort();
      const h = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "content-type" };
      if (r.request().method() === "OPTIONS") return r.fulfill({ status: 204, headers: h });
      real++; await r.fulfill({ status: 200, headers: h, contentType: "application/json", body: JSON.stringify(contesta(JSON.parse(r.request().postData()))) });
    });
    p.on("console", m => { if (m.type() === "error" && !/jsdelivr|net::ERR_/.test(m.text())) { mal++; console.log("  consola:", m.text().slice(0, 200)); } });
    p.on("pageerror", e => { mal++; console.log("  error:", e.message.slice(0, 200)); });
    await p.goto(BASE + "/chapters/lab");
    await p.locator(".lab select option").nth(5).waitFor({ state: "attached" });
    const lab = p.locator(".lab"), estados = new Set();
    const corre = async () => {
      await p.locator(".lab .ejecuta").click();
      estados.add(await p.locator(".lab-estado").innerText());
      await p.locator(".lab .ejecuta:not([disabled])").waitFor({ timeout: 120000 });
      return lab.evaluate(el => {
        const t = new Set(), narr = [], res = el.querySelector(".lab-res");
        const coge = () => { res.innerText.split("\n").forEach(l => l.trim() && t.add(l.trim())); const n = res.querySelector(".th-narr"); if (n) narr.push(n.innerText); };
        coge();
        const s = res.querySelector(".paso"); let k = 0;
        if (s) while (!s.disabled && k++ < 3100) { s.click(); if (k < 400 || s.disabled) coge(); }
        return { k, fin: !s || s.disabled, visor: !!s, t: [...t], narr, aviso: el.querySelector(".lab-estado").innerText, clase: el.querySelector(".lab-estado").className, ancho: el.scrollWidth > el.clientWidth + 1 };
      });
    };
    const espanol = r => [...r.t, r.aviso].filter(x => ES.test(x.replace(/¡Ya, ya!|café|afé|naïve/g, "")));
    const ops = await p.locator(".lab select").evaluate(s => [...s.querySelectorAll("optgroup")].map(g => [...g.querySelectorAll("option")].map(x => [x.value, g.label + " · " + x.textContent])));
    const lista = TODOS && w === 1280 ? ops.flat() : ops.map((g, i) => g[i % g.length]);
    let bien = 0, pasos = 0, comprobados = 0;
    for (const [v, nombre] of lista) {
      await p.locator(".lab select").selectOption(v);
      const r = await corre(), es = espanol(r), si = / si$/.test(r.clase) || /GHC hasn't created/.test(r.aviso);
      if (/ si$/.test(r.clase)) comprobados++;
      if (r.fin && r.visor && !r.ancho && !es.length && si) { bien++; pasos += r.k; } else { mal++; console.log(w, "✗", nombre, r.fin ? "" : "no llega al final", r.ancho ? "se sale" : "", si ? "" : r.aviso, es.slice(0, 3)); }
    }
    console.log(w, bien, "de", lista.length, "ejemplos hasta el final,", pasos, "pasos;", comprobados, "con el evaluador igual que GHC;", real, "peticiones");
    for (const [n, cod] of Object.entries(PROPIOS).slice(0, w === 1280 ? 99 : 6)) {
      await p.locator(".lab textarea.codigo").fill(cod);
      if (n === "keyboard") await p.locator(".lab textarea.entrada").fill("Luis");
      if (n === "keyboard, nothing typed") await p.locator(".lab textarea.entrada").fill("Luis");
      const r = await corre(), es = espanol(r);
      if (es.length || !r.fin || r.ancho || (!r.visor && !r.aviso)) mal++;
      if (w === 1280) console.log(`\n[${n}] ` + r.narr.slice(0, 12).join("\n   ") + "\n   aviso: " + r.aviso + "\n   · " + r.t.slice(-5).join(" ⏎ ") + (es.length ? "\n   ES? " + es : ""));
    }
    if (w === 1280 && !VERDAD) {
      cae = true;
      for (const n of ["changed", "library not in the evaluator"]) { await p.locator(".lab textarea.codigo").fill(PROPIOS[n]); const r = await corre(); console.log(`\n[sin red: ${n}] ` + r.aviso + "\n   · " + r.t.slice(-4).join(" ⏎ ")); if (espanol(r).length) mal++; }
      await p.locator(".lab .abre").click(); await p.waitForTimeout(300);
      console.log("\n[abre] " + await p.locator(".lab-estado").innerText() + "\nestados: " + [...estados].join(" · ") + "\n" + (await p.locator(".lab").innerText()).split("\n").slice(0, 8).join(" / "));
    }
    const d = await p.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    if (d > 0) mal++;
    console.log(w, "desborde", d);
    await ctx.close();
  }
  await b.close();
  console.log(mal ? "✗ " + mal + " problemas" : "✓ sin problemas");
  process.exitCode = mal ? 1 : 0;
})();
