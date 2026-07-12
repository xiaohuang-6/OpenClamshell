import CoreGraphics
import Darwin
import Foundation
import IOKit
import OpenClamshellCore

enum DisplayControlError: LocalizedError {
  case noExternalDisplay
  case noBuiltInDisplay
  case privateAPIUnavailable
  case configurationStartFailed(CGError)
  case configurationChangeFailed(CGDirectDisplayID, CGError)
  case configurationCommitFailed(CGError)
  case restoreFailed

  var errorDescription: String? {
    switch self {
    case .noExternalDisplay:
      return
        "No physically connected external display was detected. The built-in display was left on."
    case .noBuiltInDisplay:
      return "No online built-in display was found."
    case .privateAPIUnavailable:
      return
        "The required CoreGraphics display-enable function is unavailable on this macOS version."
    case .configurationStartFailed(let error):
      return "Unable to begin display configuration (CGError \(error.rawValue))."
    case .configurationChangeFailed(let displayID, let error):
      return "Unable to change display \(displayID) (CGError \(error.rawValue))."
    case .configurationCommitFailed(let error):
      return "Unable to commit display configuration (CGError \(error.rawValue))."
    case .restoreFailed:
      return "The restore request completed, but the built-in display did not come online."
    }
  }
}

struct DisplayInventory {
  let onlineIDs: [CGDirectDisplayID]
  let builtInIDs: [CGDirectDisplayID]
  let externalIDs: [CGDirectDisplayID]

  static func current() -> DisplayInventory {
    var displays = [CGDirectDisplayID](repeating: 0, count: 32)
    var count: UInt32 = 0
    let result = displays.withUnsafeMutableBufferPointer { buffer in
      CGGetOnlineDisplayList(UInt32(buffer.count), buffer.baseAddress, &count)
    }

    guard result == .success else {
      return DisplayInventory(onlineIDs: [], builtInIDs: [], externalIDs: [])
    }

    let online = Array(displays.prefix(Int(count)))
    return DisplayInventory(
      onlineIDs: online,
      builtInIDs: online.filter { CGDisplayIsBuiltin($0) != 0 },
      externalIDs: online.filter { CGDisplayIsBuiltin($0) == 0 }
    )
  }
}

enum PhysicalDisplayProbe {
  private static let transportClasses = [
    "IOPortTransportStateDisplayPort",
    "IOPortTransportStateHDMI",
  ]

  static func externalConnected() -> Bool {
    transportClasses.contains(where: hasActiveSink)
  }

  private static func hasActiveSink(className: String) -> Bool {
    guard let matching = IOServiceMatching(className) else {
      return false
    }

    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS
    else {
      return false
    }
    defer { IOObjectRelease(iterator) }

    while true {
      let service = IOIteratorNext(iterator)
      guard service != 0 else { break }
      defer { IOObjectRelease(service) }

      let hpd = property(service, key: "HPD_StateDescription") as? String
      let active = property(service, key: "Active") as? Bool
      if hpd == "High" && active == true {
        return true
      }
    }
    return false
  }

  private static func property(_ service: io_registry_entry_t, key: String) -> AnyObject? {
    guard
      let value = IORegistryEntryCreateCFProperty(
        service,
        key as CFString,
        kCFAllocatorDefault,
        0
      )
    else {
      return nil
    }
    return value.takeRetainedValue()
  }
}

final class DisplayController {
  private typealias ConfigureDisplayEnabled =
    @convention(c) (
      CGDisplayConfigRef?,
      CGDirectDisplayID,
      Bool
    ) -> CGError

  private let frameworkHandle: UnsafeMutableRawPointer?
  private let configureDisplayEnabled: ConfigureDisplayEnabled?

  init() {
    frameworkHandle = dlopen(
      "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics",
      RTLD_LAZY
    )
    if let frameworkHandle, let symbol = dlsym(frameworkHandle, "CGSConfigureDisplayEnabled") {
      configureDisplayEnabled = unsafeBitCast(symbol, to: ConfigureDisplayEnabled.self)
    } else {
      configureDisplayEnabled = nil
    }
  }

  deinit {
    if let frameworkHandle {
      dlclose(frameworkHandle)
    }
  }

  func snapshot() -> DisplaySnapshot {
    let inventory = DisplayInventory.current()
    return DisplaySnapshot(
      builtInOnline: inventory.builtInIDs.count,
      coreGraphicsExternalOnline: inventory.externalIDs.count,
      physicalExternalConnected: PhysicalDisplayProbe.externalConnected()
    )
  }

  func disableBuiltIn() throws {
    let inventory = DisplayInventory.current()
    guard !inventory.externalIDs.isEmpty, PhysicalDisplayProbe.externalConnected() else {
      throw DisplayControlError.noExternalDisplay
    }
    guard !inventory.builtInIDs.isEmpty else {
      return
    }

    try apply(enabled: false, to: inventory.builtInIDs)
  }

  func restoreBuiltIn() throws {
    if !DisplayInventory.current().builtInIDs.isEmpty {
      return
    }
    guard let configureDisplayEnabled else {
      throw DisplayControlError.privateAPIUnavailable
    }

    // Disabled displays disappear from CGGetOnlineDisplayList. Trying the
    // small CGDirectDisplayID range is the established recovery workaround.
    for candidateID in CGDirectDisplayID(1)...CGDirectDisplayID(32) {
      var configuration: CGDisplayConfigRef?
      guard CGBeginDisplayConfiguration(&configuration) == .success else {
        continue
      }
      let result = configureDisplayEnabled(configuration, candidateID, true)
      if result == .success {
        _ = CGCompleteDisplayConfiguration(configuration, .forAppOnly)
      } else {
        _ = CGCancelDisplayConfiguration(configuration)
      }
    }

    Thread.sleep(forTimeInterval: 0.75)
    guard !DisplayInventory.current().builtInIDs.isEmpty else {
      throw DisplayControlError.restoreFailed
    }
  }

  private func apply(enabled: Bool, to displayIDs: [CGDirectDisplayID]) throws {
    guard let configureDisplayEnabled else {
      throw DisplayControlError.privateAPIUnavailable
    }

    var configuration: CGDisplayConfigRef?
    let beginResult = CGBeginDisplayConfiguration(&configuration)
    guard beginResult == .success else {
      throw DisplayControlError.configurationStartFailed(beginResult)
    }

    for displayID in displayIDs {
      let result = configureDisplayEnabled(configuration, displayID, enabled)
      guard result == .success else {
        _ = CGCancelDisplayConfiguration(configuration)
        throw DisplayControlError.configurationChangeFailed(displayID, result)
      }
    }

    let commitResult = CGCompleteDisplayConfiguration(configuration, .forAppOnly)
    guard commitResult == .success else {
      throw DisplayControlError.configurationCommitFailed(commitResult)
    }
  }
}
