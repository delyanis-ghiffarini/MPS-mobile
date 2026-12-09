import XCTest
@testable import RumahNusantara

final class HighlightTests: XCTestCase {
    func testEveryRegionHasHighlightWithValidDestination() {
        let highlights = HighlightRepository.load()
        XCTAssertEqual(highlights.count, RegionCatalog.all.count, "highlights.json belum masuk bundle atau jumlahnya salah")
        for region in RegionCatalog.all {
            guard let highlight = highlights[region.id] else { return XCTFail("Highlight hilang: \(region.id)") }
            guard let destination = highlight.destination else { return XCTFail("Destinasi hilang: \(highlight.destinationID)") }
            XCTAssertEqual(destination.regionID, region.id)
            XCTAssertTrue(
                MapGeometry.provinces(for: region.id).contains { $0.id == destination.provinceID },
                "provinceID \(destination.provinceID) tidak ada di \(region.id)"
            )
            XCTAssertFalse(highlight.kuliner.name.isEmpty)
        }
    }

    func testEveryIslandHasProvinceCells() {
        for region in RegionCatalog.all {
            XCTAssertGreaterThanOrEqual(MapGeometry.provinces(for: region.id).count, 2, region.id)
        }
    }

    func testAnchorsLieInsideTheirIsland() {
        for region in RegionCatalog.all {
            guard let island = MapGeometry.geometry(for: region.id)?.main else { return XCTFail(region.id) }
            for province in MapGeometry.provinces(for: region.id) {
                XCTAssertTrue(island.contains(province.anchor), "\(province.name) jatuh di luar \(region.name)")
            }
        }
    }
}
