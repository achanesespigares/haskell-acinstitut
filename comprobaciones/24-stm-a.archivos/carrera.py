import sys
import threading

veces = int(sys.argv[1])
saldo = 0

def ingresa():
    global saldo
    for _ in range(veces):
        s = saldo
        saldo = s + 1

hilos = [threading.Thread(target=ingresa) for _ in range(2)]
for h in hilos:
    h.start()
for h in hilos:
    h.join()
print(saldo == 2 * veces)
