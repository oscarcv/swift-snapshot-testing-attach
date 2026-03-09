# SnapshotTestingAttachments

Swift Testing `Attachment` support for [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing).

When using Swift Testing (instead of XCTest), snapshot failures and recordings automatically produce `Testing.Attachment` objects visible in Xcode's test report — no library modification needed.

> **Requirements:** Swift 6.2+ / Xcode 26+ for `Attachment.record()`. On older toolchains the module compiles but attachments are a no-op.

---

## Installation

Add `swift-snapshot-testing-attach` to your `Package.swift`:

```swift
dependencies: [
  .package(
    url: "https://github.com/oscarcv/swift-snapshot-testing-attach",
    from: "1.0.0"
  ),
]
```

Then add `SnapshotTestingAttachments` to your test target:

```swift
.testTarget(
  name: "MyAppTests",
  dependencies: [
    .product(
      name: "SnapshotTestingAttachments",
      package: "swift-snapshot-testing-attach"
    ),
  ]
)
```

> **Note:** This package depends on `swift-snapshot-testing` automatically — no need to add it separately.

---

## Quick Start

### Drop-In Replacement

Replace `assertSnapshot` with `assertSnapshotWithAttachments`:

```swift
import Testing
import SnapshotTesting
import SnapshotTestingAttachments

@Suite struct MyViewTests {
  @Test func myView() {
    let view = MyView()
    // Automatically attaches diff artifacts on failure
    assertSnapshotWithAttachments(of: view, as: .image)
  }
}
```

### Using the Trait

Apply `.snapshotAttachments()` for suite-wide configuration:

```swift
@Suite(.snapshotAttachments(.always))
struct MySnapshotTests {
  @Test func homepage() {
    assertSnapshotWithAttachments(of: homepageView, as: .image)
  }

  @Test func settings() {
    assertSnapshotWithAttachments(of: settingsView, as: .image)
  }
}
```

### Lower-Level API

Use `verifySnapshotWithAttachments` when you want to handle attachment data manually:

```swift
@Test func customHandling() {
  let result = verifySnapshotWithAttachments(
    of: myView,
    as: .image,
    attachments: .onFailure
  )

  if let failure = result.failure {
    print("Snapshot failed: \(failure)")
    for attachment in result.attachmentData {
      print("Attachment: \(attachment.name), \(attachment.data.count) bytes")
    }
  }
}
```

---

## Attachment Options

Control when attachments are recorded:

| Option | Description |
|---|---|
| `.onFailure` (default) | Attach diff artifacts when comparison fails |
| `.onRecord` | Attach snapshot data when recording new references |
| `.always` | Both `.onFailure` and `.onRecord` |

```swift
// Only attach when recording new snapshots
assertSnapshotWithAttachments(of: view, as: .image, attachments: .onRecord)

// Attach in all cases
assertSnapshotWithAttachments(of: view, as: .image, attachments: .always)
```

---

## API Reference

### Functions

#### `assertSnapshotWithAttachments`

```swift
public func assertSnapshotWithAttachments<Value, Format>(
  of value: @autoclosure () throws -> Value,
  as snapshotting: Snapshotting<Value, Format>,
  named name: String? = nil,
  record: Bool? = nil,
  timeout: TimeInterval = 5,
  attachments: AttachmentOptions = .defaults,
  fileID: StaticString = #fileID,
  file filePath: StaticString = #filePath,
  testName: String = #function,
  line: UInt = #line,
  column: UInt = #column
)
```

Drop-in replacement for `assertSnapshot`. Additionally collects snapshot/diff data and records them as `Testing.Attachment` on Swift 6.2+.

#### `verifySnapshotWithAttachments`

```swift
public func verifySnapshotWithAttachments<Value, Format>(
  // same parameters as above
) -> SnapshotAttachmentResult
```

Returns a `SnapshotAttachmentResult` with the failure message and collected attachment data, without recording issues or attachments.

### Types

- **`AttachmentOptions`** — `OptionSet` controlling when to attach (`.onFailure`, `.onRecord`, `.always`, `.defaults`)
- **`SnapshotAttachmentResult`** — Contains `failure: String?` and `attachmentData: [AttachmentData]`
- **`AttachmentData`** — Named data blob (`name: String`, `data: Data`)
- **`SnapshotAttachmentsTrait`** — `SuiteTrait & TestTrait` for declarative configuration
- **`SnapshotFileLocator`** — Utility to compute deterministic snapshot file paths

---

## Architecture

This package is a **standalone extension** — it does not modify `swift-snapshot-testing`:

```
┌──────────────────────────────────┐
│  swift-snapshot-testing-attach   │
│  (this package)                  │
│                                  │
│  assertSnapshotWithAttachments   │
│         │                        │
│         ▼                        │
│  SnapshotFileLocator             │
│  (computes file paths)           │
│         │                        │
│         ▼                        │
│  Testing.Attachment.record()     │
│  (Swift 6.2+ only)              │
└──────────┬───────────────────────┘
           │ depends on
           ▼
┌──────────────────────────────────┐
│  swift-snapshot-testing          │
│  (pointfreeco, unmodified)       │
│                                  │
│  verifySnapshot()                │
│  Snapshotting, Diffing           │
└──────────────────────────────────┘
```
