// evalua_programa.mjs · node herramientas/evalua_programa.mjs programa.hs '{"opciones"}'  → los pasos, en JSON
import { readFileSync } from "node:fs";
import { evalua } from "./evaluador.mjs";
process.stdout.write(JSON.stringify(evalua(readFileSync(process.argv[2], "utf8"), JSON.parse(process.argv[3] || "{}"))));
