import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import Denoti

final class SupportScreenshotTests: XCTestCase {
  private func fixture(width: Int, height: Int, type: UTType = .jpeg) throws -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    addTeardownBlock { try FileManager.default.removeItem(at: url) }
    let context = try XCTUnwrap(CGContext(
      data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
    if type == .png {
      // High entropy forces the encoder's smaller second pass.
      arc4random_buf(try XCTUnwrap(context.data), context.bytesPerRow * height)
    }
    let image = try XCTUnwrap(context.makeImage())
    let destination = try XCTUnwrap(CGImageDestinationCreateWithURL(
      url as CFURL, type.identifier as CFString, 1, nil))
    let metadata: [CFString: Any] = [
      kCGImagePropertyOrientation: 6,
      kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 50, kCGImagePropertyGPSLatitudeRef: "N"],
      kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFArtist: "Private author"],
    ]
    CGImageDestinationAddImage(destination, image, metadata as CFDictionary)
    XCTAssertTrue(CGImageDestinationFinalize(destination))
    return url
  }

  func testLargePngFitsUploadWithoutChangingOriginal() throws {
    let url = try fixture(width: 2400, height: 2400, type: .png)
    let original = try Data(contentsOf: url)
    XCTAssertGreaterThan(original.count, 2 * 1024 * 1024)
    let jpeg = try SupportScreenshotImage.prepare(url)
    XCTAssertLessThanOrEqual(jpeg.count, 2 * 1024 * 1024)
    let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
    XCTAssertEqual(CGImageSourceGetType(source) as String?, UTType.jpeg.identifier)
    XCTAssertEqual(try Data(contentsOf: url), original)
  }

  func testNormalizesOrientationAndRemovesPrivateMetadata() throws {
    let url = try fixture(width: 3000, height: 1500)
    let original = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
    let before = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(original, 0, nil) as? [CFString: Any])
    XCTAssertNotNil(before[kCGImagePropertyGPSDictionary])
    let jpeg = try SupportScreenshotImage.prepare(url)
    XCTAssertLessThanOrEqual(jpeg.count, 2 * 1024 * 1024)
    let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
    XCTAssertEqual(CGImageSourceGetType(source) as String?, UTType.jpeg.identifier)
    let info = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
    XCTAssertEqual(info[kCGImagePropertyPixelWidth] as? Int, 1280)
    XCTAssertEqual(info[kCGImagePropertyPixelHeight] as? Int, 2560)
    XCTAssertNil(info[kCGImagePropertyGPSDictionary])
    XCTAssertNil(jpeg.range(of: Data("Private author".utf8)))
  }

  func testRejectsExcessiveAspectRatioAndUnreadableImages() throws {
    let url = try fixture(width: 210, height: 10)
    XCTAssertThrowsError(try SupportScreenshotImage.prepare(url))
    try Data("invalid".utf8).write(to: url)
    XCTAssertThrowsError(try SupportScreenshotImage.prepare(url))
  }
}

final class GoogleWebAuthTests: XCTestCase {
  private let state = String(repeating: "s", count: 43)
  private let code = String(repeating: "a", count: 41) + "-_"

  private func callback(_ result: String) -> Result<String, WebAuthFailure> {
    let raw = "app.denoti.journal:/auth/callback?state=\(state)&\(result)"
    return GoogleWebAuth.callback(URL(string: raw), state: state)
  }

  func testAcceptsOnlyAnEmptyTrailingFragment() {
    for suffix in ["", "#"] {
      XCTAssertEqual(callback("code=\(code)\(suffix)"), .success(code))
      XCTAssertEqual(callback("error=access_denied\(suffix)"), .failure(.cancelled))
      XCTAssertEqual(callback("error=invalid_login\(suffix)"), .failure(.providerRejected))
    }
  }

  func testRejectsNonemptyFragmentsAndExtraFields() {
    for suffix in ["#x", "##", "#code=other", "%23", "&code=\(code)#", "&extra=#"] {
      if case .success = callback("code=\(code)\(suffix)") {
        XCTFail("Unexpected callback accepted")
      }
    }
    XCTAssertEqual(callback("error=access_denied#x"), .failure(.callbackFragment))
    XCTAssertEqual(callback("code=short#"), .failure(.callbackCode))
  }

  func testEmptyFragmentStillRequiresTheExpectedStateAndAddress() {
    let query = "?state=\(state)&code=\(code)#"
    let url = URL(string: "app.denoti.journal:/auth/callback" + query)
    XCTAssertEqual(GoogleWebAuth.callback(url, state: code), .failure(.callbackState))
    let other = URL(string: "app.denoti.journal://auth/callback" + query)
    XCTAssertEqual(GoogleWebAuth.callback(other, state: state), .failure(.callbackAddress))
  }
}
