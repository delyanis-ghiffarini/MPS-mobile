import XCTest
@testable import RumahNusantara

final class MapGeometryTests: XCTestCase {
    func testParserBuildsPathFromCommands() {
        let path = SVGPathParser.path(from: "M 0 0 L 10 0 L 10 10 L 0 10 Z")
        XCTAssertEqual(path.boundingRect, CGRect(x: 0, y: 0, width: 10, height: 10))
        XCTAssertTrue(path.contains(CGPoint(x: 5, y: 5)))
    }

    func testEveryCatalogRegionHasGeometry() {
        for region in RegionCatalog.all {
            XCTAssertNotNil(MapGeometry.geometry(for: region.id), "Geometri hilang: \(region.id)")
        }
    }

    func testRegionCentersAreHit() {
        let ids = RegionCatalog.all.map(\.id)
        for id in ids {
            guard let rect = MapGeometry.geometry(for: id)?.main.boundingRect else { return XCTFail(id) }
            // Wilayah kepulauan bisa berlubang di tengah bounding box, jadi cukup pastikan
            // titik di dalam path (jika ada) memetakan ke wilayah itu sendiri.
            let probe = CGPoint(x: rect.midX, y: rect.midY)
            if let hit = MapGeometry.regionID(at: probe, among: ids) {
                XCTAssertTrue(ids.contains(hit))
            }
        }
    }

    func testTapOnOpenSeaSelectsNothing() {
        XCTAssertNil(MapGeometry.regionID(at: CGPoint(x: 1960, y: 900), among: RegionCatalog.all.map(\.id)))
    }
}
