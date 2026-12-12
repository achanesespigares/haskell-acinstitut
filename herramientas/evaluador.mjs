// evaluador.mjs · el Haskell del libro, reescrito paso a paso (AC Institut)
//
// GHC calcula de una vez y no cuenta cómo. Este evaluador hace lo mismo despacio: coge una expresión
// y la va cambiando por otra igual, como en la pizarra. Sigue las dos reglas de GHC:
//   · pereza: solo se calcula lo que hace falta, y en el momento en que hace falta (de fuera adentro);
//   · compartir: lo que aparece en dos sitios con el mismo nombre se calcula una sola vez.
// Para eso la expresión es un grafo: dos apariciones de lo mismo son el mismo nodo, y al calcularlo
// cambian las dos a la vez.
//
// No hay que fiarse de él: herramientas/trazar.py comprueba, programa a programa, que escribe lo mismo
// que GHC y que usa las ecuaciones en el mismo orden que el depurador de GHCi.

// ───────────────────────────── léxico ─────────────────────────────
const RESERVADAS = new Set("case class data deriving do else if import in infix infixl infixr instance let module newtype of then type where _".split(" "));
const OPS_RESERVADAS = new Set(["..", "::", "=", "\\", "|", "<-", "->", "@", "~", "=>"]);
const SIMBOLO = /[!#$%&*+./<=>?@\\^|\-~:]/;

export function lexico(txt) {
  const out = []; let i = 0, lin = 1, ini = 0, bol = true;
  const error = m => { throw new Error("línea " + lin + ": " + m); };
  const pon = (k, v, de) => { out.push({ k, v, lin, col: de - ini + 1, fin: i - ini, bol, pos: de, posfin: i }); bol = false; };
  while (i < txt.length) {
    const c = txt[i];
    if (c === "\n") { lin++; i++; ini = i; bol = true; continue; }
    if (/\s/.test(c)) { i++; continue; }
    if (/^--+(?![!#$%&*+./<=>?@\\^|~:])/.test(txt.slice(i, i + 40))) { while (i < txt.length && txt[i] !== "\n") i++; continue; }
    if (txt.startsWith("{-", i)) { const f = txt.indexOf("-}", i); for (; i < f + 2; i++) if (txt[i] === "\n") { lin++; ini = i + 1; bol = true; } continue; }
    const de = i; let m;
    const r = txt.slice(i);
    if ((m = /^((?:[A-Z][\w']*\.)*)([a-z_][\w']*)/.exec(r))) { i += m[0].length; pon(RESERVADAS.has(m[0]) ? "res" : "vid", m[0], de); continue; }
    if ((m = /^\p{Ll}[\p{L}\w']*/u.exec(r))) { i += m[0].length; pon("vid", m[0], de); continue; }
    if ((m = /^\p{Lu}[\p{L}\w']*/u.exec(r))) { i += m[0].length; pon("cid", m[0], de); continue; }
    if ((m = /^\d+(\.\d+([eE][+-]?\d+)?|[eE][+-]?\d+)/.exec(r))) { i += m[0].length; pon("frac", m[0], de); continue; }
    if ((m = /^(0x[0-9a-fA-F]+|\d[\d_]*)/.exec(r))) { i += m[0].length; pon("int", m[0].replace(/_/g, ""), de); continue; }
    if ((m = /^'(\\[^']+|\\'|[^'\\])'/u.exec(r))) { i += m[0].length; pon("char", escapes(m[1]), de); continue; }
    if (c === '"') { let j = i + 1; while (txt[j] !== '"') { if (j >= txt.length) error("texto sin cerrar"); j += txt[j] === "\\" ? 2 : 1; } i = j + 1; pon("str", escapes(txt.slice(de + 1, j)), de); continue; }
    if ("()[],;`{}".includes(c)) { i++; pon("esp", c, de); continue; }
    if (SIMBOLO.test(c)) { while (i < txt.length && SIMBOLO.test(txt[i])) i++; const v = txt.slice(de, i); pon(OPS_RESERVADAS.has(v) ? "rop" : v[0] === ":" ? "cop" : "vop", v, de); continue; }
    error("no sé leer " + c);
  }
  return out;
}
const escapes = s => s.replace(/\\(n|t|\\|"|'|\d+|&)/g, (_, c) => ({ n: "\n", t: "\t", "\\": "\\", '"': '"', "'": "'", "&": "" }[c] ?? String.fromCodePoint(+c)));

// ───────────────────────────── sintaxis ─────────────────────────────
const FIJAS = { ".": [9, "r"], "!!": [9, "l"], "^": [8, "r"], "^^": [8, "r"], "**": [8, "r"], "*": [7, "l"], "/": [7, "l"], div: [7, "l"], mod: [7, "l"], quot: [7, "l"], rem: [7, "l"],
  "+": [6, "l"], "-": [6, "l"], ":": [5, "r"], "++": [5, "r"], "==": [4, "n"], "/=": [4, "n"], "<": [4, "n"], "<=": [4, "n"], ">": [4, "n"], ">=": [4, "n"], elem: [4, "n"], notElem: [4, "n"],
  "<$>": [4, "l"], "<*>": [4, "l"], "&&": [3, "r"], "||": [2, "r"], ">>": [1, "l"], ">>=": [1, "l"], "$": [0, "r"], "$!": [0, "r"], seq: [0, "r"], "<>": [6, "r"] };

export function sintaxis(txt, fijas = { ...FIJAS }) {
  const T = lexico(txt); let p = 0; const ctx = []; let inicio = -1;
  const FIN = { k: "fin", v: "" };
  // la regla del sangrado: una línea que empieza en la columna del bloque (o antes) cierra lo que se estaba leyendo
  const mira = (j = 0) => { const t = T[p + j]; if (!t) return FIN; if (ctx.length && t.bol && t.col <= ctx[ctx.length - 1] && p + j !== inicio) return FIN; return t; };
  const es = (v, j = 0) => { const t = mira(j); return t.k !== "str" && t.k !== "char" && t.v === v; };
  const come = v => { if (!es(v)) falla("se esperaba «" + v + "»"); return T[p++]; };
  const falla = m => { const t = T[p] || T[T.length - 1]; throw new Error("línea " + t.lin + ", columna " + t.col + ": " + m + " y hay «" + (T[p] ? T[p].v : "el final") + "»"); };
  function bloque(item) {
    const out = [];
    const t = T[p]; if (!t || (ctx.length && t.col <= ctx[ctx.length - 1])) return out;
    const n = t.col; ctx.push(n);
    for (;;) {
      const u = T[p];
      if (!u || (u.bol && u.col < n && p !== inicio)) break;
      if (u.v === ";" && u.k === "esp") { p++; continue; }
      if (out.length && !(u.bol && u.col === n) && !(T[p - 1].v === ";" && T[p - 1].k === "esp")) break;
      const antes = inicio; inicio = p; out.push(item()); inicio = antes === p ? antes : -1;
    }
    ctx.pop(); return out;
  }
  const hecho = (e, de) => { e.s0 = T[de]; e.s1 = T[p - 1]; return e; };

  function exp() { const de = p; const e = opexp(); if (es("::")) { p++; const t = tipo(); return hecho({ k: "sig", e, tipo: t }, de); } return e; }
  // un patrón con ! delante (BangPatterns, que GHC2021 trae puesto): «!» pegado a lo que sigue, y detrás de un espacio, un paréntesis, un corchete o una coma
  function bang(j = 0) { const t = mira(j), s = T[p + j + 1], a = T[p + j - 1]; return t.k === "vop" && t.v === "!" && !!s && s.pos === t.posfin && (!a || a.posfin < t.pos || ["(", "[", ","].includes(a.v)); }
  function esOp() { const t = mira(); if (bang()) return null; if (t.k === "vop" || t.k === "cop") return t.v; if (t.v === "~" && t.k === "rop") return null; if (es("`")) return T[p + 1].v; return null; }
  function comeOp() { if (es("`")) { p++; const t = T[p++]; come("`"); return t.v; } return T[p++].v; }
  function opexp() {
    const de = p, xs = [], ops = [], des = [];
    for (;;) {
      des.push(p);
      if (es("-") && mira().k === "vop") { p++; xs.push({ neg: true }); ops.push("neg"); continue; }
      xs.push(exp10());
      const o = esOp(); if (o === null) break;
      // (e op) : sección por la izquierda
      const tras = es("`") ? 3 : 1; if (es(")", tras)) break;
      ops.push(comeOp());
    }
    if (!ops.length) return xs[0];
    // precedencias
    const tok = []; xs.forEach((x, i) => { if (x.neg) tok.push({ op: "neg" }); else { tok.push({ x }); if (ops[i] !== undefined) tok.push({ op: ops[i] }); } });
    let i = 0;
    const sube = min => {
      let a;
      if (tok[i].op === "neg") { i++; a = { k: "neg", e: sube(7) }; } else a = tok[i++].x;
      while (i < tok.length && tok[i].op) {
        const [n, l] = fijas[tok[i].op] || [9, "l"]; if (n < min) break;
        const op = tok[i++].op; const b = sube(l === "r" ? n : n + 1);
        a = { k: "op", op, x: a, y: b };
      }
      return a;
    };
    return hecho(sube(0), de);
  }
  function exp10() {
    const de = p;
    if (es("\\")) { p++; const ps = []; while (!es("->")) ps.push(aPatron(aexp())); p++; return hecho({ k: "lam", ps, e: exp() }, de); }
    if (es("let")) { p++; const ds = agrupa(bloque(decl)); come("in"); return hecho({ k: "let", ds, e: exp() }, de); }
    if (es("if")) { p++; const c = exp(); if (es(";")) p++; come("then"); const t = exp(); if (es(";")) p++; come("else"); return hecho({ k: "if", c, t, e: exp() }, de); }
    if (es("case")) { p++; const e = exp(); come("of"); const alts = bloque(() => { const pa = aPatron(opexp()); return { p: pa, ...rhs("->") }; }); return hecho({ k: "case", e, alts }, de); }
    if (es("do")) { p++; return hecho({ k: "do", st: bloque(sentencia) }, de); }
    const f = aexp(), args = [];
    while (empiezaAexp()) args.push(aexp());
    if ((es("\\") || es("do")) && args.length) args.push(exp10());
    return args.length ? hecho({ k: "app", f, a: args }, de) : f;
  }
  function sentencia() {
    const de = p;
    if (es("let")) { p++; const ds = agrupa(bloque(decl)); if (es("in")) { p++; return hecho({ s: "e", e: { k: "let", ds, e: exp() } }, de); } return hecho({ s: "let", ds }, de); }
    const e = exp();
    if (es("<-")) { p++; return hecho({ s: "<-", p: aPatron(e), e: exp() }, de); }
    return hecho({ s: "e", e }, de);
  }
  const empiezaAexp = () => { const t = mira(); return ["vid", "cid", "int", "frac", "char", "str"].includes(t.k) || es("(") || es("[") || es("_") || bang(); };
  function aexp() {
    const de = p, t = mira();
    if (bang()) { p++; return hecho({ k: "bang", e: aexp() }, de); }
    if (t.k === "vid") { p++; if (es("@") && T[p].pos === t.posfin) { p++; return hecho({ k: "como", n: t.v, e: aexp() }, de); } return hecho({ k: "var", n: t.v }, de); }
    if (t.k === "cid") { p++; return hecho({ k: "con", n: t.v }, de); }
    if (t.k === "int" || t.k === "frac" || t.k === "char" || t.k === "str") { p++; return hecho({ k: "lit", t: t.k, v: t.v }, de); }
    if (es("_")) { p++; return hecho({ k: "_" }, de); }
    if (es("(")) {
      p++;
      if (es(")")) { p++; return hecho({ k: "con", n: "()" }, de); }
      if (es(",")) { let n = 1; while (es(",")) { p++; n++; } come(")"); return hecho({ k: "con", n: "(" + ",".repeat(n - 1) + ")" }, de); }
      // (op) y (op e)
      const o = esOp();
      if (o !== null && !(o === "-" && !es(")", 1))) { const op = comeOp(); if (es(")")) { p++; return hecho({ k: op[0] === ":" ? "con" : "var", n: op }, de); } const e = exp(); come(")"); return hecho({ k: "secd", op, e }, de); }
      const e = exp();
      const o2 = esOp(); if (o2 !== null) { const op = comeOp(); come(")"); return hecho({ k: "seci", op, e }, de); }
      if (es(",")) { const xs = [e]; while (es(",")) { p++; xs.push(exp()); } come(")"); return hecho({ k: "tupla", xs }, de); }
      come(")"); return hecho({ k: "par", e }, de);
    }
    if (es("[")) {
      p++; if (es("]")) { p++; return hecho({ k: "con", n: "[]" }, de); }
      const xs = [exp()];
      if (es("|")) { p++; const qs = []; do { qs.push(sentencia()); } while (es(",") && ++p); come("]"); return hecho({ k: "comp", e: xs[0], qs }, de); }
      while (es(",")) { p++; xs.push(exp()); }
      if (es("..")) { p++; const hasta = es("]") ? null : exp(); come("]"); return hecho({ k: "rango", de_: xs[0], sig: xs[1] || null, hasta }, de); }
      come("]"); return hecho({ k: "lista", xs }, de);
    }
    falla("se esperaba una expresión");
  }
  function aPatron(e) {
    switch (e.k) {
      case "var": return { k: "var", n: e.n }; case "_": return { k: "_" }; case "par": return aPatron(e.e);
      case "lit": return { k: "lit", t: e.t, v: e.v }; case "neg": return { k: "lit", t: e.e.t, v: "-" + e.e.v };
      case "con": return { k: "con", n: e.n, ps: [] }; case "app": if (e.f.k === "con") return { k: "con", n: e.f.n, ps: e.a.map(aPatron) }; break;
      case "op": if (e.op[0] === ":") return { k: "con", n: e.op, ps: [aPatron(e.x), aPatron(e.y)] }; break;
      case "tupla": return { k: "con", n: "(" + ",".repeat(e.xs.length - 1) + ")", ps: e.xs.map(aPatron) };
      case "lista": return e.xs.reduceRight((r, x) => ({ k: "con", n: ":", ps: [aPatron(x), r] }), { k: "con", n: "[]", ps: [] });
      case "como": return { k: "como", n: e.n, p: aPatron(e.e) }; case "bang": return { k: "bang", p: aPatron(e.e) };
    }
    falla("eso no es un patrón");
  }
  function rhs(igual) {
    const out = { ramas: null, e: null, donde: [] };
    if (es("|")) { out.ramas = []; while (es("|")) { const b = p; p++; const gs = [exp()]; while (es(",")) { p++; gs.push(exp()); } const gtxt = txt.slice(T[b].pos, T[p - 1].posfin), glin = T[b].lin; come(igual); const d = p; const e = exp(); e.s0 = T[d]; e.s1 = T[p - 1]; out.ramas.push({ g: gs.reduce((a, b) => ({ k: "op", op: "&&", x: a, y: b })), e, txt: gtxt, lin: glin }); } }
    else { come(igual); const d = p; out.e = exp(); out.s0 = T[d]; out.s1 = T[p - 1]; }
    if (es("where")) { p++; out.donde = agrupa(bloque(decl)); }
    return out;
  }
  function tipo() { const ds = p; let n = 0; while (mira().k !== "fin") { if (es("(") || es("[")) n++; if (es(")") || es("]")) { if (!n) break; n--; } if (!n && (es(",") || es("=") || es("|") || es("<-") || es("then") || es("else") || es("of") || es("in"))) break; p++; } return txt.slice(T[ds].pos, T[p - 1].posfin); }
  function saltaLinea() { const n = ctx[ctx.length - 1]; p++; while (T[p] && !(T[p].bol && T[p].col <= n)) p++; }
  function decl() {
    const de = p, t = mira();
    if (es("infixl") || es("infixr") || es("infix")) { const l = { infixl: "l", infixr: "r", infix: "n" }[t.v]; p++; const n = +T[p++].v; do { fijas[comeOp()] = [n, l]; } while (es(",") && ++p); return { d: "nada" }; }
    if (es("data") || es("newtype")) return dataDecl();
    if (es("class") || es("instance")) return claseDecl(t.v);
    if (es("import") || es("type") || es("module")) { const v = t.v; saltaLinea(); return { d: "nada", que: v }; }
    // firma:  nombres :: tipo
    { let j = p; while (T[j] && (T[j].k === "vid" || T[j].v === "," || T[j].v === "(" || T[j].v === ")" || T[j].k === "vop") && !(T[j].bol && j !== p)) j++; if (T[j] && T[j].v === "::") { const ns = T.slice(p, j).filter(x => x.k === "vid" || x.k === "vop").map(x => x.v); p = j + 1; return { d: "firma", ns, tipo: tipo() }; } }
    const izq = opexp();
    let n = null, ps = [], pat = null;
    const cab = izq.k === "app" && izq.f.k === "par" && izq.f.e.k === "op" ? izq.f.e : izq;
    if (izq.k === "var") n = izq.n;
    else if (izq.k === "app" && izq.f.k === "var") { n = izq.f.n; ps = izq.a.map(aPatron); }
    else if (cab.k === "op" && cab.op[0] !== ":") { n = cab.op; ps = [aPatron(cab.x), aPatron(cab.y)].concat(cab !== izq ? izq.a.map(aPatron) : []); }
    else pat = aPatron(izq);
    const izqtxt = txt.slice(T[de].pos, T[p - 1].posfin);
    const r = rhs("=");
    const fin = T[p - 1];
    return { d: "ec", n, ps, pat, izq: izqtxt, ...r, lin: T[de].lin, linfin: fin.lin, texto: txt.slice(T[de].pos, fin.posfin) };
  }
  // class Medible a where …   ·   instance Medible Figura where …   (el contexto «Eq a =>» se salta)
  function claseDecl(que) {
    const de = p; p++;
    const cab = []; while (mira().k !== "fin" && !es("where")) cab.push(T[p++]);
    const f = cab.findIndex(x => x.v === "=>"), c = f >= 0 ? cab.slice(f + 1) : cab;
    const clase = c[0].v; let vari = null, tipo = null;
    if (que === "class") vari = c[1].v;
    else { const h = c[1].v === "(" ? c[2] : c[1]; tipo = h.v === "[" ? "[]" : h.v;
      // instance Functor ((,) a): el recipiente es la pareja
      if (h.v === "(" && c[3] && c[3].v === ",") { let n = 1; for (let j = 3; c[j] && c[j].v === ","; j++) n++; tipo = "(" + ",".repeat(n - 1) + ")"; } }
    let ds = [];
    if (es("where")) { p++; ds = agrupa(bloque(decl)); }
    return { d: que === "class" ? "clase" : "instancia", clase, vari, tipo, ds, lin: T[de].lin };
  }
  function dataDecl() {
    p++; const nombre = T[p++].v; while (!es("=") && mira().k !== "fin") p++;
    const cons = [];
    if (es("=")) do {
      p++;
      if (mira().k === "cid") {
        const n = T[p++].v; let ar = 0, campos = null;
        // el tipo de cada campo, como texto («Double», «[Int]»): sin GHCi, el evaluador lo lee de aquí (tiposPropios)
        const tipos = [], texto = (a, b) => T.slice(a, b).map(t => t.v).join(" ").replace(/([(\[]) /g, "$1").replace(/ ([)\],])/g, "$1");
        if (es("{")) { p++; campos = []; while (!es("}")) { const c = []; do { c.push(T[p++].v); } while (es(",") && ++p); come("::"); const a = p; let m = 0; while (!(m === 0 && (es(",") || es("}")))) { if (es("(") || es("[")) m++; if (es(")") || es("]")) m--; p++; } campos.push(...c); c.forEach(() => tipos.push(texto(a, p))); if (es(",")) p++; } p++; ar = campos.length; }
        else while (mira().k !== "fin" && !es("|") && !es("deriving")) { const a = p; if (es("(") || es("[")) { const ab = T[p].v, ce = ab === "(" ? ")" : "]"; let m = 0; do { if (es(ab)) m++; if (es(ce)) m--; p++; } while (m); } else { if (mira().v === "!") { p++; continue; } p++; } tipos.push(texto(a, p)); ar++; }
        cons.push({ n, ar, campos, tipos });
      }
    } while (es("|"));
    while (mira().k !== "fin") p++;
    return { d: "data", nombre, cons };
  }
  function agrupa(ds) {
    const out = []; const por = new Map();
    for (const d of ds) {
      if (d.d !== "ec") { if (d.d !== "nada") out.push(d); continue; }
      if (d.pat) { out.push(d); continue; }
      if (por.has(d.n)) por.get(d.n).ecs.push(d); else { const f = { d: "fun", n: d.n, ecs: [d] }; por.set(d.n, f); out.push(f); }
    }
    return out;
  }
  ctx.length = 0;
  if (es("module")) { while (!es("where")) p++; p++; }
  const ds = agrupa(bloque(decl));
  if (T[p]) falla("no sé seguir leyendo aquí");
  return { ds, fijas };
}

// los métodos por defecto de las clases de la biblioteca (solo se usan con un tipo que tiene instancia)
const DEFECTOS = `
x /= y = not (x == y)
x < y = compare x y == LT
x <= y = compare x y /= GT
x > y = compare x y == GT
x >= y = compare x y /= LT
sum t = foldr (+) 0 t
product t = foldr (*) 1 t
length t = foldr (\\_ n -> 1 + n) 0 t
elem x t = foldr (\\y r -> x == y || r) False t
toList t = foldr (:) [] t
`;
// ───────────────────────────── la biblioteca, en Haskell ─────────────────────────────
// Como la cuenta el informe de Haskell 2010. Lo que GHC hace de otra manera por dentro da lo mismo.
const BIBLIOTECA = `
id x = x
const x _ = x
flip f x y = f y x
f $ x = f x
(f . g) x = f (g x)
True && x = x
False && _ = False
True || _ = True
False || x = x
not True = False
not False = True
fst (x, _) = x
snd (_, y) = y
map _ [] = []
map f (x:xs) = f x : map f xs
filter _ [] = []
filter p (x:xs)
  | p x = x : filter p xs
  | otherwise = filter p xs
[] ++ ys = ys
(x:xs) ++ ys = x : (xs ++ ys)
head (x:_) = x
tail (_:xs) = xs
null [] = True
null (_:_) = False
take n xs | n <= 0 = []
take _ [] = []
take n (x:xs) = x : take (n - 1) xs
drop n xs | n <= 0 = xs
drop _ [] = []
drop n (_:xs) = drop (n - 1) xs
takeWhile _ [] = []
takeWhile p (x:xs)
  | p x = x : takeWhile p xs
  | otherwise = []
dropWhile _ [] = []
dropWhile p (x:xs)
  | p x = dropWhile p xs
  | otherwise = x : xs
words s = words' (dropWhile isSpace s)
words' [] = []
words' t = takeWhile (not . isSpace) t : words (dropWhile (not . isSpace) t)
(x:_) !! 0 = x
(_:xs) !! n = xs !! (n - 1)
length [] = 0
length (_:xs) = 1 + length xs
sum [] = 0
sum (x:xs) = x + sum xs
product [] = 1
product (x:xs) = x * product xs
foldr _ z [] = z
foldr f z (x:xs) = f x (foldr f z xs)
foldl _ z [] = z
foldl f z (x:xs) = foldl f (f z x) xs
foldl' _ z [] = z
foldl' f z (x:xs) = let z' = f z x in seq z' (foldl' f z' xs)
zip (x:xs) (y:ys) = (x, y) : zip xs ys
zip _ _ = []
zipWith f (x:xs) (y:ys) = f x y : zipWith f xs ys
zipWith _ _ _ = []
concat [] = []
concat (xs:xss) = xs ++ concat xss
concatMap f xs = concat (map f xs)
reverse xs = rev' xs []
rev' [] a = a
rev' (x:xs) a = rev' xs (x : a)
replicate n x | n <= 0 = []
replicate n x = x : replicate (n - 1) x
repeat x = x : repeat x
iterate f x = x : iterate f (f x)
pi = 3.141592653589793
lookup _ [] = Nothing
lookup k ((x, y):xys)
  | k == x = Just y
  | otherwise = lookup k xys
maybe n _ Nothing = n
maybe _ f (Just x) = f x
fromMaybe d Nothing = d
fromMaybe _ (Just x) = x
either f _ (Left x) = f x
either _ g (Right y) = g y
even n = n \`mod\` 2 == 0
odd n = n \`mod\` 2 /= 0
and [] = True
and (x:xs) = x && and xs
or [] = False
or (x:xs) = x || or xs
mapM_ _ [] = return ()
mapM_ f (x:xs) = do
  f x
  mapM_ f xs
forM_ xs f = mapM_ f xs
all p xs = and (map p xs)
any p xs = or (map p xs)
elem _ [] = False
elem x (y:ys) = x == y || elem x ys
maximum [x] = x
maximum (x:xs) = max x (maximum xs)
minimum [x] = x
minimum (x:xs) = min x (minimum xs)
instance Functor [] where
  fmap f xs = map f xs
instance Functor Maybe where
  fmap _ Nothing = Nothing
  fmap f (Just x) = Just (f x)
instance Functor (Either e) where
  fmap _ (Left e) = Left e
  fmap f (Right x) = Right (f x)
instance Functor ((,) a) where
  fmap f (x, y) = (x, f y)
instance Functor IO where
  fmap f a = do
    x <- a
    return (f x)
f <$> x = fmap f x
instance Applicative [] where
  pure x = [x]
  fs <*> xs = concatMap (\\f -> map f xs) fs
instance Applicative Maybe where
  pure x = Just x
  Just f <*> m = fmap f m
  Nothing <*> _ = Nothing
instance Applicative (Either e) where
  pure x = Right x
  Left e <*> _ = Left e
  Right f <*> r = fmap f r
instance Applicative IO where
  af <*> ax = do
    f <- af
    x <- ax
    return (f x)
instance Monad Maybe where
  return x = Just x
  Nothing >>= _ = Nothing
  Just x >>= f = f x
instance Monad (Either e) where
  return x = Right x
  Left e >>= _ = Left e
  Right x >>= f = f x
instance Monad [] where
  return x = [x]
  xs >>= f = concatMap f xs
instance Monad IO where
  a >>= f = do
    x <- a
    f x
m >> k = m >>= \\_ -> k
join mm = mm >>= id
`;

// ───────────────────────────── el grafo ─────────────────────────────
class FalloHaskell extends Error {}
const d = n => { while (n.t === "ind") n = n.to; return n; };
// ty: "Int" (64 bits, da la vuelta), "int" (Integer, sin tope; también lo que aún no se sabe) o "dbl" (Double)
const num = (v, ty) => (typeof v !== "bigint" ? { t: "num", v, ty: "dbl" } : ty === "Int" ? { t: "num", v: BigInt.asIntN(64, v), ty } : { t: "num", v, ty: "int" });
// el número n, con el tipo que dice GHC («Double», o el final de «Int -> Double»); redondea: cómo pasar un decimal a entero
const conTipo = (n, tipo, redondea = Math.trunc) => { const q = (/([A-Z]\w*)$/.exec(tipo || "") || [])[1]; if (q === "Double") return num(N(n)); const v = n.ty === "dbl" ? BigInt(redondea(n.v)) : n.v; return num(v, q === "Int" ? "Int" : q === "Integer" ? "int" : n.ty); };
const alPar = x => { const f = Math.floor(x), r = x - f; return r < 0.5 ? f : r > 0.5 ? f + 1 : f % 2 ? f + 1 : f; };
const con = (n, a = []) => ({ t: "con", n, a });
const vacio = () => ({ t: "con", n: "[]", a: [], tx: true });      // el final de un texto: se escribe ""
const bool = b => con(b ? "True" : "False");
const N = x => (x.ty === "dbl" ? x.v : Number(x.v));
const mezcla = (a, b) => (a.ty === "Int" || b.ty === "Int" ? "Int" : "int");
const modulo = (a, b) => { const r = a % b; return r !== 0n && (r < 0n) !== (b < 0n) ? r + b : r; };
const divide = (a, b) => (a - modulo(a, b)) / b;
const entero = f => (a, b) => { if (b.v === 0n) throw new FalloHaskell("divide by zero"); return num(f(a.v, b.v), mezcla(a, b)); };
const aritm = (fi, fd) => (a, b) => (a.ty !== "dbl" && b.ty !== "dbl" ? num(fi(a.v, b.v), mezcla(a, b)) : num(fd(N(a), N(b))));
const clave = x => (x.t === "num" ? x.v : x.t === "chr" ? x.v.codePointAt(0) : null);
const compara = f => ({ ar: 2, hondo: true, f: (a, b) => bool(f(orden(a, b))) });
function orden(a, b) {   // −1, 0 o 1, con los dos ya calculados del todo
  a = d(a); b = d(b);
  if (a.t === "num" || a.t === "chr") { const x = clave(a), y = clave(b); return x < y ? -1 : x > y ? 1 : 0; }
  a = comoCon(a); b = comoCon(b);
  if (a.n !== b.n) { const ia = ORDEN.get(a.n) ?? 0, ib = ORDEN.get(b.n) ?? 0; return ia < ib ? -1 : 1; }
  for (let i = 0; i < a.a.length; i++) { const o = orden(a.a[i], b.a[i]); if (o) return o; }
  return 0;
}
let ORDEN = new Map();
// un texto es una lista de letras: se abre por la primera cuando alguien la mira
const comoCon = n => { if (n.t !== "str") return n; const c = [...n.v]; return c.length ? con(":", [{ t: "chr", v: c[0] }, c.length > 1 ? { t: "str", v: c.slice(1).join("") } : vacio()]) : vacio(); };
const PRIM = {
  "+": { ar: 2, f: aritm((a, b) => a + b, (a, b) => a + b) }, "-": { ar: 2, f: aritm((a, b) => a - b, (a, b) => a - b) }, "*": { ar: 2, f: aritm((a, b) => a * b, (a, b) => a * b) },
  "/": { ar: 2, f: (a, b) => num(N(a) / N(b)) }, "**": { ar: 2, f: (a, b) => num(N(a) ** N(b)) }, "^": { ar: 2, f: (a, b) => (a.ty !== "dbl" ? num(a.v ** b.v, a.ty) : num(a.v ** N(b))) },
  div: { ar: 2, f: entero(divide) }, mod: { ar: 2, f: entero(modulo) }, quot: { ar: 2, f: entero((a, b) => a / b) }, rem: { ar: 2, f: entero((a, b) => a % b) },
  negate: { ar: 1, f: a => num(-a.v, a.ty) }, abs: { ar: 1, f: a => num(a.v < 0 ? -a.v : a.v, a.ty) }, signum: { ar: 1, f: a => num(a.ty !== "dbl" ? BigInt(Math.sign(Number(a.v))) : Math.sign(a.v), a.ty) },
  max: { ar: 2, f: (a, b) => (orden(a, b) > 0 ? a : b) }, min: { ar: 2, f: (a, b) => (orden(a, b) > 0 ? b : a) },
  sqrt: { ar: 1, f: a => num(Math.sqrt(N(a))) }, fromIntegral: { ar: 1, f: (a, t) => conTipo(a, t) }, toInteger: { ar: 1, f: a => num(a.v) }, truncate: { ar: 1, f: (a, t) => conTipo(a, t, Math.trunc) }, floor: { ar: 1, f: (a, t) => conTipo(a, t, Math.floor) }, ceiling: { ar: 1, f: (a, t) => conTipo(a, t, Math.ceil) }, round: { ar: 1, f: (a, t) => conTipo(a, t, alPar) },
  maxBound: { ar: 0, f: t => { if (t !== "Int") throw new Error("maxBound de " + t); return num(2n ** 63n - 1n, "Int"); } }, minBound: { ar: 0, f: t => { if (t !== "Int") throw new Error("minBound de " + t); return num(-(2n ** 63n), "Int"); } },
  succ: { ar: 1, f: a => (a.t === "chr" ? { t: "chr", v: String.fromCodePoint(a.v.codePointAt(0) + 1) } : num(a.ty !== "dbl" ? a.v + 1n : a.v + 1, a.ty)) },
  // Data.Char: letras sueltas
  toUpper: { ar: 1, f: a => ({ t: "chr", v: a.v.toUpperCase().length === 1 ? a.v.toUpperCase() : a.v }) }, toLower: { ar: 1, f: a => ({ t: "chr", v: a.v.toLowerCase().length === 1 ? a.v.toLowerCase() : a.v }) },
  isUpper: { ar: 1, f: a => bool(/\p{Lu}/u.test(a.v)) }, isLower: { ar: 1, f: a => bool(/\p{Ll}/u.test(a.v)) }, isDigit: { ar: 1, f: a => bool(/[0-9]/.test(a.v)) }, isSpace: { ar: 1, f: a => bool(/\s/.test(a.v)) }, isAlpha: { ar: 1, f: a => bool(/\p{L}/u.test(a.v)) },
  ord: { ar: 1, f: a => num(BigInt(a.v.codePointAt(0)), "Int") }, chr: { ar: 1, f: a => ({ t: "chr", v: String.fromCodePoint(Number(a.v)) }) },
  // seq: obliga a calcular el primero (y nada más), y lo que vale es el segundo
  seq: { ar: 2, solo: 1, f: (a, b) => b },
  "==": compara(o => o === 0), "/=": compara(o => o !== 0), "<": compara(o => o < 0), "<=": compara(o => o <= 0), ">": compara(o => o > 0), ">=": compara(o => o >= 0),
  // (con {"deUnaVez":true}, length cuenta de un golpe, para no enseñar la recursión antes de tiempo)
  length: { ar: 1, hondo: true, f: a => num(BigInt(deLista(a).length), "Int") },
  show: { ar: 1, hondo: true, f: a => texto(muestra(a)) },
  error: { ar: 1, hondo: true, f: a => { throw new FalloHaskell(deTexto(a)); } },
  // [a ..] y [a .. b]: cada casilla se fabrica cuando alguien la pide
  enumFrom: { ar: 1, f: a => con(":", [a, { t: "app", f: { t: "fn", n: "enumFrom" }, a: [mas1(a)] }]) },
  enumFromTo: { ar: 2, f: (a, b) => (orden(a, b) > 0 ? con("[]") : con(":", [a, { t: "app", f: { t: "fn", n: "enumFromTo" }, a: [mas1(a), b] }])) },
};
// ── Data.Map y Data.Set: valores primitivos (un vector ordenado por clave), como los escribe GHC: fromList [...]
// No se enseña el árbol de dentro, que es de la biblioteca containers y no del programa.
const mapa = (set, es) => ({ t: "mapa", set, es });
const sitio = (m, k) => { let lo = 0, hi = m.es.length - 1; while (lo <= hi) { const mid = (lo + hi) >> 1, o = orden(k, m.es[mid][0]); if (!o) return mid; if (o < 0) hi = mid - 1; else lo = mid + 1; } return -(lo + 1); };
const conPar = (m, k, v, junta) => { const es = m.es.slice(), i = sitio(m, k); if (i >= 0) es[i] = [k, junta ? junta(es[i][1]) : v]; else es.splice(-(i + 1), 0, [k, v]); return mapa(m.set, es); };
const sinPar = (m, k) => { const i = sitio(m, k); if (i < 0) return m; const es = m.es.slice(); es.splice(i, 1); return mapa(m.set, es); };
const desdeLista = (set, xs) => xs.reduce((m, x) => (set ? conPar(m, x, null) : conPar(m, d(x).a[0], d(x).a[1])), mapa(set, []));
const listaDe = xs => xs.reduceRight((r, x) => con(":", [x, r]), con("[]"));
const llama = (f, a) => ({ t: "app", f, a });
const MAPA = {
  "Map.empty": { ar: 0, f: () => mapa(false, []) }, "Set.empty": { ar: 0, f: () => mapa(true, []) },
  "Map.fromList": { ar: 1, modo: ["pares"], f: xs => desdeLista(false, deLista(xs)) }, "Set.fromList": { ar: 1, modo: ["todo"], f: xs => desdeLista(true, deLista(xs)) },
  "Map.singleton": { ar: 2, modo: ["todo", "nada"], f: (k, v) => mapa(false, [[k, v]]) }, "Set.singleton": { ar: 1, modo: ["todo"], f: k => mapa(true, [[k, null]]) },
  "Map.toList": { ar: 1, f: m => listaDe(m.es.map(([k, v]) => con("(,)", [k, v]))) }, "Set.toList": { ar: 1, f: m => listaDe(m.es.map(([k]) => k)) },
  "Map.keys": { ar: 1, f: m => listaDe(m.es.map(([k]) => k)) }, "Map.elems": { ar: 1, f: m => listaDe(m.es.map(([, v]) => v)) },
  "Map.insert": { ar: 3, modo: ["todo", "nada", "whnf"], f: (k, v, m) => conPar(m, k, v) }, "Set.insert": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => conPar(m, k, null) },
  "Map.insertWith": { ar: 4, modo: ["nada", "todo", "nada", "whnf"], f: (f, k, v, m) => conPar(m, k, v, viejo => llama(f, [v, viejo])) },
  "Map.adjust": { ar: 3, modo: ["nada", "todo", "whnf"], f: (f, k, m) => (sitio(m, k) < 0 ? m : conPar(m, k, null, viejo => llama(f, [viejo]))) },
  "Map.delete": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => sinPar(m, k) }, "Set.delete": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => sinPar(m, k) },
  "Map.lookup": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => { const i = sitio(m, k); return i < 0 ? con("Nothing") : con("Just", [m.es[i][1]]); } },
  "Map.findWithDefault": { ar: 3, modo: ["nada", "todo", "whnf"], f: (z, k, m) => { const i = sitio(m, k); return i < 0 ? z : m.es[i][1]; } },
  "Map.member": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => bool(sitio(m, k) >= 0) }, "Set.member": { ar: 2, modo: ["todo", "whnf"], f: (k, m) => bool(sitio(m, k) >= 0) },
  "Map.size": { ar: 1, f: m => num(BigInt(m.es.length), "Int") }, "Set.size": { ar: 1, f: m => num(BigInt(m.es.length), "Int") },
  "Map.map": { ar: 2, modo: ["nada", "whnf"], f: (f, m) => mapa(false, m.es.map(([k, v]) => [k, llama(f, [v])])) },
  "Map.union": { ar: 2, f: (a, b) => b.es.reduce((m, [k, v]) => (sitio(m, k) >= 0 ? m : conPar(m, k, v)), a) },
  "Set.union": { ar: 2, f: (a, b) => b.es.reduce((m, [k]) => conPar(m, k, null), a) },
  "Set.intersection": { ar: 2, f: (a, b) => mapa(true, a.es.filter(([k]) => sitio(b, k) >= 0)) },
  "Set.difference": { ar: 2, f: (a, b) => mapa(true, a.es.filter(([k]) => sitio(b, k) < 0)) },
};
Object.assign(PRIM, MAPA);
const mas1 = a => (a.t === "chr" ? { t: "chr", v: String.fromCodePoint(a.v.codePointAt(0) + 1) } : num(a.ty !== "dbl" ? a.v + 1n : a.v + 1, a.ty));
const ACCIONES = { putStrLn: 1, putStr: 1, print: 1, return: 1, pure: 1, getLine: 0 };
const texto = s => (s === "" ? vacio() : { t: "str", v: s });
const esTupla = n => /^\(,+\)$/.test(n);

// lo que show escribe
export function muestraNum(x) {
  if (x.ty !== "dbl") return String(x.v);
  const v = x.v; if (!isFinite(v)) return isNaN(v) ? "NaN" : v < 0 ? "-Infinity" : "Infinity";
  const a = Math.abs(v); if (a === 0) return Object.is(v, -0) ? "-0.0" : "0.0";
  if (a >= 0.1 && a < 1e7) { const s = String(v); return s.includes(".") ? s : s + ".0"; }
  let [m, e] = v.toExponential().split("e"); if (!m.includes(".")) m += ".0"; return m + "e" + (+e);
}
const letra = (c, com) => { const p = c.codePointAt(0); return c === com ? "\\" + c : c === "\\" ? "\\\\" : c === "\n" ? "\\n" : c === "\t" ? "\\t" : p > 126 || p < 32 ? "\\" + p : c; };
const citado = s => { let o = ""; for (const c of s) { const x = letra(c, '"'); if (/\\\d+$/.test(o) && /^\d/.test(x)) o += "\\&"; o += x; } return '"' + o + '"'; };
export function muestra(n, prec = 0) {
  n = d(n);
  if (n.t === "num") { const s = muestraNum(n); return s[0] === "-" && prec > 6 ? "(" + s + ")" : s; }
  if (n.t === "chr") return "'" + letra(n.v, "'") + "'";
  if (n.t === "str") return citado(n.v);
  if (n.t === "mapa" && n.set && n.es.length && n.es.every(([k]) => d(k).t === "chr")) { const s = "fromList " + citado(n.es.map(([k]) => d(k).v).join("")); return prec > 10 ? "(" + s + ")" : s; }
  if (n.t === "mapa") { const s = "fromList [" + n.es.map(([k, v]) => (n.set ? muestra(k) : "(" + muestra(k) + "," + muestra(v) + ")")).join(",") + "]"; return prec > 10 ? "(" + s + ")" : s; }
  if (n.t !== "con") throw new FalloHaskell("no se puede enseñar una función");
  if (n.n === "[]") return n.tx ? '""' : "[]";
  if (n.n === ":") { const xs = deLista(n); return d(xs[0]).t === "chr" ? citado(xs.map(x => d(x).v).join("")) : "[" + xs.map(x => muestra(x)).join(",") + "]"; }
  if (esTupla(n.n)) return "(" + n.a.map(x => muestra(x)).join(",") + ")";
  if (!n.a.length) return n.n;
  const s = n.n + n.a.map(x => " " + muestra(x, 11)).join(""); return prec > 10 ? "(" + s + ")" : s;
}
const deLista = n => { const xs = []; for (n = d(n); ; n = d(n.a[1])) { if (n.t === "str") { xs.push(...[...n.v].map(v => ({ t: "chr", v }))); break; } if (n.n === "[]") break; xs.push(n.a[0]); } return xs; };
const deTexto = n => deLista(n).map(x => d(x).v).join("");

// ───────────────────────────── el evaluador ─────────────────────────────
export function evalua(fuente, opciones = {}) {
  const limite = opciones.limite || 400;
  opciones.acentos ??= /`/.test(fuente);       // si el programa escribe 7 `div` 2, la pizarra también
  const { ds: lib, fijas } = sintaxis(BIBLIOTECA);
  // los do de la biblioteca (el fmap de IO, mapM_…): sus <- no son nombres del programa
  (function marcaLib(x) { if (!x || typeof x !== "object") return; if (x.k === "do") x.deLib = true; for (const [k, y] of Object.entries(x)) if (k !== "s0" && k !== "s1") marcaLib(y); })(lib);
  const { ds } = sintaxis(fuente, fijas);
  // los tipos que ha deducido GHC (trazar.py se los pregunta a GHCi): hacen falta en los números y en lo que los fabrica
  const tipos = opciones.tipos || {};
  (function anotaTipos(x) {
    if (!x || typeof x !== "object") return;
    if (["lit", "var", "do"].includes(x.k) && x.s0) x.tipo = tipos[[x.s0.lin, x.s0.col, x.s1.lin, x.s1.fin].join()];
    for (const [k, y] of Object.entries(x)) if (k !== "s0" && k !== "s1") anotaTipos(y);
  })(ds);
  const G = new Map(), CONS = new Map([["True", 0], ["False", 0], ["[]", 0], [":", 2], ["()", 0], ["Nothing", 0], ["Just", 1], ["Left", 1], ["Right", 1], ["LT", 0], ["EQ", 0], ["GT", 0]]);
  ORDEN = new Map([["False", 0], ["True", 1], ["[]", 0], [":", 1], ["Nothing", 0], ["Just", 1], ["Left", 0], ["Right", 1], ["LT", 0], ["EQ", 1], ["GT", 2]]);
  const aridadCon = n => (esTupla(n) ? n.length - 1 : CONS.get(n));
  const registra = (xs, mia) => xs.forEach(x => {
    if (x.d === "data") x.cons.forEach((c, i) => { CONS.set(c.n, c.ar); ORDEN.set(c.n, i); });
    if (x.d === "fun") G.set(x.n, { n: x.n, ecs: x.ecs, ar: x.ecs[0].ps.length, mia, env: null });
    if (x.d === "ec" && x.pat) throw new Error("línea " + x.lin + ": el evaluador aún no sabe de patrones a la izquierda de un =");
  });
  registra(lib, false); registra(ds, true);
  // ── clases de tipos: cada método despacha según el tipo del dato que mira (en tiempo de ejecución)
  const DUENO = new Map([["True", "Bool"], ["False", "Bool"], ["[]", "[]"], [":", "[]"], ["Nothing", "Maybe"], ["Just", "Maybe"], ["Left", "Either"], ["Right", "Either"], ["LT", "Ordering"], ["EQ", "Ordering"], ["GT", "Ordering"], ["()", "()"]]);
  ds.forEach(x => { if (x.d === "data") x.cons.forEach(c => DUENO.set(c.n, x.nombre)); });
  // una acción (getLine, putStrLn "…", un do) es de tipo IO
  const esAccion = x => x.t === "do" || (x.t === "fn" && !!x.acc && ACCIONES[x.n] === 0) || (x.t === "app" && !!d(x.f).acc && x.a.length === ACCIONES[d(x.f).n]);
  const claveTipo = x => (x.t === "num" ? { Int: "Int", int: "Integer", dbl: "Double" }[x.ty] : x.t === "chr" ? "Char" : x.t === "str" ? "[]" : x.t === "con" ? (esTupla(x.n) ? x.n : DUENO.get(x.n)) : esAccion(x) ? "IO" : "->");
  const INSTS = new Map();                // clase → tipos que tienen instancia
  const RET = new Map();                  // «return Maybe» → la ecuación return x = Just x de la instancia
  const partesTipo = t => { const s = t.includes("=>") ? t.slice(t.indexOf("=>") + 2) : t, out = []; let n = 0, a = ""; for (let i = 0; i < s.length; i++) { const c = s[i]; if ("([".includes(c)) n++; if (")]".includes(c)) n--; if (!n && s.startsWith("->", i)) { out.push(a.trim()); a = ""; i++; continue; } a += c; } out.push(a.trim()); return out; };
  // la cabeza de un tipo: «Maybe String» → Maybe, «[Int]» → [], «(Int, Char)» → (,)
  const cabeza = t => { t = (t || "").trim(); while (/^\(.*\)$/.test(t) && !/,/.test(t.slice(1, -1).replace(/\([^()]*\)|\[[^\[\]]*\]/g, ""))) t = t.slice(1, -1).trim(); return t[0] === "[" ? "[]" : t[0] === "(" ? "(,)" : t.split(/\s+/)[0]; };
  // ── sin GHCi (el laboratorio, en el navegador): los tipos que se pueden leer del propio programa, de sus firmas
  // y de los campos de sus data. Basta con lo que el evaluador necesita: el tipo de los números (Int, Integer o
  // Double), el de maxBound y minBound, y de qué mónada es un do o un return. Lo que no se sabe se deja sin tipo.
  if (!opciones.tipos) (function tiposPropios() {
    const FIRMAS = new Map(), CAMPOS = new Map(), DATO = new Map();
    const lee = xs => xs.forEach(x => {
      if (x.d === "firma") x.ns.forEach(n => FIRMAS.set(n, x.tipo.replace(/\s+/g, " ").trim()));
      if (x.d === "data") x.cons.forEach(c => { if (c.tipos) CAMPOS.set(c.n, c.tipos); DATO.set(c.n, x.nombre); });
    });
    lee(ds);
    // quita los paréntesis de fuera, pero no los de una tupla: «(Int)» → «Int», «(Int, Int)» se queda
    const sinPar = t => { t = (t || "").trim(); while (/^\(.*\)$/.test(t) && cierra(t) === t.length - 1 && !comaFuera(t.slice(1, -1))) t = t.slice(1, -1).trim(); return t; };
    const comaFuera = t => { let m = 0; for (const c of t) { if ("([".includes(c)) m++; if (")]".includes(c)) m--; if (c === "," && !m) return true; } return false; };
    const cierra = t => { let m = 0; for (let i = 0; i < t.length; i++) { if ("([".includes(t[i])) m++; if (")]".includes(t[i])) m--; if (!m) return i; } return -1; };
    const partes = t => (t ? partesTipo(t).map(sinPar) : []);
    const NUMERICO = /^(Int|Integer|Double|Float)$/;
    // lo de dentro de una mónada: «Maybe (String, String)» → «(String, String)», «Either String Int» → «Int»
    const dentro = t => { t = sinPar(t); if (/^\[.*\]$/.test(t)) return t.slice(1, -1); const ps = []; let a = "", m = 0; for (const c of t) { if ("([".includes(c)) m++; if (")]".includes(c)) m--; if (c === " " && !m) { if (a) ps.push(a); a = ""; } else a += c; } if (a) ps.push(a); return ps.length > 1 ? sinPar(ps.at(-1)) : null; };
    const elementos = t => { t = sinPar(t); return t === "String" ? "Char" : /^\[.*\]$/.test(t) ? t.slice(1, -1) : null; };
    const deTupla = (t, n) => { t = sinPar(t); if (!/^\(.*\)$/.test("(" + t + ")") || t[0] !== "(") return []; const out = []; let a = "", m = 0; for (const c of t.slice(1, -1)) { if ("([".includes(c)) m++; if (")]".includes(c)) m--; if (c === "," && !m) { out.push(sinPar(a)); a = ""; } else a += c; } out.push(sinPar(a)); return out.length === n ? out : []; };
    const CONVIERTE = new Set(["fromIntegral", "truncate", "floor", "ceiling", "round"]);
    const PLIEGA = { foldr: gs => [gs[1], "[" + gs[0] + "]"], foldl: gs => [gs[0], "[" + gs[1] + "]"], "foldl'": gs => [gs[0], "[" + gs[1] + "]"], map: gs => [null, "[" + gs[0] + "]"] };
    const ARIT = new Set(["+", "-", "*", "/", "^", "`div`", "`mod`", "div", "mod", "max", "min"]), COMPARA = new Set(["==", "/=", "<", "<=", ">", ">="]);
    const busca = (env, n) => { for (let s = env; s; s = s.mas) if (s.v.has(n)) return s.v.get(n); return FIRMAS.get(n) || null; };
    const nuevo = env => ({ v: new Map(), mas: env });
    function patron(pt, t, env) {
      if (!pt) return;
      if (pt.k === "var") env.v.set(pt.n, t || null);
      else if (pt.k === "como") { env.v.set(pt.n, t || null); patron(pt.p, t, env); }
      else if (pt.k === "bang") patron(pt.p, t, env);
      else if (pt.k === "con") {
        const cs = CAMPOS.get(pt.n), tu = esTupla(pt.n) ? deTupla(t, pt.ps.length) : [];
        pt.ps.forEach((q, i) => patron(q, cs ? cs[i] : pt.n === ":" ? (i ? t : elementos(t)) : tu[i], env));
      }
    }
    function sintetiza(e, env) {
      if (!e) return null;
      switch (e.k) {
        case "par": return sintetiza(e.e, env);
        case "sig": comprueba(e.e, e.tipo, env); return e.tipo;
        case "lit": return e.t === "frac" ? "Double" : e.t === "char" ? "Char" : e.t === "str" ? "String" : null;
        case "var": return busca(env, e.n);
        case "con": return ["True", "False"].includes(e.n) ? "Bool" : DATO.get(e.n) && !CAMPOS.get(e.n).length ? DATO.get(e.n) : null;
        case "neg": return sintetiza(e.e, env);
        case "op": {
          if (ARIT.has(e.op) || COMPARA.has(e.op)) { const t = sintetiza(e.x, env) || sintetiza(e.y, env); comprueba(e.x, t, env); comprueba(e.y, t, env); return COMPARA.has(e.op) ? "Bool" : t; }
          if (e.op === "$") return aplica_({ k: "app", f: e.x, a: [e.y] }, null, env);
          comprueba(e.x, null, env); comprueba(e.y, null, env); return null;
        }
        case "app": return aplica_(e, null, env);
        default: comprueba(e, null, env); return null;
      }
    }
    // f a b … : si f tiene firma (o es un constructor con campos), cada argumento con su tipo
    function aplica_(e, t, env) {
      let f = e.f; while (f.k === "par") f = f.e;
      if (f.k === "var" && (f.n === "return" || f.n === "pure") && e.a.length === 1) {
        if (t) { f.tipo = "a -> " + t; comprueba(e.a[0], dentro(t), env); } else comprueba(e.a[0], null, env);
        return t;
      }
      // las funciones de la biblioteca cuyo resultado depende del tipo que se espera (fromIntegral, round…)
      if (f.k === "var" && t && CONVIERTE.has(f.n) && !busca(env, f.n)) f.tipo = "a -> " + t;
      // foldr, foldl, foldl' y map con una función que tiene firma: el valor de partida y la lista, del tipo que ella dice
      if (f.k === "var" && PLIEGA[f.n] && !busca(env, f.n)) { let g = e.a[0]; while (g && g.k === "par") g = g.e; const gs = g && g.k === "var" ? partes(busca(env, g.n)) : [];
        if (gs.length === (f.n === "map" ? 2 : 3)) { const [z, xs] = PLIEGA[f.n](gs); e.a.forEach((x, i) => comprueba(x, i === 1 && z ? z : i === 2 || (f.n === "map" && i === 1) ? xs : null, env)); return f.n === "map" ? "[" + gs[1] + "]" : z; } }
      const ft = f.k === "var" ? busca(env, f.n) : null, ps = f.k === "con" && CAMPOS.get(f.n) ? [...CAMPOS.get(f.n), DATO.get(f.n)] : partes(ft);
      if (f.k !== "con" && f.k !== "var") sintetiza(f, env);
      e.a.forEach((x, i) => comprueba(x, i < ps.length - 1 ? ps[i] : null, env));
      return ps.length > e.a.length ? ps.slice(e.a.length).join(" -> ") : null;
    }
    function comprueba(e, t, env) {
      if (!e) return;
      t = t && !/^[a-z]/.test(sinPar(t)) ? sinPar(t) : null;      // una variable de tipo (a, b…) no dice nada
      switch (e.k) {
        case "par": return comprueba(e.e, t, env);
        case "sig": return comprueba(e.e, e.tipo, env);
        case "lit": if (e.t === "int" && t && NUMERICO.test(t)) e.tipo = t; return;
        case "var": if ((e.n === "maxBound" || e.n === "minBound") && t) e.tipo = t; return;
        case "neg": return comprueba(e.e, t, env);
        case "app": aplica_(e, t, env); return;
        case "op":
          if (ARIT.has(e.op)) { const u = (t && NUMERICO.test(t) ? t : null) || sintetiza(e.x, env) || sintetiza(e.y, env); comprueba(e.x, u, env); comprueba(e.y, u, env); return; }
          if (e.op === ":") { comprueba(e.x, t && elementos(t), env); comprueba(e.y, t, env); return; }
          if (e.op === "$") { aplica_({ k: "app", f: e.x, a: [e.y] }, t, env); return; }
          sintetiza(e, env); return;
        case "if": comprueba(e.c, "Bool", env); comprueba(e.t, t, env); comprueba(e.e, t, env); return;
        case "case": { const u = sintetiza(e.e, env); e.alts.forEach(a => { const en = nuevo(env); patron(a.p, u, en); cuerpo(a, t, en); }); return; }
        case "let": { const en = nuevo(env); decls(e.ds, en); comprueba(e.e, t, en); return; }
        case "lam": { const en = nuevo(env), ps = partes(t); e.ps.forEach((q, i) => patron(q, ps.length > e.ps.length ? ps[i] : null, en)); comprueba(e.e, ps.length > e.ps.length ? ps.slice(e.ps.length).join(" -> ") : null, en); return; }
        case "do": {
          const m = t && cabeza(t) !== "IO" ? t : null;
          if (m) e.tipo = m;
          const en = nuevo(env);
          e.st.forEach((st, i) => {
            if (st.s === "let") decls(st.ds, en);
            else if (st.s === "<-") { comprueba(st.e, null, en); patron(st.p, null, en); }
            else comprueba(st.e, i === e.st.length - 1 ? t : null, en);
          });
          return;
        }
        case "lista": { const u = t && elementos(t); e.xs.forEach(x => comprueba(x, u, env)); return; }
        case "tupla": { const us = deTupla(t, e.xs.length); e.xs.forEach((x, i) => comprueba(x, us[i] || null, env)); return; }
        case "rango": { const u = t && elementos(t); [e.de_, e.sig, e.hasta].forEach(x => comprueba(x, u, env)); return; }
        case "seci": case "secd": return comprueba(e.e, null, env);
        default: sintetiza(e, env);
      }
    }
    // el lado derecho de una ecuación o de un case: con guardas o sin ellas, y su where
    function cuerpo(r, t, env) {
      if (r.donde && r.donde.length) decls(r.donde, env);
      if (r.ramas) r.ramas.forEach(x => { comprueba(x.g, "Bool", env); comprueba(x.e, t, env); });
      else comprueba(r.e, t, env);
    }
    function decls(xs, env) {
      xs.forEach(x => { if (x.d === "firma") x.ns.forEach(n => env.v.set(n, x.tipo.replace(/\s+/g, " ").trim())); });
      xs.forEach(x => {
        if (x.d === "fun") { const ps = partes(busca(env, x.n));
          x.ecs.forEach(ec => { const en = nuevo(env); ec.ps.forEach((q, i) => patron(q, ps.length > ec.ps.length ? ps[i] : null, en)); cuerpo(ec, ps.length > ec.ps.length ? ps.slice(ec.ps.length).join(" -> ") : null, en); }); }
        if (x.d === "instancia" || x.d === "clase") decls(x.ds, nuevo(env));
      });
    }
    // si algo del programa no se entiende aquí, se sigue sin esos tipos: el laboratorio compara siempre con GHC
    try { decls(ds, nuevo(null)); } catch { /* sin tipos */ }
  })();
  // do { x <- e; resto }  =  e >>= \x -> do { resto }   ·   do { e; resto }  =  e >> do { resto }   ·   do { e }  =  e
  const sinDo = (st, tipo) => {
    const [a, ...resto] = st;
    if (!resto.length) return a.e;
    const sigue = { k: "do", st: resto, tipo };
    if (a.s === "let") return { k: "let", ds: a.ds, e: sigue };
    if (a.s === "<-") return { k: "op", op: ">>=", x: a.e, y: { k: "lam", ps: [a.p], e: sigue } };
    return { k: "op", op: ">>", x: a.e, y: sigue };
  };
  const CONOCIDAS = { Show: { show: [1, 0] }, Eq: { "==": [2, 0], "/=": [2, 0] }, Ord: { compare: [2, 0], "<": [2, 0], "<=": [2, 0], ">": [2, 0], ">=": [2, 0] },
    Foldable: { foldr: [3, 2], sum: [1, 0], product: [1, 0], length: [1, 0], elem: [2, 1], toList: [1, 0] },
    // fmap mira el recipiente, que es el segundo dato; <*>, el primero (pure no se puede: depende del tipo del resultado)
    Functor: { fmap: [2, 1] }, Applicative: { "<*>": [2, 0] },
    // >>= mira el primero; return no se despacha por los datos, sino por el tipo que dice GHC (RET)
    Monad: { ">>=": [2, 0] } };
  const { ds: defectos } = sintaxis(DEFECTOS, fijas), DEF = new Map(defectos.filter(x => x.d === "fun").map(x => [x.n, x]));
  const metodo = (n, clase, ar, pos, def) => {
    if (G.get(n) && G.get(n).metodo) return G.get(n);
    const lib = G.get(n), orig = lib ? () => ({ t: "fn", n, g: lib }) : PRIM[n] ? () => ({ t: "fn", n }) : null;
    const M = { n, metodo: true, clase, ar, pos, inst: new Map(), def, orig, mia: false, ecs: [] };
    G.set(n, M); return M;
  };
  const grupo = (x, mia, etiqueta) => ({ n: x.n, ecs: x.ecs, ar: x.ecs[0].ps.length, mia, env: null, etiqueta });
  for (const c of ds.filter(x => x.d === "clase")) {
    const firmas = c.ds.filter(x => x.d === "firma"), defs = new Map(c.ds.filter(x => x.d === "fun").map(x => [x.n, x]));
    for (const fi of firmas) { const ps = partesTipo(fi.tipo), ar = ps.length - 1, pos = Math.max(0, ps.findIndex((t, i) => i < ar && t.replace(/^\(/, "").split(/\s+/)[0] === c.vari));
      for (const n of fi.ns) metodo(n, c.clase, ar, pos, defs.has(n) ? grupo(defs.get(n), true, "por defecto de " + c.clase) : null); }
  }
  // primero las instancias de la biblioteca (Functor Maybe, Applicative IO…), y después las del programa
  for (const [ins, mia] of [...lib.filter(x => x.d === "instancia").map(x => [x, false]), ...ds.filter(x => x.d === "instancia").map(x => [x, true])]) {
    if (!INSTS.has(ins.clase)) INSTS.set(ins.clase, new Set()); INSTS.get(ins.clase).add(ins.tipo);
    const con_ = CONOCIDAS[ins.clase];
    if (con_) for (const [n, [ar, pos]] of Object.entries(con_)) metodo(n, ins.clase, ar, pos, DEF.has(n) ? grupo(DEF.get(n), false) : null);
    for (const x of ins.ds) if (x.d === "fun" && (x.n === "return" || x.n === "pure")) RET.set(x.n + " " + ins.tipo, grupo(x, mia, ins.clase + " " + ins.tipo));
    for (const x of ins.ds) if (x.d === "fun" && x.n !== "return" && x.n !== "pure") { const M = G.get(x.n); if (!M || !M.metodo) throw new Error("línea " + ins.lin + ": " + x.n + " no es un método de " + ins.clase); M.inst.set(ins.tipo, grupo(x, mia, ins.clase + " " + ins.tipo)); }
  }
  const CAF = new Map();                  // los nombres sin argumentos del programa: se calculan una vez
  const caf = g => { if (!CAF.has(g.n)) CAF.set(g.n, { t: "caf", g, nombre: g.n }); return CAF.get(g.n); };

  // de la expresión escrita al grafo, con los nombres ya cambiados por lo que valen
  function pon(e, env) {
    switch (e.k) {
      case "par": return pon(e.e, env);
      case "sig": return pon(e.e, env);
      case "lit": return e.t === "int" ? { ...conTipo(num(BigInt(e.v)), e.tipo), lit: e.v } : e.t === "frac" ? num(+e.v) : e.t === "char" ? { t: "chr", v: e.v } : texto(e.v);
      case "var": { for (let s = env; s; s = s.mas) if (s.v.has(e.n)) return s.v.get(e.n); const g = opciones.deUnaVez && e.n === "length" ? null : G.get(e.n); if (g) return g.ar === 0 ? caf(g) : { t: "fn", n: e.n, g }; if (PRIM[e.n]) return PRIM[e.n].ar ? { t: "fn", n: e.n, tipo: e.tipo } : { t: "app", f: { t: "fn", n: e.n, tipo: e.tipo }, a: [] }; if ((e.n === "return" || e.n === "pure") && e.tipo) { const t = cabeza(partesTipo(e.tipo).at(-1)), g = RET.get(e.n + " " + t) || RET.get("return " + t); if (g) return { t: "fn", n: e.n, g }; } if (e.n in ACCIONES) return { t: "fn", n: e.n, acc: true }; if (e.n === "otherwise") return bool(true); throw new Error("el evaluador no conoce " + e.n); }
      case "con": return aridadCon(e.n) === 0 ? con(e.n) : { t: "fn", n: e.n, con: true };
      case "neg": { const x = pon(e.e, env); return x.t === "num" && literal(e) ? { ...num(-x.v, x.ty), lit: x.lit && "-" + x.lit } : { t: "app", f: { t: "fn", n: "negate" }, a: [x] }; }
      case "op": return aplica(pon({ k: e.op[0] === ":" ? "con" : "var", n: e.op }, env), [pon(e.x, env), pon(e.y, env)]);
      case "app": { const x = aplica(pon(e.f, env), e.a.map(x => pon(x, env))); if (x.t === "app" && madre !== null) Object.assign(x, { madre, orden: turno++ }); return x; }
      case "tupla": return con("(" + ",".repeat(e.xs.length - 1) + ")", e.xs.map(x => pon(x, env)));
      case "lista": return e.xs.reduceRight((r, x) => con(":", [pon(x, env), r]), con("[]"));
      case "rango": if (e.sig) throw new Error("el evaluador aún no sabe de [a, b ..]"); return e.hasta ? { t: "app", f: { t: "fn", n: "enumFromTo" }, a: [pon(e.de_, env), pon(e.hasta, env)] } : { t: "app", f: { t: "fn", n: "enumFrom" }, a: [pon(e.de_, env)] };
      case "lam": return { t: "lam", ps: e.ps, e: e.e, env };
      case "seci": return aplica(pon({ k: e.op[0] === ":" ? "con" : "var", n: e.op }, env), [pon(e.e, env)]);
      case "secd": { const y = pon(e.e, env); return { t: "lam", ps: [{ k: "var", n: "\u0001" }], e: { k: "op", op: e.op, x: { k: "var", n: "\u0001" }, y: { k: "var", n: "\u0002" } }, env: { v: new Map([["\u0002", y]]), mas: env }, sec: [e.op, y] }; }
      case "if": return { t: "if", c: pon(e.c, env), s: pon(e.t, env), n: pon(e.e, env) };
      case "let": return pon(e.e, local(e.ds, env));
      case "case": return { t: "case", x: pon(e.e, env), alts: e.alts, env };
      // un do que no es de IO (GHC dice su tipo: Maybe, Either, una lista) es otra forma de escribir >>=
      case "do": if (e.tipo && !e.deLib && cabeza(e.tipo) !== "IO") return pon(sinDo(e.st, e.tipo), env);
        return { t: "do", st: e.st, env, ...(e.deLib ? { lib: true } : {}) };
    }
    throw new Error("el evaluador aún no sabe de " + e.k);
  }
  function aplica(f, a) { if (f.t === "fn" && f.con && aridadCon(f.n) === a.length) return con(f.n, a); return { t: "app", f, a }; }
  const recientes = [], locales = [];
  function local(decls, env, guarda = !!opciones.nombres) {
    const v = new Map(), e2 = { v, mas: env };
    for (const x of decls) if (x.d === "fun") v.set(x.n, x.ecs[0].ps.length ? { t: "fn", n: x.n, g: { n: x.n, ecs: x.ecs, ar: x.ecs[0].ps.length, mia: true, env: e2 } } : { t: "ind", to: null, nombre: x.n, guarda });
    for (const x of decls) if (x.d === "fun" && !x.ecs[0].ps.length) { if (x.ecs[0].ramas) throw new Error("guardas en un nombre local"); v.get(x.n).to = pon(x.ecs[0].e, local(x.ecs[0].donde, e2)); if (guarda) recientes.push({ nombre: x.n, nodo: v.get(x.n) }); }
    return e2;
  }

  // ¿encaja? true, false o { falta: nodo } si antes hay que calcular algo
  function encaja(p, n, v) {
    if (p.k === "_") return true;
    if (p.k === "var") { v.set(p.n, n); return true; }
    if (p.k === "como") { v.set(p.n, n); return encaja(p.p, n, v); }
    // !x: antes de seguir, lo que llega se calcula por fuera, como con seq
    if (p.k === "bang") { const y = d(n); if (!hecho(y)) return { falta: y }; return encaja(p.p, n, v); }
    let x = d(n); if (!hecho(x)) return { falta: x };
    if (p.k === "lit") { if (p.t === "str") { return encaja([...p.v].reduceRight((r, c) => ({ k: "con", n: ":", ps: [{ k: "lit", t: "char", v: c }, r] }), { k: "con", n: "[]", ps: [] }), x, v); } return p.t === "char" ? x.v === p.v : x.ty !== "dbl" ? x.v === BigInt(p.v) : x.v === +p.v; }
    if (x.t === "str") { const c = comoCon(x); delete x.v; Object.assign(x, c); x.texto = true; }
    if (x.n !== p.n) return false;
    for (let i = 0; i < p.ps.length; i++) { const r = encaja(p.ps[i], x.a[i], v); if (r !== true) return r; }
    return true;
  }
  const aridad = f => (f.t === "lam" ? f.ps.length : f.con ? aridadCon(f.n) : f.g ? f.g.ar : PRIM[f.n] ? PRIM[f.n].ar : ACCIONES[f.n]);
  // ¿está ya calculado, al menos por fuera?
  function hecho(n) {
    n = d(n);
    if (["num", "chr", "str", "con", "lam", "do", "mapa"].includes(n.t)) return true;
    if (n.t === "fn") return true;
    if (n.t === "app") { const f = d(n.f); if (f.t !== "fn" && f.t !== "lam") return false; return n.a.length < aridad(f) || (!!f.acc && n.a.length === aridad(f)); }
    return false;
  }
  // la siguiente reescritura que hace falta para calcular n por fuera; null si ya lo está
  // (si para calcular n hace falta la propia n, el cálculo se muerde la cola: GHC lo llama <<loop>>)
  const enCurso = new Set();
  const llamadas = []; let madre = null, turno = 0;       // (con {"arbol":"f"}) las llamadas a f, y desde cuál se ha hecho cada una
  let decidiendo = null;                  // (con {"decide":true}) la expresión por la que se están haciendo preguntas
  function pide(n) {
    n = d(n);
    if (hecho(n)) return null;
    if (enCurso.has(n)) throw new FalloHaskell("<<loop>>");
    enCurso.add(n);
    try { return pideDentro(n); } finally { enCurso.delete(n); }
  }
  function pideDentro(n) {
    if (n.t === "caf") return n;
    if (n.t === "if") return pide(n.c) || n;
    if (n.t === "case") { for (const alt of n.alts) { const r = encaja(alt.p, n.x, new Map()); if (r.falta) return pide(r.falta); if (r) return n; } return n; }
    if (n.t === "guarda") { for (const r of n.ramas) { if (r.no) continue; const q = pide(r.g); if (q) return q; if (d(r.g).n === "False") { r.no = true; continue; } return n; } return n; }
    // app
    const f = d(n.f);
    if (f.t === "app" && hecho(f)) { n.a = [...f.a, ...n.a]; n.f = f.f; return hecho(n) ? null : pideDentro(n); }
    if (f.t !== "fn" && f.t !== "lam") return pide(f);
    const ar = aridad(f);
    if (n.a.length > ar) { n.f = { t: "app", f, a: n.a.slice(0, ar) }; n.a = n.a.slice(ar); return pideDentro(n); }
    if (f.con) { Object.assign(n, { t: "con", n: f.n }); return null; }
    if (f.g && f.g.metodo) {
      const M = f.g, q = pide(n.a[M.pos]); if (q) return q;
      const T = claveTipo(d(n.a[M.pos])), tiene = INSTS.has(M.clase) && INSTS.get(M.clase).has(T);
      const g = M.inst.get(T) || (tiene ? M.def : null);
      if (g) n.f = { t: "fn", n: f.n, g }; else if (M.orig) n.f = M.orig(); else throw new FalloHaskell("No instance for " + M.clase + " " + T);
      return pideDentro(n);
    }
    if (f.t === "lam") { const v = new Map(); for (let i = 0; i < ar; i++) { const r = encaja(f.ps[i], n.a[i], v); if (r.falta) return pide(r.falta); } return n; }
    if (f.g) {
      for (let k = n.k || 0; k < f.g.ecs.length; k++) {
        const v = new Map(); let ok = true, i = 0;
        for (; i < ar && ok === true; i++) { const r = encaja(f.g.ecs[k].ps[i], n.a[i], v); if (r.falta) return pide(r.falta); ok = r; }
        if (ok !== true) { if (decide(f)) { n.k = k; n.rechaza = { i: i - 1 }; return n; } continue; }
        const ec = f.g.ecs[k]; n.k = k;
        if (!ec.ramas) return n;
        // guardas: se prueban en orden
        if (!n.gu || n.gu.k !== k) { const env = local(ec.donde, { v, mas: f.g.env }); n.gu = { k, v, env, ramas: ec.ramas.map(r => ({ g: pon(r.g, env), e: r.e, lin: r.lin })) }; }
        for (const [j, r] of n.gu.ramas.entries()) {
          if (r.no) continue;
          if (!r.fijo) { r.con = escribe(r.g).txt; r.fijo = [...v.values()].every(hecho); }
          const q = pide(r.g); if (q) { if (decide(f)) decidiendo = n; return q; }
          if (d(r.g).n === "True") return n;
          if (decide(f)) { n.rechaza = { j }; return n; }
        }
      }
      n.k = f.g.ecs.length; return n;
    }
    const pr = PRIM[f.n];
    for (const [i, x] of n.a.entries()) { if (pr.solo !== undefined && i >= pr.solo) break; const modo = pr.modo ? pr.modo[i] : pr.hondo ? "todo" : "whnf"; const q = modo === "todo" ? pideTodo(x) : modo === "whnf" ? pide(x) : modo === "pares" ? pidePares(x) : null; if (q) return q; }
    return n;
  }
  // una lista de pares (clave, valor): la lista entera, cada par y cada clave; los valores pueden esperar
  function pidePares(n) {
    for (;;) { const q = pide(n); if (q) return q; n = d(n); if (n.t === "str" || n.n === "[]") return null; const r = pide(n.a[0]) || pideTodo(d(n.a[0]).a[0]); if (r) return r; n = n.a[1]; }
  }
  // lo mismo, pero hasta calcularlo entero y en el orden en que show lo va escribiendo
  function pideTodo(n) {
    for (;;) {
      const q = pide(n); if (q) return q;
      n = d(n);
      if (n.t === "mapa") { for (const [, v] of n.es) if (v) { const r = pideTodo(v); if (r) return r; } return null; }
      if (n.t !== "con") return null;
      if (!n.a.length) return null;
      for (let i = 0; i < n.a.length - 1; i++) { const r = pideTodo(n.a[i]); if (r) return r; }
      n = n.a[n.a.length - 1];
    }
  }
  const cambia = (n, por) => { for (const k of Object.keys(n)) if (k !== "nombre" && k !== "guarda" && k !== "id") delete n[k]; n.t = "ind"; n.to = por; };
  // hace una reescritura y dice cuál ha sido
  function reescribe(n) {
    const de = n.t === "app" && d(n.f).t === "fn" ? d(n.f).n : n.nombre;
    recientes.length = 0;
    const r = reescribeDentro(n);
    // los nombres locales están en la memoria hasta que se calcula la expresión que los usa
    recientes.splice(0).forEach(x => locales.push({ ...x, de, dueno: n }));
    return r;
  }
  function reescribeDentro(n) {
    if (n.t === "caf") { const g = n.g, ec = g.ecs[0], r = { tipo: "nombre", nombre: g.n, mia: g.mia, linea: ec.lin, texto: ec.texto, rhs: span(ec) }; cambia(n, pon(ec.e, local(ec.donde, null))); return r; }
    if (n.porShow) { delete n.porShow; const a = n.a[0]; n.f = { t: "fn", n: "putStrLn", acc: true }; n.a = [{ t: "app", f: { t: "fn", n: "show", g: G.get("show") }, a: [a] }]; return { tipo: "print" }; }
    if (n.t === "if") { const si = d(n.c).n === "True"; cambia(n, si ? n.s : n.n); return { tipo: "si", si }; }
    if (n.t === "case") {
      for (const alt of n.alts) { const v = new Map(); if (encaja(alt.p, n.x, v) === true) { const env = local(alt.donde, { v, mas: n.env }); if (alt.ramas) throw new Error("guardas en un case"); cambia(n, pon(alt.e, env)); return { tipo: "caso", linea: alt.s0.lin, rhs: span(alt) }; } }
      throw new FalloHaskell("Non-exhaustive patterns in case");
    }
    const f = d(n.f);
    if (n.rechaza) {
      const { i, j } = n.rechaza, ec = f.g.ecs[n.k]; delete n.rechaza; n.dec ||= [];
      if (j !== undefined) { const r = n.gu.ramas[j]; r.no = true; n.dec.push({ k: n.k, j, con: r.con }); }
      else { n.dec.push({ k: n.k, patron: patron(ec.ps[i], new Map()), con: escribe(n.a[i]).txt }); n.k++; }
      const r = { tipo: "prueba", nombre: f.n, dec: preguntas(n, f) }; r.linea = r.dec.linea; return r;
    }
    if (f.t === "lam") { const v = new Map(), lig = f.ps.map((p, i) => [p, n.a[i]]); lig.forEach(([p, x]) => encaja(p, x, v)); const r = { tipo: "lambda", sec: !!f.sec, lig: ligaduras(v), antes: escribe(n).txt }; cambia(n, pon(f.e, { v, mas: f.env })); r.despues = escribe(n).txt; return r; }
    if (f.g) {
      const ec = f.g.ecs[n.k]; if (!ec) throw new FalloHaskell("Non-exhaustive patterns in function " + f.n);
      let v = new Map(), e = ec, env;
      if (ec.ramas) { v = n.gu.v; env = n.gu.env; e = ec.ramas[n.gu.ramas.findIndex(r => d(r.g).n === "True")]; }
      else { ec.ps.forEach((p, i) => encaja(p, n.a[i], v)); env = local(ec.donde, { v, mas: f.g.env }); }
      const r = { tipo: "ecuacion", nombre: f.n, mia: f.g.mia, ...(f.g.etiqueta ? { inst: f.g.etiqueta } : {}), linea: ec.lin, linfin: ec.linfin, texto: ec.texto, lig: ligaduras(v), rhs: span(ec.ramas ? e.e : ec) };
      if (ec.ramas && e.lin) r.linea = e.lin;
      if (decide(f)) { r.dec = preguntas(n, f, ec.ramas ? ec.ramas.indexOf(e) : 0); r.linea = r.dec.linea; }
      if (opciones.arbol === f.n) { madre = llamadas.length; llamadas.push({ nodo: n, madre: n.madre ?? null, orden: n.orden ?? 0, txt: escribe(n).txt }); }
      const por = pon(e.e, env); madre = null;
      cambia(n, por); return r;
    }
    const antes = escribe(n).txt, res = PRIM[f.n].f(...n.a.map(d), f.tipo);
    cambia(n, res); return { tipo: "cuenta", nombre: f.n, antes, despues: escribe(n).txt };
  }
  // (con {"decide":true}) las preguntas que se hacen para elegir: cada ecuación, o cada guarda, con su respuesta
  function decide(f) { return !!opciones.decide && !!f.g && f.g.mia && (f.g.ecs.length > 1 || !!f.g.ecs[0].ramas); }
  function preguntas(n, f, elegida) {
    const filas = []; let linea = null;
    f.g.ecs.forEach((ec, k) => (ec.ramas || [null]).forEach((r, j) => {
      const fila = { linea: r ? r.lin : ec.lin, preg: r ? (ec.ps.some(p => p.k !== "var") ? ec.izq + " " : "") + r.txt : ec.izq };
      const no = (n.dec || []).find(x => x.k === k && (x.j === undefined || x.j === j));
      if (no) Object.assign(fila, { es: "no", con: no.con, patron: no.patron });
      else if (elegida !== undefined && k === n.k && j === elegida) { Object.assign(fila, { es: "si", con: r && !/^\| otherwise$/.test(r.txt) ? n.gu.ramas[j].con : undefined }); linea = fila.linea; }
      filas.push(fila);
    }));
    if (linea === null) { const ult = n.dec[n.dec.length - 1], ec = f.g.ecs[ult.k]; linea = ult.j !== undefined ? ec.ramas[ult.j].lin : ec.lin; }
    return { de: escribe(n).txt, linea, filas };
  }
  const span = x => (x.s0 ? [x.s0.lin, x.s0.col, x.s1.lin, x.s1.fin] : null);
  const ligaduras = v => [...v].filter(([k]) => k > "\u0002").map(([k, n]) => ({ nombre: k, texto: escribe(n).txt }));

  // ── escribir la expresión, anotando dónde cae cada nodo
  const atomo = n => ["num", "chr", "str"].includes(n.t) || (n.t === "con" && !n.a.length);
  const simbolo = s => !/^[\p{L}_(\[]/u.test(s);
  // (con conNombres, lo que ya está calculado y tiene nombre se escribe por su nombre)
  function escribe(raiz, sinNombre = false, conNombres = null) {
    let s = ""; const sitios = new Map(), pila = new Set();
    const w = t => { s += t; };
    const ve = (n0, prec, primero) => {
      const de = s.length;
      let n = n0, nombre = null, propio = null;
      while (n.t === "ind") { if (n.nombre) propio = n.nombre; if (n.nombre && n.guarda) nombre = n.nombre; n = n.to; }
      if (pila.has(n)) return w(propio || n.nombre || "…");      // lo que se contiene a sí mismo, por su nombre
      if (n.t === "caf") nombre = n.nombre;
      if (conNombres && propio && hecho(n)) { conNombres.push([propio, de, de + propio.length, n]); w(propio); }
      else if (nombre && !(primero && sinNombre) && !atomo(n)) w(nombre);
      else { pila.add(n); cuerpo(n, prec); pila.delete(n); }
      const l = sitios.get(n) || []; l.push([de, s.length]); sitios.set(n, l);
      for (let m = n0; m.t === "ind"; m = m.to) { const q = sitios.get(m) || []; q.push([de, s.length]); sitios.set(m, q); }
    };
    const par = (si, f) => { if (si) w("("); f(); if (si) w(")"); };
    const cuerpo = (n, prec) => {
      switch (n.t) {
        case "num": { const t = n.lit ?? muestraNum(n); return par(t[0] === "-" && prec > 6, () => w(t)); }
        case "chr": return w("'" + (n.v === "\n" ? "\\n" : n.v) + "'");
        case "str": return w('"' + n.v.replace(/\n/g, "\\n") + '"');
        case "caf": return w(n.nombre);
        case "mapa": if (n.set && n.es.length && n.es.every(([k]) => d(k).t === "chr")) return par(prec > 10, () => w('fromList "' + n.es.map(([k]) => d(k).v).join("") + '"'));
          return par(prec > 10, () => { w("fromList ["); n.es.forEach(([k, v], i) => { if (i) w(", "); if (n.set) ve(k, 0); else { w("("); ve(k, 0); w(", "); ve(v, 0); w(")"); } }); w("]"); });
        case "fn": return w(simbolo(n.n) ? "(" + n.n + ")" : n.n);
        case "con": {
          if (esTupla(n.n)) { w("("); n.a.forEach((x, i) => { if (i) w(", "); ve(x, 0); }); return w(")"); }
          if (n.n === ":") {
            const xs = [], vistos = new Set(); let t = n; while (t.t === "con" && t.n === ":" && !vistos.has(t)) { vistos.add(t); xs.push(t.a[0]); t = d(t.a[1]); }
            if (t.t === "str" || (t.t === "con" && t.n === "[]" && xs.every(x => d(x).t === "chr"))) { if (xs.every(x => d(x).t === "chr")) return w('"' + xs.map(x => d(x).v).join("") + (t.t === "str" ? t.v : "") + '"'); }
            if (t.t === "con" && t.n === "[]") { w("["); xs.forEach((x, i) => { if (i) w(", "); ve(x, 0); }); return w("]"); }
            return par(prec > 5, () => { ve(n.a[0], 6); w(" : "); ve(n.a[1], 5); });
          }
          if (!n.a.length) return w(n.tx ? '""' : n.n);
          if (n.n[0] === ":") return par(prec > 8, () => { ve(n.a[0], 9); w(" " + n.n + " "); ve(n.a[1], 9); });
          return par(prec > 10, () => { w(n.n); n.a.forEach(x => { w(" "); ve(x, 11); }); });
        }
        case "app": {
          const f = d(n.f);
          if (!n.a.length) return w(f.n);
          if (f.t === "fn" && (f.n === "enumFrom" || f.n === "enumFromTo")) { w("["); ve(n.a[0], 0); w(" .."); if (n.a[1]) { w(" "); ve(n.a[1], 0); } return w("]"); }
          if (f.t === "fn" && f.n === "negate" && n.a.length === 1) return par(prec > 6, () => { w("-"); ve(n.a[0], 7); });
          const op = f.t === "fn" && (simbolo(f.n) || (n.a.length === 2 && ["div", "mod", "elem", "quot", "rem"].includes(f.n) && opciones.acentos));
          if (op && n.a.length === 2) { const [q, l] = fijas[f.n] || [9, "l"]; return par(prec > q, () => { ve(n.a[0], l === "l" ? q : q + 1); w(simbolo(f.n) ? " " + f.n + " " : " `" + f.n + "` "); ve(n.a[1], l === "r" ? q : q + 1); }); }
          if (op && n.a.length === 1) { const [q] = fijas[f.n] || [9]; w("("); ve(n.a[0], q + 1); return w(" " + f.n + ")"); }
          // un operador con más de dos datos, como (doble . (+ 1)) 5: los dos primeros, juntos entre paréntesis
          if (op && simbolo(f.n) && n.a.length > 2) { const [q, l] = fijas[f.n] || [9, "l"]; return par(prec > 10, () => { w("("); ve(n.a[0], l === "l" ? q : q + 1); w(" " + f.n + " "); ve(n.a[1], l === "r" ? q : q + 1); w(")"); n.a.slice(2).forEach(x => { w(" "); ve(x, 11); }); }); }
          return par(prec > 10, () => { ve(n.f, 10); n.a.forEach(x => { w(" "); ve(x, 11); }); });
        }
        case "lam": if (n.sec) { w("(" + (simbolo(n.sec[0]) ? n.sec[0] : "`" + n.sec[0] + "`") + " "); ve(n.sec[1], 0); return w(")"); }
          return par(prec > 0, () => { const v = new Map(); w("\\" + n.ps.map(p => patron(p, v, 11)).join(" ") + " -> "); ve(pon(n.e, { v, mas: n.env }), 0); });
        case "libre": return w(n.n);
        case "if": return par(prec > 0, () => { w("if "); ve(n.c, 0); w(" then "); ve(n.s, 0); w(" else "); ve(n.n, 0); });
        case "case": return par(prec > 0, () => { w("case "); ve(n.x, 0); w(" of …"); });
        // un do que aún no se ha cumplido, en una línea: do { x <- getLine; return (length x) }
        case "do": return par(prec > 0, () => {
          let env = n.env; w("do { ");
          n.st.forEach((st, i) => {
            if (i) w("; ");
            if (st.s === "let") { w("let …"); env = local(st.ds, env, false); return; }
            if (st.s === "<-") { const v = new Map(); w(patron(st.p, v) + " <- "); ve(pon(st.e, env), 0); env = { v, mas: env }; return; }
            ve(pon(st.e, env), 0);
          });
          w(" }");
        });
      }
      throw new Error("no sé escribir " + n.t);
    };
    ve(raiz, 0, true);
    return { txt: s, sitios };
  }
  function patron(p, v, prec = 0) {
    if (p.k === "var") { v.set(p.n, { t: "libre", n: p.n }); return p.n; }
    if (p.k === "_") return "_"; if (p.k === "lit") return p.t === "char" ? "'" + p.v + "'" : p.t === "str" ? '"' + p.v + '"' : p.v;
    if (p.k === "como") return p.n + "@" + patron(p.p, v, 11);
    if (p.k === "bang") return "!" + patron(p.p, v, 11);
    if (esTupla(p.n)) return "(" + p.ps.map(q => patron(q, v)).join(", ") + ")";
    if (p.n === ":") { const t = patron(p.ps[0], v, 6) + ":" + patron(p.ps[1], v, 5); return "(" + t + ")"; }
    return p.ps.length ? (prec > 10 ? "(" : "") + p.n + " " + p.ps.map(q => patron(q, v, 11)).join(" ") + (prec > 10 ? ")" : "") : p.n;
  }

  // ── la memoria: qué hay calculado de cada nombre, y qué no
  const literal = e => e && (e.k === "lit" || (e.k === "neg" && e.e.k === "lit"));
  // (con {"comparte":true}) los vagones de una lista que son los de otro nombre: ahí se para, y dice de quién son
  let dueños = null;
  function retrato(n, hondura = 0, fila = "") {
    let x = n, quieto = n; while (x.t === "ind") x = x.to;
    if (x.t === "caf" && literal(x.g.ecs[0].e)) return { v: escribe({ ...pon(x.g.ecs[0].e, null), lit: undefined }).txt };      // un 5 ya es un 5: no hay nada que calcular
    if (x.t === "caf") return { p: 1, txt: x.g.ecs[0].e ? x.g.ecs[0].texto.replace(/^[^=]*=\s*/, "") : "" };
    if (!hecho(x)) return { p: 1, txt: escribe(quieto, true).txt };
    if (x.t === "con" && x.n === ":" && !x.texto) { const xs = [], vistos = new Set(); let t = x; while (t.t === "con" && t.n === ":" && xs.length < 12 && !vistos.has(t)) {
      if (dueños && !hondura && xs.length && dueños.has(t) && dueños.get(t)[0] !== fila) { const [de, desde] = dueños.get(t); return { l: xs, cola: { comparte: de, desde } }; }
      if (dueños && !hondura && !dueños.has(t)) dueños.set(t, [fila, xs.length]);
      vistos.add(t); xs.push(retrato(t.a[0], hondura + 1)); t = d(t.a[1]); } if (vistos.has(t)) return { l: xs, cola: { r: fila } }; return { l: xs, cola: t.t === "con" && t.n === "[]" ? null : retrato(t, hondura + 1) }; }
    if (x.t === "con" && x.a.length && hondura < 4) {
      // (con {"comparte":true}) una rama que ya es de otro nombre (un árbol que comparte un trozo con otro): se para y dice de quién es
      if (dueños && !esTupla(x.n)) { if (hondura && dueños.has(x) && dueños.get(x)[0] !== fila) return { comparte: dueños.get(x)[0], desde: 0, rama: true }; if (!dueños.has(x)) dueños.set(x, [fila, 0]); }
      return { c: esTupla(x.n) ? "" : x.n, a: x.a.map(y => retrato(y, hondura + 1, dueños && !esTupla(x.n) ? fila : "")) };
    }
    return { v: escribe(x.t === "num" ? { ...x, lit: undefined } : x, true).txt };
  }

  // ───────────── ejecutar main ─────────────
  const pasos = []; let salida = "", sent = -1; const nombres = new Map();
  let linea = null;                       // la línea del programa con la acción que se está cumpliendo
  const entrada = opciones.entrada === undefined ? [] : opciones.entrada.replace(/\n$/, "").split("\n");
  for (const x of ds) if (x.d === "fun" && x.ecs[0].ps.length === 0 && x.n !== "main") nombres.set(x.n, () => caf(G.get(x.n)));
  const memoria = () => { if (opciones.comparte) { dueños = new Map(); for (const [n, f] of nombres) { const x = d(f()); if (x.t === "con" && x.n === ":") dueños.set(x, [n, 0]); } } const m = memoria_(); dueños = null; return m; };
  const memoria_ = () => [...nombres].map(([n, f]) => ({ nombre: n, ...retrato(f(), 0, n) })).concat(locales.filter(x => !hecho(x.dueno)).map(x => ({ nombre: x.nombre, de: x.de, ...retrato(x.nodo, 0, x.nombre) })));
  // deja constancia: cómo queda la expresión, qué ha cambiado y qué es lo siguiente que se va a mirar
  function anota(accion, regla, cambiado, sig) {
    if (pasos.length > limite) throw new Error("más de " + limite + " pasos");
    const { txt, sitios } = escribe(accion);
    if (sig && decidiendo && !sitios.has(sig)) sig = decidiendo;     // se está calculando la respuesta a una pregunta
    decidiendo = null;
    const marcas = [];
    const marca = (n, tipo) => (sitios.get(n) || []).forEach(([a, b]) => marcas.push([tipo, a, b]));
    if (cambiado && regla.tipo !== "prueba") marca(cambiado, "nuevo");
    if (sig) marca(sig, "toca");
    // lo que aparece más de una vez y todavía está por calcular: es un solo cálculo
    for (const [n, l] of sitios) if (l.length > 1 && n.t !== "ind" && !atomo(n) && n.t !== "fn" && !hecho(n)) l.forEach(([a, b]) => marcas.push(["comp", a, b]));
    const mem = memoria(), antes = pasos[pasos.length - 1];
    // una cuenta de la biblioteca que no se ve escrita en ningún sitio (la guarda de take, p. ej.) no es un paso
    if (antes && antes.s === sent && antes.expr === txt && !regla.mia && ["cuenta", "ecuacion"].includes(regla.tipo) && JSON.stringify(antes.mem) === JSON.stringify(mem)) { antes.marcas = antes.marcas.filter(m => m[0] === "nuevo").concat(marcas.filter(m => m[0] !== "nuevo")); return; }
    pasos.push({ s: sent, l: linea, expr: txt, marcas, regla, mem, ...(opciones.arbol ? { ar: llamadas.map(c => (hecho(c.nodo) ? escribe(c.nodo, true).txt : null)) } : {}) });
  }
  function ejecuta(a) {
    let n = a;
    // calcular qué acción es
    const prepara = () => pide(n);
    const x0 = d(n);
    if (x0.t === "do") {
      let env = x0.env, ult = con("()");          // un do da lo que dé su última acción
      for (const st of x0.st) {
        if (!x0.lib && st.s0) linea = st.s0.lin;
        if (st.s === "let") { env = local(st.ds, env, true); recientes.length = 0; for (const y of st.ds) if (y.d === "fun" && !y.ecs[0].ps.length) { const v = env.v.get(y.n); nombres.set(y.n, () => v); } continue; }
        const r = ult = ejecuta(pon(st.e, env));
        if (st.s === "<-") { const v = new Map(); encaja(st.p, r, v); env = { v, mas: env }; if (!x0.lib) for (const [k, y] of v) nombres.set(k, () => y); }
      }
      return ult;
    }
    sent++;
    // print x es putStrLn (show x): si el tipo de x tiene su propio show (una instancia), se ve
    const conShow = x => { const M = G.get("show"); if (!M || !M.metodo) return false; const q = pide(x); if (q) return q; return M.inst.has(claveTipo(d(x))) ? true : false; };
    const falta = () => { const q = prepara(); if (q) return q; const x = d(n); if (x.t === "app") { const f = d(x.f); if (f.n === "print") { const r = conShow(x.a[0]); if (r && r !== true) return r; if (r === true) { x.porShow = true; return x; } } if (["print", "putStrLn", "putStr"].includes(f.n)) return pideTodo(x.a[0]); } return null; };
    let q = falta();
    // lo que ya se calculó en una línea anterior de main: primero, por su nombre
    const sabidos = [], txt = escribe(n, false, sabidos).txt;
    if (sabidos.length && txt !== escribe(n).txt) {
      pasos.push({ s: sent, l: linea, expr: txt, marcas: sabidos.map(([, a, b]) => ["toca", a, b]), regla: { tipo: "empieza" }, mem: memoria() });
      anota(n, { tipo: "sabido", nombres: [...new Map(sabidos.map(([k, , , x]) => [k, escribe(x, true).txt]))].map(([nombre, vale]) => ({ nombre, vale })) }, null, q);
    } else anota(n, { tipo: "empieza" }, null, q);
    while (q) {
      let regla; try { regla = reescribe(q); } catch (e) { if (!(e instanceof FalloHaskell)) throw e; pasos.push({ ...pasos[pasos.length - 1], regla: { tipo: "falla", texto: e.message, dec: pasos[pasos.length - 1].regla.dec }, marcas: pasos[pasos.length - 1].marcas }); throw e; }
      const hecho_ = q;
      try { q = falta(); } catch (e) { if (!(e instanceof FalloHaskell)) throw e; anota(n, regla, hecho_, null); pasos.push({ ...pasos[pasos.length - 1], regla: { tipo: "falla", texto: e.message } }); throw e; }
      // (con {"calla":["-"]}) las restas de dos números ya sabidos no se cuentan: salen hechas en el paso anterior
      while (q && (opciones.calla || []).includes(d(q.f || q).n) && q.a.length === 2 && q.a.every(x => d(x).t === "num")) { reescribe(q); q = falta(); }
      anota(n, regla, hecho_, q);
    }
    const x = d(n);
    if (x.t === "do") return ejecuta(x);
    const f = x.t === "app" ? d(x.f) : x;
    // getLine: la línea siguiente de la entrada (la del .entrada del programa), como si alguien la escribiera
    if (f.n === "getLine") {
      if (!entrada.length) throw new FalloHaskell("Prelude.getLine: end of file");
      const l = entrada.shift();
      pasos.push({ s: sent, l: linea, expr: escribe(n).txt, marcas: [], regla: { tipo: "lee", texto: l }, mem: memoria(), lee: l + "\n" });
      return { t: "str", v: l };
    }
    if (f.n === "return" || f.n === "pure") return x.a[0];
    const s = f.n === "print" ? muestra(x.a[0]) + "\n" : deTexto(x.a[0]) + (f.n === "putStrLn" ? "\n" : "");
    salida += s;
    pasos.push({ s: sent, l: linea, expr: escribe(n).txt, marcas: [], regla: { tipo: "escribe", texto: s }, mem: memoria(), escribe: s });
    return con("()");
  }
  let fallo = null;
  const g = G.get("main"); if (!g) throw new Error("no hay main");
  linea = g.ecs[0].lin;
  try { ejecuta(pon(g.ecs[0].e, local(g.ecs[0].donde, null))); } catch (e) { if (!(e instanceof FalloHaskell)) throw e; fallo = e.message; }
  // el árbol de llamadas: en qué paso aparece cada una, y en cuál se sabe cuánto vale
  const arbol = opciones.arbol ? llamadas.map((c, i) => {
    const vale = pasos.findIndex(p => p.ar && p.ar[i]);
    return { madre: c.madre, orden: c.orden, txt: c.txt, nace: pasos.findIndex(p => p.ar && p.ar.length > i), ...(vale >= 0 ? { vale, v: pasos[vale].ar[i] } : {}) };
  }) : undefined;
  pasos.forEach(p => delete p.ar);
  return { pasos, salida, fallo, arbol };
}
