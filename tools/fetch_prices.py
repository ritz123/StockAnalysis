import json, re, sys, time, urllib.request, urllib.parse
html_path, out_path = sys.argv[1], sys.argv[2]
t = open(html_path, encoding='utf-8').read()
a = t.index("var LIB=["); b = t.index("].map(function(r)")
syms = re.findall(r"\['([A-Z0-9&\-]+)','", t[a:b])
def get(s, rng, itv):
    url = "https://query1.finance.yahoo.com/v8/finance/chart/%s.NS?range=%s&interval=%s" % (urllib.parse.quote(s), rng, itv)
    for _ in range(3):
        try:
            d = json.load(urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=20))
            r = d["chart"]["result"][0]
            return [[int(x // 86400), round(c, 1)] for x, c in zip(r["timestamp"], r["indicators"]["quote"][0]["close"]) if c is not None]
        except Exception:
            time.sleep(1)
    return None
out, fail = {}, []
for s in syms:
    d = get(s, "1y", "1d"); w = get(s, "5y", "1wk")
    if not d or len(d) < 20: fail.append(s); continue
    start = d[0][0]
    out[s] = {"p": [p for p in (w or []) if p[0] < start - 3] + d}
    time.sleep(0.2)
json.dump(out, open(out_path, "w"), separators=(",", ":"))
print(len(out), "ok; failed:", fail)
