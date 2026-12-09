// ⚠️ FILE HASIL GENERATE — jangan diedit manual.
// Sumber: Scripts/generate_province_data.py. Batas provinsi bersifat ilustratif (bukan batas resmi).
import CoreGraphics

enum IndonesiaProvinceData {
    struct Province {
        let id: String
        let name: String
        /// Sel Voronoi (koordinat viewBox). Dipotong oleh bentuk pulau saat digambar.
        let cell: String
        /// Titik label/ikon di dalam daratan pulau.
        let anchor: CGPoint
    }

    static let byRegion: [String: [Province]] = [
        "sumatera": [
            Province(id: "sumatera-selatan", name: "Sumatera Selatan", cell: "M 491 738.9 L 45.3 738.9 L 395.3 533.7 L 430.2 539.2 Z", anchor: CGPoint(x: 395.3, y: 631.1)),
            Province(id: "riau", name: "Riau", cell: "M 603.3 41.1 L 625.7 41.1 L 625.7 89.7 L 355.5 432 L 275.3 418.6 L 275.3 322.2 Z", anchor: CGPoint(x: 330.3, y: 366.1)),
            Province(id: "jambi", name: "Jambi", cell: "M 625.7 89.7 L 625.7 432.1 L 430.2 539.2 L 395.3 533.7 L 355.5 432 Z", anchor: CGPoint(x: 425.3, y: 441.1)),
            Province(id: "aceh", name: "Aceh", cell: "M 15.3 41.1 L 321.1 41.1 L 145.7 297.5 L 15.3 355 Z", anchor: CGPoint(x: 145.3, y: 196.1)),
            Province(id: "sumatera-barat", name: "Sumatera Barat", cell: "M 275.3 322.2 L 275.3 418.6 L 15.3 613.6 L 15.3 355 L 145.7 297.5 Z", anchor: CGPoint(x: 220.3, y: 366.1)),
            Province(id: "lampung", name: "Lampung", cell: "M 625.7 432.1 L 625.7 738.9 L 491 738.9 L 430.2 539.2 Z", anchor: CGPoint(x: 510.3, y: 596.1)),
            Province(id: "sumatera-utara", name: "Sumatera Utara", cell: "M 321.1 41.1 L 603.3 41.1 L 275.3 322.2 L 145.7 297.5 Z", anchor: CGPoint(x: 240.3, y: 261.1)),
            Province(id: "bengkulu", name: "Bengkulu", cell: "M 395.3 533.7 L 45.3 738.9 L 15.3 738.9 L 15.3 613.6 L 275.3 418.6 L 355.5 432 Z", anchor: CGPoint(x: 310.3, y: 486.1)),
        ],
        "jawa": [
            Province(id: "jawa-timur", name: "Jawa Timur", cell: "M 1063.6 530 L 1216 530 L 1216 824.9 L 1060.7 824.9 L 1017 681.4 Z", anchor: CGPoint(x: 1084, y: 695)),
            Province(id: "banten", name: "Banten", cell: "M 499 530 L 693.7 530 L 709.3 824.9 L 499 824.9 Z", anchor: CGPoint(x: 654, y: 680)),
            Province(id: "dki-jakarta", name: "DKI Jakarta", cell: "M 693.7 530 L 815.8 530 L 787.7 824.9 L 709.3 824.9 Z", anchor: CGPoint(x: 749, y: 675)),
            Province(id: "jawa-barat", name: "Jawa Barat", cell: "M 815.8 530 L 862 530 L 913.6 702.1 L 865.6 824.9 L 787.7 824.9 Z", anchor: CGPoint(x: 854, y: 685)),
            Province(id: "jawa-tengah", name: "Jawa Tengah", cell: "M 862 530 L 1063.6 530 L 1017 681.4 L 913.6 702.1 Z", anchor: CGPoint(x: 954, y: 655)),
            Province(id: "di-yogyakarta", name: "DI Yogyakarta", cell: "M 1017 681.4 L 1060.7 824.9 L 865.6 824.9 L 913.6 702.1 Z", anchor: CGPoint(x: 969, y: 730)),
        ],
        "kalimantan": [
            Province(id: "kalimantan-selatan", name: "Kalimantan Selatan", cell: "M 1081.4 612.8 L 778.9 612.8 L 807.1 457.8 L 897.7 364.2 Z", anchor: CGPoint(x: 912.3, y: 504.2)),
            Province(id: "kalimantan-barat", name: "Kalimantan Barat", cell: "M 807.1 457.8 L 778.9 612.8 L 537.3 612.8 L 537.3 298.4 Z", anchor: CGPoint(x: 692.3, y: 464.2)),
            Province(id: "kalimantan-tengah", name: "Kalimantan Tengah", cell: "M 537.3 89.2 L 813.6 89.2 L 905.8 330.6 L 897.7 364.2 L 807.1 457.8 L 537.3 298.4 Z", anchor: CGPoint(x: 757.3, y: 354.2)),
            Province(id: "kalimantan-utara", name: "Kalimantan Utara", cell: "M 813.6 89.2 L 1201 89.2 L 1201 339.2 L 905.8 330.6 Z", anchor: CGPoint(x: 1032.3, y: 249.2)),
            Province(id: "kalimantan-timur", name: "Kalimantan Timur", cell: "M 1201 339.2 L 1201 612.8 L 1081.4 612.8 L 897.7 364.2 L 905.8 330.6 Z", anchor: CGPoint(x: 1027.3, y: 419.2)),
        ],
        "sulawesi": [
            Province(id: "sulawesi-selatan", name: "Sulawesi Selatan", cell: "M 1311 614.5 L 1127 614.5 L 1127 483.5 L 1273.7 465.2 Z", anchor: CGPoint(x: 1232, y: 511)),
            Province(id: "sulawesi-barat", name: "Sulawesi Barat", cell: "M 1273.7 465.2 L 1127 483.5 L 1127 348.6 L 1312.6 387.3 Z", anchor: CGPoint(x: 1222, y: 431)),
            Province(id: "gorontalo", name: "Gorontalo", cell: "M 1358.4 156 L 1474.8 156 L 1474.8 406.8 L 1334.4 376.7 L 1329.5 358.5 Z", anchor: CGPoint(x: 1377, y: 276)),
            Province(id: "sulawesi-utara", name: "Sulawesi Utara", cell: "M 1177.6 156 L 1358.4 156 L 1329.5 358.5 Z", anchor: CGPoint(x: 1307, y: 266)),
            Province(id: "sulawesi-tengah", name: "Sulawesi Tengah", cell: "M 1127 156 L 1177.6 156 L 1329.5 358.5 L 1334.4 376.7 L 1312.6 387.3 L 1127 348.6 Z", anchor: CGPoint(x: 1247, y: 311)),
            Province(id: "sulawesi-tenggara", name: "Sulawesi Tenggara", cell: "M 1474.8 406.8 L 1474.8 614.5 L 1311 614.5 L 1273.7 465.2 L 1312.6 387.3 L 1334.4 376.7 Z", anchor: CGPoint(x: 1332, y: 486)),
        ],
        "bali-nusa-tenggara": [
            Province(id: "nusa-tenggara-barat", name: "Nusa Tenggara Barat", cell: "M 1408.1 572.9 L 1454.8 572.9 L 1498.1 890.4 L 1298.2 890.4 Z", anchor: CGPoint(x: 1422, y: 742.9)),
            Province(id: "nusa-tenggara-timur", name: "Nusa Tenggara Timur", cell: "M 1454.8 572.9 L 1635.2 572.9 L 1635.2 890.4 L 1498.1 890.4 Z", anchor: CGPoint(x: 1532, y: 727.9)),
            Province(id: "bali", name: "Bali", cell: "M 1107 572.9 L 1408.1 572.9 L 1298.2 890.4 L 1107 890.4 Z", anchor: CGPoint(x: 1292, y: 697.9)),
        ],
        "maluku": [
            Province(id: "maluku", name: "Maluku", cell: "M 1629 390.8 L 1629 577.9 L 1365.2 577.9 L 1365.2 357.8 Z", anchor: CGPoint(x: 1490.2, y: 454.7)),
            Province(id: "maluku-utara", name: "Maluku Utara", cell: "M 1365.2 159.7 L 1629 159.7 L 1629 390.8 L 1365.2 357.8 Z", anchor: CGPoint(x: 1510.2, y: 294.7)),
        ],
        "papua": [
            Province(id: "papua-selatan", name: "Papua Selatan", cell: "M 1971.6 561.9 L 1971.6 779.7 L 1488 779.7 L 1488 747.5 L 1742.6 529.2 Z", anchor: CGPoint(x: 1823, y: 612.1)),
            Province(id: "papua-barat", name: "Papua Barat", cell: "M 1488 272.1 L 1795.6 272.1 L 1742.6 529.2 L 1488 747.5 Z", anchor: CGPoint(x: 1673, y: 437.1)),
            Province(id: "papua", name: "Papua", cell: "M 1795.6 272.1 L 1971.6 272.1 L 1971.6 561.9 L 1742.6 529.2 Z", anchor: CGPoint(x: 1843, y: 472.1)),
        ],
    ]
}
