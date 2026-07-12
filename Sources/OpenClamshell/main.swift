import Foundation
import OpenClamshellCore

private let version = "1.0.0"

private let help = """
  OpenClamshell \(version)

  Use an external display while keeping a MacBook open and its built-in display disabled.

  USAGE
    openclamshell off       Disable the built-in display safely
    openclamshell on        Restore the built-in display
    openclamshell status    Print the current display state
    openclamshell watch     Monitor physical disconnects and restore automatically
    openclamshell version   Print the version
    openclamshell help      Show this help

  COMPATIBILITY ALIASES
    mac-screen-off          Equivalent to: openclamshell off
    mac-screen-on           Equivalent to: openclamshell on
  """

private func resolvedCommand() -> String {
  let executable = URL(fileURLWithPath: CommandLine.arguments[0]).lastPathComponent
  if executable == "mac-screen-off" { return "off" }
  if executable == "mac-screen-on" { return "on" }
  return CommandLine.arguments.dropFirst().first ?? "help"
}

private func printStatus(_ snapshot: DisplaySnapshot) {
  print("Built-in displays online: \(snapshot.builtInOnline)")
  print("CoreGraphics external displays online: \(snapshot.coreGraphicsExternalOnline)")
  print(
    "Physical external connection: \(snapshot.physicalExternalConnected ? "connected" : "disconnected")"
  )
}

let controller = DisplayController()

do {
  switch resolvedCommand() {
  case "off":
    try controller.disableBuiltIn()
    print("Built-in display disabled.")
  case "on":
    try controller.restoreBuiltIn()
    print("Built-in display restored.")
  case "status":
    printStatus(controller.snapshot())
  case "watch":
    let watcher = DisplayWatcher(controller: controller)
    watcher.run()
  case "version", "--version", "-v":
    print(version)
  case "help", "--help", "-h":
    print(help)
  default:
    fputs("Unknown command: \(resolvedCommand())\n\n\(help)\n", stderr)
    exit(64)
  }
} catch {
  fputs("openclamshell: \(error.localizedDescription)\n", stderr)
  exit(1)
}
