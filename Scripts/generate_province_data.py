#!/usr/bin/env python3
"""Membagi tiap pulau pada peta ilustrasi menjadi provinsi bergaya (bukan batas resmi).

Cara kerja: titik-titik di dalam bentuk pulau dikelompokkan (k-means), tiap kelompok diberi nama provinsi
berdasarkan posisinya (barat/timur/utara/selatan), lalu sel Voronoi dari titik pusat tiap provinsi
dipotong (clip) oleh bentuk pulau saat digambar di SwiftUI.
Untuk batas resmi, ganti langkah ini dengan GeoJSON provinsi yang disederhanakan.

    python3 Scripts/generate_province_data.py
"""
import re, json, pathlib
import numpy as np
from matplotlib.path import Path as MPath

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "RumahNusantara/Features/Map/Data/IndonesiaMapData.swift"
OUT = ROOT / "RumahNusantara/Features/Map/Data/IndonesiaProvinceData.swift"

src = DATA.read_text()
main = {m.group(1): m.group(2) for m in re.finditer(r'"([a-z-]+)": Layers\(\s*main: "([^"]*)"', src)}

def flatten(d):
    toks = d.split(); i = 0; cmd = None; cur = None; start = None; subs = []; pts = []
    f = lambda k: float(toks[i + k])
    while i < len(toks):
        t = toks[i]
        if t.isalpha():
            cmd = t; i += 1
            if cmd == "Z" and pts: subs.append(pts); pts = []
            continue
        if cmd == "M":
            if pts: subs.append(pts)
            cur = (f(0), f(1)); pts = [cur]; i += 2; cmd = "L"
        elif cmd == "L":
            cur = (f(0), f(1)); pts.append(cur); i += 2
        elif cmd == "C":
            p0 = np.array(cur); p1 = np.array((f(0), f(1))); p2 = np.array((f(2), f(3))); p3 = np.array((f(4), f(5)))
            for s in np.linspace(0.125, 1, 8):
                q = (1-s)**3*p0 + 3*(1-s)**2*s*p1 + 3*(1-s)*s**2*p2 + s**3*p3
                pts.append((q[0], q[1]))
            cur = (f(4), f(5)); i += 6
        else: i += 1
    if pts: subs.append(pts)
    return subs

def inside_points(subs, step=5):
    allp = np.array([p for s in subs for p in s])
    x0, y0 = allp.min(0); x1, y1 = allp.max(0)
    gx, gy = np.meshgrid(np.arange(x0, x1, step), np.arange(y0, y1, step))
    grid = np.c_[gx.ravel(), gy.ravel()]
    mask = np.zeros(len(grid), bool)
    for s in subs:           # tiap subpath = satu daratan; gabungkan (union)
        if len(s) > 3: mask |= MPath(s).contains_points(grid)
    return grid[mask], (x0, y0, x1, y1)

def kmeans(pts, k, seed=7, iters=60):
    rng = np.random.default_rng(seed)
    c = pts[[rng.integers(len(pts))]]
    while len(c) < k:        # k-means++
        d = ((pts[:, None] - c[None]) ** 2).sum(-1).min(1)
        c = np.vstack([c, pts[rng.choice(len(pts), p=d / d.sum())]])
    for _ in range(iters):
        lab = ((pts[:, None] - c[None]) ** 2).sum(-1).argmin(1)
        c = np.array([pts[lab == j].mean(0) if (lab == j).any() else c[j] for j in range(k)])
    lab = ((pts[:, None] - c[None]) ** 2).sum(-1).argmin(1)
    seeds = np.array([pts[lab == j][((pts[lab == j] - c[j]) ** 2).sum(1).argmin()] for j in range(k)])  # medoid
    return seeds

def clip(poly, a, b, c):     # pertahankan a*x+b*y<=c
    out = []
    for i in range(len(poly)):
        p, q = poly[i], poly[(i + 1) % len(poly)]
        fp, fq = a*p[0]+b*p[1]-c, a*q[0]+b*q[1]-c
        if fp <= 0: out.append(p)
        if fp * fq < 0:
            t = fp / (fp - fq); out.append((p[0]+t*(q[0]-p[0]), p[1]+t*(q[1]-p[1])))
    return out

def voronoi(seeds, box):
    cells = []
    for i, s in enumerate(seeds):
        poly = [(box[0], box[1]), (box[2], box[1]), (box[2], box[3]), (box[0], box[3])]
        for j, o in enumerate(seeds):
            if i == j: continue
            m = (s + o) / 2; n = o - s
            poly = clip(poly, n[0], n[1], n @ m)
        cells.append(poly)
    return cells

