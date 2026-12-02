#!/usr/bin/env python3
"""Membuat Resources/Data/highlights.json: 1 wisata + 1 kuliner per pulau.
Kuliner diambil apa adanya dari dataset_kuliner_indonesia.csv (nama + provinsi); wisata ditulis manual di bawah."""
import csv, json, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
rows = list(csv.DictReader(open(ROOT / "Scripts/dataset_kuliner_indonesia.csv", encoding="utf-8-sig")))

PICKS = [  # (regionID, provinceID, nama kuliner di CSV, wisata)
 ("sumatera", "jambi", "Gulai Tepek Ikan", dict(name="Kompleks Candi Muarojambi", location="Kabupaten Muaro Jambi, Jambi", kategori="Wisata budaya",
   description="Kompleks percandian Buddha di tepi Sungai Batanghari, termasuk yang terluas di Asia Tenggara. Enak dijelajahi dengan sepeda di antara candi, kanal kuno, dan kebun warga.")),
 ("jawa", "jawa-barat", "Sate Maranggi", dict(name="Situs Megalitik Gunung Padang", location="Cianjur, Jawa Barat", kategori="Wisata budaya",
   description="Situs punden berundak megalitik di puncak bukit dengan susunan batu kolom. Dicapai lewat ratusan anak tangga, dengan pemandangan perbukitan di sekelilingnya.")),
 ("kalimantan", "kalimantan-barat", "Bubur Pedas", dict(name="Danau Sentarum", location="Kapuas Hulu, Kalimantan Barat", kategori="Wisata alam",
   description="Lahan basah danau musiman yang menggenang saat hujan dan menyusut saat kemarau. Warganya hidup di rumah lanting dan memanen madu hutan Sentarum.")),
 ("sulawesi", "sulawesi-tengah", "Kaledo", dict(name="Kepulauan Togean", location="Tojo Una-Una, Sulawesi Tengah", kategori="Wisata alam",
   description="Gugusan pulau di Teluk Tomini dengan terumbu karang yang kaya dan komunitas Bajau yang hidup di atas laut.")),
 ("bali-nusa-tenggara", "nusa-tenggara-timur", "Se'i Sapi", dict(name="Desa Adat Wae Rebo", location="Manggarai, Nusa Tenggara Timur", kategori="Wisata budaya",
   description="Desa adat di pegunungan dengan rumah kerucut Mbaru Niang. Pengunjung tiba lewat trekking beberapa jam dan menginap bersama warga.")),
 ("maluku", "maluku", "Kohu-Kohu", dict(name="Banda Neira", location="Kepulauan Banda, Maluku", kategori="Wisata sejarah",
   description="Pulau pala yang dulu diperebutkan bangsa Eropa. Jelajahi Benteng Belgica, rumah-rumah kolonial, dan kebun pala.")),
 ("papua", "papua", "Papeda", dict(name="Danau Sentani", location="Jayapura, Papua", kategori="Wisata alam & budaya",
   description="Danau luas dengan pulau-pulau kecil dan kampung di tepinya. Kampung Asei dikenal lewat lukisan kulit kayu, dan Festival Danau Sentani digelar rutin.")),
]
out = []
for region, prov, dish, wisata in PICKS:
    r = next(x for x in rows if x["nama"] == dish)
    out.append(dict(regionID=region, provinceID=prov, wisata=wisata, kuliner=dict(
        name=r["nama"], daerah=r["daerah"], provinsi=r["provinsi"], bahanUtama=r["bahan_utama"],
        kepedasan=r["tingkat_kepedasan"], diet=r["kategori_diet"], description=r["deskripsi"])))
(ROOT / "RumahNusantara/Resources/Data/highlights.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
print("ok", len(out))
