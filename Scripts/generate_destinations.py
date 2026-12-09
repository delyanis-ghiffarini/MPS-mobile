#!/usr/bin/env python3
"""Membuat Resources/Data/destinations.json (1 destinasi unggulan per pulau).
⚠️ Koordinat bersifat PERKIRAAN dan info tiket/jam di Pura Ulun Danu Beratan berasal dari desain mockup — verifikasi sebelum rilis."""
import json, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent

def d(id, region, prov, name, location, kategori, tags, summary, about, lat, lon, stamp, lore=None, elevation=None,
      essentials=None, nearby=None):
    return dict(id=id, regionID=region, provinceID=prov, name=name, location=location, kategori=kategori,
                tags=[dict(label=l, tone=t) for l, t in tags], summary=summary, about=about, lore=lore, elevation=elevation,
                coordinate=dict(lat=lat, lon=lon), essentials=essentials or {}, symbol=stamp[2], nearby=nearby or [])

E = lambda p, s=None: dict(primary=p, secondary=s)
items = [
 d("candi-muarojambi", "sumatera", "jambi", "Kompleks Candi Muarojambi", "Kabupaten Muaro Jambi, Jambi", "Wisata budaya",
   [("Situs Buddha", "sage"), ("Tepi Sungai", "sky")],
   "Kompleks percandian Buddha di tepi Sungai Batanghari, termasuk yang terluas di Asia Tenggara.",
   "Kompleks percandian Buddha di tepi Sungai Batanghari, termasuk yang terluas di Asia Tenggara. Enak dijelajahi dengan sepeda di antara candi, kanal kuno, dan kebun warga.",
   -1.47, 103.07, ("Candi Warisan", "Stupa Batanghari", "building.columns")),
 d("gunung-padang", "jawa", "jawa-barat", "Situs Megalitik Gunung Padang", "Cianjur, Jawa Barat", "Wisata budaya",
   [("Megalitik", "lavender"), ("Pendakian Ringan", "sage")],
   "Situs punden berundak megalitik di puncak bukit dengan susunan batu kolom.",
   "Situs punden berundak megalitik di puncak bukit dengan susunan batu kolom. Dicapai lewat ratusan anak tangga, dengan pemandangan perbukitan di sekelilingnya.",
   -6.993, 107.056, ("Punden Batu", "Teras Megalitik", "mountain.2")),
 d("danau-sentarum", "kalimantan", "kalimantan-barat", "Danau Sentarum", "Kapuas Hulu, Kalimantan Barat", "Wisata alam",
   [("Lahan Basah", "sky"), ("Rumah Lanting", "peach")],
   "Lahan basah danau musiman yang menggenang saat hujan dan menyusut saat kemarau.",
   "Lahan basah danau musiman yang menggenang saat hujan dan menyusut saat kemarau. Warganya hidup di rumah lanting dan memanen madu hutan Sentarum.",
   0.8, 112.1, ("Danau Musiman", "Madu Hutan", "leaf")),
 d("kepulauan-togean", "sulawesi", "sulawesi-tengah", "Kepulauan Togean", "Tojo Una-Una, Sulawesi Tengah", "Wisata alam",
   [("Terumbu Karang", "sky"), ("Komunitas Bajau", "peach")],
   "Gugusan pulau di Teluk Tomini dengan terumbu karang yang kaya dan komunitas Bajau yang hidup di atas laut.",
   "Gugusan pulau di Teluk Tomini dengan terumbu karang yang kaya dan komunitas Bajau yang hidup di atas laut.",
   -0.4, 121.9, ("Karang Tomini", "Rumah Bajau", "water.waves")),
 d("pura-ulun-danu-beratan", "bali-nusa-tenggara", "bali", "Pura Ulun Danu Beratan", "Danau Beratan, Candikuning, Baturiti, Tabanan, Bali", "Wisata budaya",
   [("Cagar Budaya", "sage"), ("Danau Suci", "sky")],
   "Pura air bertingkat meru yang tampak mengapung di Danau Beratan saat air tinggi.",
   "Dibangun pada 1633 pada masa Raja Mengwi, pura air ini dipersembahkan kepada Dewi Danu, dewi sungai dan danau. Berdiri di dataran tinggi dalam kaldera vulkanik Bedugul, menara meru bertingkatnya tampak mengapung di atas danau yang tenang saat air naik.",
   -8.275, 115.167, ("Pura Danau", "Segel Emas", "building.columns"),
   lore="Danau ini menjadi sumber air tawar bagi jaringan irigasi subak Bali yang sudah berusia ratusan tahun.",
   elevation="±1.200 m",
   essentials=dict(hours=E("07:00 – 19:00 WITA", "Buka setiap hari"), fee=E("Rp 40.000", "Rp 75.000 (mancanegara)"),
                   idealVisit=E("Mei – September", "Kabut pagi (06:30)"), access=E("1,5 jam dari Ubud", "Jalan dataran tinggi yang indah")),
   nearby=[dict(name="Terasering Jatiluwih", subtitle="Warisan subak yang hidup", distanceKm=12),
           dict(name="Air Terjun Gitgit", subtitle="Air terjun sejuk pegunungan", distanceKm=18)]),
 d("banda-neira", "maluku", "maluku", "Banda Neira", "Kepulauan Banda, Maluku", "Wisata sejarah",
   [("Pulau Pala", "peach"), ("Benteng", "lavender")],
   "Pulau pala yang dulu diperebutkan bangsa Eropa.",
   "Pulau pala yang dulu diperebutkan bangsa Eropa. Jelajahi Benteng Belgica, rumah-rumah kolonial, dan kebun pala.",
   -4.524, 129.9, ("Pala Banda", "Benteng Belgica", "leaf")),
 d("danau-sentani", "papua", "papua", "Danau Sentani", "Jayapura, Papua", "Wisata alam & budaya",
   [("Danau", "sky"), ("Kulit Kayu", "peach")],
   "Danau luas dengan pulau-pulau kecil dan kampung di tepinya.",
   "Danau luas dengan pulau-pulau kecil dan kampung di tepinya. Kampung Asei dikenal lewat lukisan kulit kayu, dan Festival Danau Sentani digelar rutin.",
   -2.6, 140.5, ("Kulit Kayu", "Kampung Asei", "drop")),
]
(ROOT / "RumahNusantara/Resources/Data/destinations.json").write_text(json.dumps(items, ensure_ascii=False, indent=2), encoding="utf-8")
print("ok", len(items))
