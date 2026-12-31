# Reads what +RTS -s prints and compares the two versions of the counter (section 6),
# and the sum with and without -O1 (section 5).
import re

def field(file, pattern):
    return float(re.search(pattern, open(file).read()).group(1).replace(",", ""))

allocated = r"([0-9,]+) bytes allocated"
residency = r"([0-9,]+) bytes maximum residency"
mut = r"MUT +time +([0-9.]+)s"
print("the fast one allocates more in total:", field("r.txt", allocated) > field("l.txt", allocated))
print("the slow one takes up more than 5 times as much at once:", field("l.txt", residency) > 5 * field("r.txt", residency))
print("MUT of the slow one, more than 5 times:", field("l.txt", mut) > 5 * field("r.txt", mut))
print("sum without optimizing, more than 100 MB:", field("s0.txt", allocated) > 100_000_000)
print("sum with -O1, less than 1 MB:", field("b1.txt", allocated) < 1_000_000)
