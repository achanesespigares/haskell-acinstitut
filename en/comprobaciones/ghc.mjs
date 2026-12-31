// ghc.mjs · un Playground de Haskell de mentira, con el GHC de este ordenador: contesta a /submit con la misma forma que
// play.haskell.org ({ ec, ghcout, sout, serr }). Así se prueban todos los programas del laboratorio sin red y sin cansar al de verdad.
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const DIR = fs.mkdtempSync(path.join(os.tmpdir(), "playground-de-mentira-"));
const env = { ...process.env, PATH: (process.env.GHC_BIN || "/opt/ghc-9.14.2/bin") + ":" + process.env.PATH, LC_ALL: "C.UTF-8" };
export function contesta({ code }) {
  fs.writeFileSync(path.join(DIR, "Main.hs"), code);
  fs.rmSync(path.join(DIR, "Main"), { force: true });
  const c = spawnSync("ghc", ["-v0", "-O0", "-fforce-recomp", "Main.hs"], { cwd: DIR, encoding: "utf8", env, timeout: 60000 });
  const ghcout = (c.stdout || "") + (c.stderr || "");
  if (c.status !== 0) return { ec: c.status, ghcout, sout: "", serr: "" };
  const r = spawnSync(path.join(DIR, "Main"), [], { cwd: DIR, encoding: "utf8", env, timeout: 5000, input: "", maxBuffer: 1e6 });
  return { ec: r.status ?? 124, ghcout, sout: (r.stdout || "").slice(0, 1e5), serr: (r.stderr || "").replaceAll("Main: ", "Main: ") };
}
