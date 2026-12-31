import sys
import threading

times = int(sys.argv[1])
balance = 0

def deposits():
    global balance
    for _ in range(times):
        s = balance
        balance = s + 1

threads = [threading.Thread(target=deposits) for _ in range(2)]
for h in threads:
    h.start()
for h in threads:
    h.join()
print(balance == 2 * times)
