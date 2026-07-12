// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "OpenClamshell",
  platforms: [
    .macOS(.v13)
  ],
  products: [
    .library(name: "OpenClamshellCore", targets: ["OpenClamshellCore"]),
    .executable(name: "openclamshell", targets: ["OpenClamshell"]),
  ],
  targets: [
    .target(name: "OpenClamshellCore"),
    .executableTarget(
      name: "OpenClamshell",
      dependencies: ["OpenClamshellCore"],
      linkerSettings: [
        .linkedFramework("CoreGraphics"),
        .linkedFramework("IOKit"),
      ]
    ),
    .testTarget(
      name: "OpenClamshellCoreTests",
      dependencies: ["OpenClamshellCore"]
    ),
  ]
)
