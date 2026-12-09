#!/usr/bin/env python3
"""Membuat Resources/Data/highlights.json: 1 kuliner per pulau (diambil apa adanya dari
dataset_kuliner_indonesia.csv) + referensi ke destinasi unggulannya (lihat generate_destinations.py)."""
import csv, json, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
rows = list(csv.DictReader(open(ROOT / "Scripts/dataset_kuliner_indonesia.csv", encoding="utf-8-sig")))

PICKS = [  # (regionID, destinationID, nama kuliner di CSV, provinsi)
 ("sumatera", "candi-muarojambi", "Gulai Tepek Ikan", "Jambi"),
 ("jawa", "gunung-padang", "Sate Maranggi", "Jawa Barat"),
 ("kalimantan", "danau-sentarum", "Bubur Pedas", "Kalimantan Barat"),
 ("sulawesi", "kepulauan-togean", "Kaledo", "Sulawesi Tengah"),
 ("bali-nusa-tenggara", "pura-ulun-danu-beratan", "Betutu", "Bali"),
 ("maluku", "banda-neira", "Kohu-Kohu", "Maluku"),
 ("papua", "danau-sentani", "Papeda", "Papua"),
]
out = []
for region, dest, dish, prov in PICKS:
    r = next(x for x in rows if x["nama"] == dish and x["provinsi"] == prov)
    out.append(dict(regionID=region, destinationID=dest, kuliner=dict(
        name=r["nama"], daerah=r["daerah"], provinsi=r["provinsi"], bahanUtama=r["bahan_utama"],
        kepedasan=r["tingkat_kepedasan"], diet=r["kategori_diet"], description=r["deskripsi"])))
(ROOT / "RumahNusantara/Resources/Data/highlights.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
print("ok", len(out))
