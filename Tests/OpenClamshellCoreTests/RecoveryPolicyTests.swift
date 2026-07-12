import OpenClamshellCore
import XCTest

final class RecoveryPolicyTests: XCTestCase {
  func testRestoresWhenNoPhysicalExternalAndBuiltInIsDisabled() {
    let snapshot = DisplaySnapshot(
      builtInOnline: 0,
      coreGraphicsExternalOnline: 1,
      physicalExternalConnected: false
    )

    XCTAssertEqual(RecoveryPolicy.action(for: snapshot), .restoreBuiltIn)
  }

  func testIgnoresCoreGraphicsGhostDisplay() {
    let snapshot = DisplaySnapshot(
      builtInOnline: 0,
      coreGraphicsExternalOnline: 3,
      physicalExternalConnected: false
    )

    XCTAssertEqual(RecoveryPolicy.action(for: snapshot), .restoreBuiltIn)
  }

  func testDoesNotRestoreWhileExternalIsPhysicallyConnected() {
    let snapshot = DisplaySnapshot(
      builtInOnline: 0,
      coreGraphicsExternalOnline: 1,
      physicalExternalConnected: true
    )

    XCTAssertEqual(RecoveryPolicy.action(for: snapshot), .none)
  }

  func testDoesNothingWhenBuiltInIsAlreadyOnline() {
    let snapshot = DisplaySnapshot(
      builtInOnline: 1,
      coreGraphicsExternalOnline: 0,
      physicalExternalConnected: false
    )

    XCTAssertEqual(RecoveryPolicy.action(for: snapshot), .none)
  }
}
