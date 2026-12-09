import XCTest
@testable import RumahNusantara

final class DestinationTests: XCTestCase {
    func testCatalogLoadsAndIsConsistent() {
        let all = DestinationCatalog.all
        XCTAssertEqual(Set(all.map(\.id)).count, all.count, "ID destinasi harus unik")
        for destination in all {
            XCTAssertTrue(RegionCatalog.all.contains { $0.id == destination.regionID }, destination.id)
            XCTAssertTrue(
                IndonesiaProvinceData.byRegion[destination.regionID]?.contains { $0.id == destination.provinceID } == true,
                "\(destination.id): provinceID tidak ditemukan"
            )
            XCTAssertTrue((-11.0...6.0).contains(destination.coordinate.lat), destination.id)
            XCTAssertTrue((95.0...141.0).contains(destination.coordinate.lon), destination.id)
            XCTAssertNotNil(destination.googleMapsURL)
        }
    }
}