def picks(seeds, rules):
    """rules: [(nama, fungsi_kunci)], diambil berurutan sebagai argmin; sisanya = nama terakhir."""
    left = list(range(len(seeds))); out = {}
    for name, key in rules[:-1]:
        j = min(left, key=lambda k: key(seeds[k])); out[name] = j; left.remove(j)
    out[rules[-1][0]] = left[0]; return out

def grouped(seeds, sizes, names, axis, perp):
    order = sorted(range(len(seeds)), key=lambda k: seeds[k] @ axis); out = {}; p = 0; n = 0
    for sz in sizes:
        grp = sorted(order[p:p+sz], key=lambda k: seeds[k] @ perp)
        for k in grp: out[names[n]] = k; n += 1
        p += sz
    return out

ax = np.array([0.62, 0.78]); pp = np.array([0.78, -0.62])
SPEC = {
 "sumatera": (8, lambda s: grouped(s, [1,1,2,2,1,1],
     ["Aceh","Sumatera Utara","Sumatera Barat","Riau","Bengkulu","Jambi","Sumatera Selatan","Lampung"], ax, pp)),
 "jawa": (6, lambda s: {n: k for n, k in zip(["Banten","DKI Jakarta","Jawa Barat","Jawa Tengah","DI Yogyakarta","Jawa Timur"], sorted(range(len(s)), key=lambda k: s[k][0]))}),
 "kalimantan": (5, lambda s: picks(s, [("Kalimantan Utara", lambda p: p[1]), ("Kalimantan Barat", lambda p: p[0] + 0.5 * p[1]),
     ("Kalimantan Selatan", lambda p: -p[1]), ("Kalimantan Timur", lambda p: -p[0]), ("Kalimantan Tengah", None)])),
 "sulawesi": (6, lambda s: picks(s, [("Sulawesi Utara", lambda p: p[1]), ("Sulawesi Tenggara", lambda p: -(p[0]+p[1])),
     ("Sulawesi Selatan", lambda p: -p[1]), ("Sulawesi Barat", lambda p: p[0]), ("Gorontalo", lambda p: p[1]), ("Sulawesi Tengah", None)])),
 "bali-nusa-tenggara": (3, lambda s: {n: k for n, k in zip(["Bali","Nusa Tenggara Barat","Nusa Tenggara Timur"], sorted(range(len(s)), key=lambda k: s[k][0]))}),
 "maluku": (2, lambda s: picks(s, [("Maluku Utara", lambda p: p[1]), ("Maluku", None)])),
 "papua": (3, lambda s: picks(s, [("Papua Barat", lambda p: p[0]), ("Papua Selatan", lambda p: -p[1]), ("Papua", None)])),
}
slug = lambda n: n.lower().replace(" ", "-")
fmt = lambda v: re.sub(r"\.0$", "", f"{v:.1f}")
result = {}
for rid, (k, namer) in SPEC.items():
    pts, box = inside_points(flatten(main[rid]))
    seeds = kmeans(pts, k)
    names = namer(seeds)
    pad = 60; bx = (box[0]-pad, box[1]-pad, box[2]+pad, box[3]+pad)
    cells = voronoi(seeds, bx)
    result[rid] = [dict(id=slug(n), name=n, seed=seeds[j].tolist(),
                        poly="M " + " L ".join(f"{fmt(x)} {fmt(y)}" for x, y in cells[j]) + " Z")
                   for n, j in sorted(names.items(), key=lambda kv: kv[1])]

lines = ["// ⚠️ FILE HASIL GENERATE — jangan diedit manual.",
         "// Sumber: Scripts/generate_province_data.py. Batas provinsi bersifat ilustratif (bukan batas resmi).",
         "import CoreGraphics", "", "enum IndonesiaProvinceData {",
         "    struct Province {", "        let id: String", "        let name: String",
         "        /// Sel Voronoi (koordinat viewBox). Dipotong oleh bentuk pulau saat digambar.", "        let cell: String",
         "        /// Titik label/ikon di dalam daratan pulau.", "        let anchor: CGPoint", "    }", "",
         "    static let byRegion: [String: [Province]] = ["]
for rid, provs in result.items():
    lines.append(f'        "{rid}": [')
    for p in provs:
        lines.append(f'            Province(id: "{p["id"]}", name: "{p["name"]}", cell: "{p["poly"]}", anchor: CGPoint(x: {fmt(p["seed"][0])}, y: {fmt(p["seed"][1])})),')
    lines.append("        ],")
lines += ["    ]", "}", ""]
OUT.write_text("\n".join(lines))
json.dump({r: {"main": main[r], "provs": v} for r, v in result.items()}, open("/home/claude/prev/prov.json", "w"))
print("ok", OUT.stat().st_size // 1024, "KB", {r: len(v) for r, v in result.items()})
