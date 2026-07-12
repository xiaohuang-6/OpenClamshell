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
  public static func action(for snapshot: DisplaySnapshot) -> RecoveryAction {
    guard snapshot.builtInOnline == 0 else {
      return .none
    }

    // CoreGraphics can keep a disconnected monitor in its online list after
    // the built-in panel is disabled. Physical HPD state is authoritative.
    return snapshot.physicalExternalConnected ? .none : .restoreBuiltIn
  }
}
