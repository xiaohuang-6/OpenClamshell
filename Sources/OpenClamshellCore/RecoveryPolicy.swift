public struct DisplaySnapshot: Equatable, Sendable {
  public let builtInOnline: Int
  public let coreGraphicsExternalOnline: Int
  public let physicalExternalConnected: Bool

  public init(
    builtInOnline: Int,
    coreGraphicsExternalOnline: Int,
    physicalExternalConnected: Bool
  ) {
    self.builtInOnline = builtInOnline
    self.coreGraphicsExternalOnline = coreGraphicsExternalOnline
    self.physicalExternalConnected = physicalExternalConnected
  }
}

public enum RecoveryAction: Equatable, Sendable {
  case none
  case restoreBuiltIn
}

public enum RecoveryPolicy {
  public static func action(
    for snapshot: DisplaySnapshot,
    previousPhysicalExternalConnected: Bool? = nil
  ) -> RecoveryAction {
    // CoreGraphics can keep a disconnected monitor in its online list after
    // the built-in panel is disabled. Physical HPD state is authoritative.
    guard !snapshot.physicalExternalConnected else {
      return .none
    }

    if snapshot.builtInOnline == 0 {
      return .restoreBuiltIn
    }

    // A long-running CoreGraphics client can also retain a stale built-in
    // display entry. Treat a physical disconnect edge as a recovery request
    // even when the cached built-in count incorrectly remains nonzero.
    if previousPhysicalExternalConnected == true {
      return .restoreBuiltIn
    }

    return .none
  }
}
