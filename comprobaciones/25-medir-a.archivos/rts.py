# Lee lo que escribe +RTS -s y compara las dos versiones del contador (apartado 6),
# y la suma con y sin -O1 (apartado 5).
import re

def campo(fichero, patron):
    return float(re.search(patron, open(fichero).read()).group(1).replace(",", ""))

reserva = r"([0-9,]+) bytes allocated"
ocupa = r"([0-9,]+) bytes maximum residency"
mut = r"MUT +time +([0-9.]+)s"
print("la rápida reserva más en total:", campo("r.txt", reserva) > campo("l.txt", reserva))
print("la lenta ocupa más de 5 veces a la vez:", campo("l.txt", ocupa) > 5 * campo("r.txt", ocupa))
print("MUT de la lenta, más de 5 veces:", campo("l.txt", mut) > 5 * campo("r.txt", mut))
print("suma sin optimizar, más de 100 MB:", campo("s0.txt", reserva) > 100_000_000)
print("suma con -O1, menos de 1 MB:", campo("s1.txt", reserva) < 1_000_000)
