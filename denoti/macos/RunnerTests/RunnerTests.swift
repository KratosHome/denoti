import Foundation
import XCTest
@testable import Denoti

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
