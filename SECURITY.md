# Security Policy

## Private API usage

OpenClamshell uses the private CoreGraphics symbol `CGSConfigureDisplayEnabled`. macOS does not provide a public API for disabling a MacBook display while the lid remains open. The tool loads this symbol dynamically and fails closed when it is unavailable.

The project does not require root privileges, modify NVRAM, install a kernel extension, or access the network.

## Reporting a vulnerability

Please open a private security advisory in this repository. Do not include sensitive system logs in a public issue.
