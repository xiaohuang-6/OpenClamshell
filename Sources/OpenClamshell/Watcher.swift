import Foundation
import OSLog
import OpenClamshellCore

final class DisplayWatcher {
  private let controller: DisplayController
  private let logger = Logger(subsystem: "io.github.openclamshell", category: "watcher")
  private var recoveryInProgress = false
  private var lastSnapshot: DisplaySnapshot?

  init(controller: DisplayController) {
    self.controller = controller
  }

  func run() -> Never {
    check()

    Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
      self?.check()
    }
    RunLoop.main.run()
    fatalError("The watcher run loop exited unexpectedly.")
  }

  private func check() {
    let snapshot = controller.snapshot()
    if snapshot != lastSnapshot {
      logger.info(
        "Display state: built-in=\(snapshot.builtInOnline), CoreGraphics-external=\(snapshot.coreGraphicsExternalOnline), physical-external=\(snapshot.physicalExternalConnected)"
      )
      lastSnapshot = snapshot
    }

    guard RecoveryPolicy.action(for: snapshot) == .restoreBuiltIn,
      !recoveryInProgress
    else {
      return
    }

    recoveryInProgress = true
    logger.notice("Physical external display disconnected; restoring the built-in display")
    do {
      try controller.restoreBuiltIn()
      logger.notice("Built-in display restored")
    } catch {
      logger.error("Restore attempt failed: \(error.localizedDescription)")
    }
    recoveryInProgress = false
  }
}
