#!/usr/bin/env python3
"""Mengubah indonesia-map-color.svg menjadi IndonesiaMapData.swift.

Pemakaian (dari root proyek):
    python3 Scripts/generate_map_data.py

Yang dilakukan:
  * membaca tiap <g id="wilayah"> dan mengambil path-nya (utama, detail gelap, detail terang)
  * menerapkan transform SVG  translate(0,949) scale(0.1,-0.1)  ke koordinat
  * menulis koordinat absolut (M, L, C, Z) dalam ruang viewBox 2000x949
  * menghitung contentRect (bounding box semua wilayah + padding)
Grup "judul" (teks) dan latar laut sengaja dibuang; laut digambar SwiftUI memakai palet desain.
"""
import re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "Scripts" / "indonesia-map-color.svg"
OUT = ROOT / "RumahNusantara" / "Features" / "Map" / "Data" / "IndonesiaMapData.swift"

REGIONS = ["sumatera", "jawa", "kalimantan", "sulawesi", "bali-nusa-tenggara", "maluku", "papua"]
TOKEN = re.compile(r"[MLCZ]|-?\d*\.?\d+(?:e-?\d+)?")
VIEW_H, SCALE, PAD = 949, 0.1, 24

svg = SRC.read_text(encoding="utf-8")
xs, ys = [], []

def fmt(v: float) -> str:
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s

def convert(d: str) -> str:
    out, idx = [], 0
    for t in TOKEN.findall(d):
        if t.isalpha():
            out.append(t); idx = 0; continue
        v = float(t)
        if idx % 2 == 0:
            x = v * SCALE; xs.append(x); out.append(fmt(x))
        else:
            y = VIEW_H - v * SCALE; ys.append(y); out.append(fmt(y))
        idx += 1
    return " ".join(out)

entries = []
for rid in REGIONS:
    m = re.search(rf'<g id="{re.escape(rid)}"[^>]*>(.*?)</g>', svg, re.S)
    if not m:
        sys.exit(f"Grup '{rid}' tidak ditemukan")
    paths = [convert(d) for d in re.findall(r'<path[^>]*?\sd="([^"]+)"', m.group(1))]
    layers = paths + [None] * (3 - len(paths))
    entries.append((rid, layers[:3]))

min_x, max_x = max(0, min(xs) - PAD), max(xs) + PAD
min_y, max_y = max(0, min(ys) - PAD), max(ys) + PAD

def lit(p):
    return "nil" if p is None else f'"{p}"'

lines = [
    "// ⚠️ FILE HASIL GENERATE — jangan diedit manual.",
    "// Sumber: Scripts/indonesia-map-color.svg · Skrip: Scripts/generate_map_data.py",
    "import CoreGraphics",
    "",
    "enum IndonesiaMapData {",
    "    /// Tiga lapisan per wilayah: bentuk utama, detail gelap (landmark), detail terang.",
    "    struct Layers {",
    "        let main: String",
    "        let dark: String?",
    "        let light: String?",
    "    }",
    "",
    f"    /// Area peta yang dipakai (ruang koordinat viewBox 2000×949) setelah dipangkas.",
    f"    static let contentRect = CGRect(x: {fmt(min_x)}, y: {fmt(min_y)}, width: {fmt(max_x-min_x)}, height: {fmt(max_y-min_y)})",
    "",
    "    static let layers: [String: Layers] = [",
]
for rid, (main, dark, light) in entries:
    lines.append(f'        "{rid}": Layers(')
    lines.append(f"            main: {lit(main)},")
    lines.append(f"            dark: {lit(dark)},")
    lines.append(f"            light: {lit(light)}")
    lines.append("        ),")
lines += ["    ]", "}", ""]
OUT.write_text("\n".join(lines), encoding="utf-8")
print("Ditulis:", OUT, f"({OUT.stat().st_size/1024:.0f} KB)")
print("contentRect:", fmt(min_x), fmt(min_y), fmt(max_x-min_x), fmt(max_y-min_y))
