import XCTest
@testable import Codenotch

final class NotchWowbaePatchesTests: XCTestCase {
    func testHidesSolidWhenTransparentEnabled() {
        XCTAssertTrue(
            NotchWowbaePatches.hidesSolidNotchFill(glassy: false, dock: false, drawsMergedNotch: false)
        )
    }

    func testMergedNotchStillHidesWhenFlagOffButMerged() {
        XCTAssertTrue(
            NotchWowbaePatches.hidesSolidNotchFill(glassy: false, dock: false, drawsMergedNotch: true)
        )
    }
}