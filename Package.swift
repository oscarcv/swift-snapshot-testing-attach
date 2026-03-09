// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "swift-snapshot-testing-attach",
  platforms: [
    .iOS(.v13),
    .macOS(.v10_15),
    .tvOS(.v13),
    .watchOS(.v6),
  ],
  products: [
    .library(
      name: "SnapshotTestingAttachments",
      targets: ["SnapshotTestingAttachments"]
    ),
  ],
  dependencies: [
    .package(
      url: "https://github.com/pointfreeco/swift-snapshot-testing",
      from: "1.17.0"
    ),
  ],
  targets: [
    .target(
      name: "SnapshotTestingAttachments",
      dependencies: [
        .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
      ]
    ),
    .testTarget(
      name: "SnapshotTestingAttachmentsTests",
      dependencies: [
        "SnapshotTestingAttachments",
        .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
      ]
    ),
  ],
  swiftLanguageModes: [.v5]
)
