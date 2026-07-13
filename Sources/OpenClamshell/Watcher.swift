import Foundation
import OSLog
import OpenClamshellCore

final class DisplayWatcher {
  private let controller: DisplayController
  private let executableURL: URL
  private let logger = Logger(subsystem: "io.github.openclamshell", category: "watcher")
  private var recoveryInProgress = false
  private var recoveryPending = false
  private var lastSnapshot: DisplaySnapshot?

  init(
    controller: DisplayController,
    executableURL: URL = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
  ) {
    self.controller = controller
    self.executableURL = executableURL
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
    let previousPhysicalExternalConnected = lastSnapshot?.physicalExternalConnected
    if snapshot != lastSnapshot {
      logger.info(
        "Display state: built-in=\(snapshot.builtInOnline), CoreGraphics-external=\(snapshot.coreGraphicsExternalOnline), physical-external=\(snapshot.physicalExternalConnected)"
      )
      lastSnapshot = snapshot
    }

    if snapshot.physicalExternalConnected {
      recoveryPending = false
    } else if RecoveryPolicy.action(
      for: snapshot,
      previousPhysicalExternalConnected: previousPhysicalExternalConnected
    ) == .restoreBuiltIn {
      recoveryPending = true
    }

    guard recoveryPending, !recoveryInProgress else {
      return
    }

    recoveryInProgress = true
    logger.notice("Physical external display disconnected; restoring the built-in display")
    do {
      try restoreUsingFreshProcess()
      recoveryPending = false
      logger.notice("Built-in display restored")
    } catch {
      logger.error("Restore attempt failed: \(error.localizedDescription)")
    }
    recoveryInProgress = false
  }

  private func restoreUsingFreshProcess() throws {
    // CoreGraphics display inventories can become stale in a long-running
    // process after repeated sleep, wake, and hot-plug cycles. A short-lived
    // helper gets a fresh WindowServer connection and an accurate inventory.
    let process = Process()
    let errorPipe = Pipe()
    process.executableURL = executableURL
    process.arguments = ["on"]
    process.standardOutput = FileHandle.nullDevice
    process.standardError = errorPipe

    try process.run()
    process.waitUntilExit()

    guard process.terminationReason == .exit, process.terminationStatus == 0 else {
      let data = errorPipe.fileHandleForReading.readDataToEndOfFile()
      let message = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
      throw RecoveryHelperError.failed(status: process.terminationStatus, message: message ?? "")
    }
  }
}

private enum RecoveryHelperError: LocalizedError {
  case failed(status: Int32, message: String)

  var errorDescription: String? {
    switch self {
    case .failed(let status, let message):
      let detail = message.isEmpty ? "no error output" : message
      return "Fresh recovery helper exited with status \(status): \(detail)"
    }
  }
}
