import os, re, sys
out = sys.argv[1]
print(open(os.path.join(out, "clock.txt")).read().strip())
for f in sorted(os.listdir(out)):
    if not f.startswith("r"):
        continue
    t = open(os.path.join(out, f), errors="replace").read()
    p = len(re.findall(r"^\s*--- PASS: ", t, re.M))
    s = len(re.findall(r"^\s*--- SKIP: ", t, re.M))
    fails = re.findall(r"^\s*--- FAIL: (\S+)", t, re.M)
    panic = "panic" if re.search(r"^panic: ", t, re.M) else "-"
    code = re.findall(r"^exit (\d+)$", t, re.M)[-1]
    print("%-62s pass %4d skip %2d fail %2d %-5s exit %s %s" % (f, p, s, len(fails), panic, code, " ".join(fails)))
