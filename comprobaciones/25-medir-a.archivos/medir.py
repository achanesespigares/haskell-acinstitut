import cProfile
import time
import timeit

t0 = time.perf_counter()
s = sum(range(1, 10000001))
t1 = time.perf_counter()
print("la suma se hace en su línea:", t1 - t0 > 0.01)
print("timeit.repeat da 5 medidas:", len(timeit.repeat("sum(range(1, 100001))", number=1, repeat=5)) == 5)
p = cProfile.Profile()
p.enable()
sum(range(1, 100001))
p.disable()
print("cProfile funciona")
