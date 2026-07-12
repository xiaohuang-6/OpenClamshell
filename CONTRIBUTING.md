# Contributing

Contributions are welcome, especially hardware reports for different Apple Silicon generations, docks, and display connection types.

## Development setup

Requirements:

- macOS 13 or later
- Xcode Command Line Tools
- Swift 5.9 or later

Run the checks before opening a pull request:

```bash
swift test
swift build -c release
```

## Pull requests

Keep changes focused and explain:

- the Mac model and macOS version used for testing;
- the display connection type, such as USB-C, DisplayPort, HDMI, or a dock;
- how the change behaves when the external display is disconnected while the lid is open and closed.

All source comments and documentation must be written in English.
