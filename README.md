# Rumah Nusantara (iOS · SwiftUI · iOS 17+)

Tiga halaman pertama: **Login**, **Register**, **Home / Explore** (klik pulau → zoom ke provinsi → ikon → 1 wisata + 1 kuliner) — memakai design system *Nusantara Wanderer* (cozy retro pixel-art RPG).
Tanpa library pihak ketiga.

## Menjalankan

```bash
brew install xcodegen
xcodegen generate          # membuat RumahNusantara.xcodeproj dari project.yml
open RumahNusantara.xcodeproj
```

**Font (opsional tapi disarankan):** taruh `SpaceMono-Bold.ttf` dan `NunitoSans-Regular.ttf` (Google Fonts) ke
`RumahNusantara/Resources/Fonts/`. Font didaftarkan otomatis saat app mulai (`FontRegistrar`).
Tanpa file itu, UI memakai monospaced/system sebagai cadangan.

## Struktur folder

```
RumahNusantara/
├── project.yml                      XcodeGen (satu berkas, tanpa konflik pbxproj)
├── Scripts/
│   ├── generate_map_data.py         SVG → IndonesiaMapData.swift
│   ├── generate_province_data.py    pembagian provinsi ilustratif per pulau → IndonesiaProvinceData.swift
│   ├── generate_highlights.py       CSV kuliner + wisata → Resources/Data/highlights.json
│   ├── generate_destinations.py     destinasi → Resources/Data/destinations.json (koordinat PERKIRAAN)
│   └── dataset_kuliner_indonesia.csv
    ├── indonesia-map-color.svg      sumber peta
├── RumahNusantara/
│   ├── App/                         RumahNusantaraApp, RootView (gerbang login → Home)
│   ├── Core/                        dipakai lintas fitur, tanpa logika fitur
│   │   ├── DesignSystem/
│   │   │   ├── Theme/               PixelPalette, PixelTypography, Spacing
│   │   │   ├── Components/          PixelButton, PixelFrame, PixelTextField, PixelDialogBox,
│   │   │   │                        PixelBadge/Chip, PixelProgressBar, QuestLogCard, PixelBanner
│   │   │   └── Layout/              FlowLayout
│   │   ├── Security/                PasswordHasher (PBKDF2-HMAC-SHA256)
│   │   ├── Storage/                 SecureStorage, KeychainStorage, InMemorySecureStorage
│   │   ├── Fonts/                   FontRegistrar
│   │   └── Extensions/
│   ├── Features/
│   │   ├── Auth/                    Models · Services (AuthService, LocalAuthService) · Stores (SessionStore)
│   │   │                            Validation · ViewModels · Views (AuthFlow, Login, Register)
│   │   ├── Map/                     Models (Region, RegionCatalog) · Data (hasil generate)
│   │   │                            Geometry (SVGPathParser, MapGeometry) · Views (peta interaktif)
│   │   ├── Home/                    Views (HomeView, RegionQuestCard, HighlightSheet)
│   │   ├── Destination/             Models · Views (DestinationDetailView, DestinationImage)
│   │   ├── Bookmarks/               BookmarkStore (UserDefaults)
│   │   └── Profile/                 ProfileView (akun + bookmark + keluar)
│   └── Resources/                   Assets.xcassets, Fonts/, Data/highlights.json
└── RumahNusantaraTests/             Validator, PasswordHasher, LocalAuthService, MapGeometry
```

## Alur (sesuai flowchart)

`RootView` → belum login: `AuthFlowView` (Login ⇄ Register) · sudah login / daftar berhasil: `HomeView`.
Daftar berhasil langsung membuka sesi, tanpa kembali ke Login.

## Catatan desain

- **Login memakai protokol `AuthService`** — ganti `LocalAuthService` dengan Supabase/Firebase tanpa menyentuh View.
- **Peta**: SVG dikonversi sekali (skrip Python) ke string path M/L/C/Z → `SVGPathParser` → `Path` SwiftUI. Zoom/geser/tap
  dihitung manual (transformasi dibalik) lalu di-hit-test ke path wilayah; pulau kecil punya area sentuh toleran.
- Warna peta diganti ke palet pastel desain; laut memakai `pastel-sky`. Wilayah ke-5…7 memakai token turunan
  (`primary-fixed-dim`, `secondary-fixed-dim`, `surface`).
- Mode gelap dimatikan (`UIUserInterfaceStyle: Light`) karena palet krem hanya didefinisikan untuk tema terang.
- **Batas provinsi bersifat ilustratif**: SVG hanya punya level pulau, jadi provinsi dibuat dengan membagi bentuk pulau
  (Voronoi) lalu dipotong mengikuti pulau. Untuk batas resmi, ganti langkah itu dengan GeoJSON provinsi yang disederhanakan.
- **Wisata ditulis manual** di `generate_highlights.py` (kuliner diambil dari CSV). Mohon verifikasi sebelum rilis.

## Tanpa Mac? Pakai GitHub Actions

Workflow `.github/workflows/ios.yml` berjalan di runner macOS milik GitHub: `xcodegen generate` → build → unit test.
Buka tab **Actions** untuk melihat error kompilasi/tes, dan unduh artifact **RumahNusantara-xcodeproj**
(project yang sudah jadi) jika teman yang punya Mac ingin membukanya di Xcode.
Aturan: jangan commit `*.xcodeproj` (sudah di `.gitignore`); project selalu dibuat dari `project.yml`.

## Destinasi dan bookmark

- **Alur**: Peta → pulau → ikon → sheet → *Lihat detail ekspedisi* → `DestinationDetailView` (bookmark + tautan Google Maps).
  Tab **Profil** menampilkan info akun dan daftar bookmark, yang membuka halaman detail yang sama.
- **Data wisata**: `destinations.json`. Koordinat PERKIRAAN; jam, tiket, dan teks Pura Ulun Danu Beratan berasal dari desain mockup.
  Verifikasi sebelum rilis. `imageURL` kosong → placeholder piksel; isi URL foto berlisensi untuk menampilkan gambar.
- **Bookmark** disimpan per akun di UserDefaults (`bookmarks.v1.<userID>`).
