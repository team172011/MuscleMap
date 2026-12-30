import XCTest
import SwiftUI
@testable import MuscleMap

final class BodyViewStyleTests: XCTestCase {

    func testDefaultStyle() {
        let style = BodyViewStyle.default
        XCTAssertEqual(style.strokeWidth, 0)
        XCTAssertEqual(style.selectionStrokeWidth, 2)
    }

    @MainActor
    func testPartGrowthNarrowsGapsWithoutClosingThem() throws {
        XCTAssertEqual(BodyViewStyle.default.partGrowth, 0)
        for gender in BodyGender.allCases {
            for side in BodySide.allCases {
                let plain = try coverage(BodyViewStyle(), gender, side)
                let grown = try coverage(BodyViewStyle(partGrowth: 4, partGap: 3), gender, side)
                let closed = try coverage(BodyViewStyle(partGrowth: 4, partGap: 0), gender, side)
                XCTAssertGreaterThan(grown, plain * 1.04, "\(gender) \(side)")
                XCTAssertGreaterThan(closed, grown * 1.01, "\(gender) \(side)")
            }
        }
    }

    /// Sum of the opacity of all pixels.
    @MainActor
    private func coverage(_ style: BodyViewStyle, _ gender: BodyGender, _ side: BodySide) throws -> Double {
        let renderer = ImageRenderer(content: BodyView(gender: gender, side: side, style: style).frame(width: 400, height: 800))
        let image = try XCTUnwrap(renderer.cgImage)
        var data = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try XCTUnwrap(CGContext(data: &data, width: image.width, height: image.height, bitsPerComponent: 8,
                                              bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return stride(from: 3, to: data.count, by: 4).reduce(0) { $0 + Double(data[$1]) }
    }

    func testMinimalStyle() {
        let style = BodyViewStyle.minimal
        XCTAssertEqual(style.strokeWidth, 0.5)
        XCTAssertEqual(style.selectionStrokeWidth, 1.5)
    }

    func testNeonStyle() {
        let style = BodyViewStyle.neon
        XCTAssertEqual(style.strokeWidth, 0.5)
        XCTAssertEqual(style.selectionStrokeWidth, 2)
        XCTAssertEqual(style.shadowRadius, 8)
    }

    func testMedicalStyle() {
        let style = BodyViewStyle.medical
        XCTAssertEqual(style.strokeWidth, 0.5)
        XCTAssertEqual(style.selectionStrokeWidth, 2)
    }

    func testCustomStyle() {
        let style = BodyViewStyle(
            defaultFillColor: .blue,
            strokeColor: .white,
            strokeWidth: 3,
            selectionColor: .yellow,
            selectionStrokeColor: .yellow,
            selectionStrokeWidth: 4,
            headColor: .gray,
            hairColor: .black
        )
        XCTAssertEqual(style.strokeWidth, 3)
        XCTAssertEqual(style.selectionStrokeWidth, 4)
    }

    // MARK: - Shadow Properties

    func testDefaultStyleShadow() {
        let style = BodyViewStyle.default
        XCTAssertEqual(style.shadowRadius, 0)
        XCTAssertEqual(style.shadowOffset, .zero)
    }

    func testMinimalStyleShadow() {
        let style = BodyViewStyle.minimal
        XCTAssertEqual(style.shadowRadius, 0)
    }

    func testNeonStyleShadow() {
        let style = BodyViewStyle.neon
        XCTAssertEqual(style.shadowRadius, 8)
        // shadowColor is cyan with opacity - just check radius is set
        XCTAssertGreaterThan(style.shadowRadius, 0)
    }

    func testMedicalStyleShadow() {
        let style = BodyViewStyle.medical
        XCTAssertEqual(style.shadowRadius, 0)
    }

    func testCustomShadowStyle() {
        let style = BodyViewStyle(
            shadowColor: .purple,
            shadowRadius: 12,
            shadowOffset: CGSize(width: 2, height: 4)
        )
        XCTAssertEqual(style.shadowRadius, 12)
        XCTAssertEqual(style.shadowOffset, CGSize(width: 2, height: 4))
    }
}
