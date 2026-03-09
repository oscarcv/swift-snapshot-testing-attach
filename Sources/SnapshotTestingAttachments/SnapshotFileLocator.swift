// SnapshotFileLocator.swift
// SnapshotTestingAttachments
//
// Replicates the deterministic file-path logic from verifySnapshot
// to locate snapshot files on disk for attachment purposes.

import Foundation

/// Computes snapshot file URLs using the same deterministic logic as `verifySnapshot`.
///
/// This allows the attachment module to locate snapshot files and diff artifacts
/// on disk without modifying the core library.
public enum SnapshotFileLocator {

  /// Computes the snapshot file URL matching `verifySnapshot`'s path logic.
  ///
  /// - Parameters:
  ///   - filePath: The test file path (`#filePath`).
  ///   - testName: The test function name (`#function`).
  ///   - name: Optional snapshot name.
  ///   - pathExtension: File extension from the snapshotting strategy.
  ///   - snapshotDirectory: Optional custom snapshot directory override.
  /// - Returns: The URL where the snapshot file would be stored.
  public static func snapshotFileURL(
    filePath: StaticString,
    testName: String,
    name: String?,
    pathExtension: String?,
    snapshotDirectory: String?
  ) -> URL {
    let fileUrl = URL(fileURLWithPath: "\(filePath)", isDirectory: false)
    let fileName = fileUrl.deletingPathExtension().lastPathComponent
    let snapshotsBaseUrl = fileUrl.deletingLastPathComponent()

    let snapshotDirectoryUrl =
      snapshotDirectory.map { URL(fileURLWithPath: $0, isDirectory: true) }
      ?? snapshotsBaseUrl
        .appendingPathComponent("__Snapshots__")
        .appendingPathComponent(fileName)

    let identifier: String
    if let name = name {
      identifier = sanitizePathComponent(name)
    } else {
      // Without a name, verifySnapshot uses a counter. We default to "1"
      // since the attachment locator is only used after verifySnapshot runs.
      identifier = "1"
    }

    let sanitizedTestName = sanitizePathComponent(testName)
    var snapshotFileUrl = snapshotDirectoryUrl
      .appendingPathComponent("\(sanitizedTestName).\(identifier)")

    if let ext = pathExtension {
      snapshotFileUrl = snapshotFileUrl.appendingPathExtension(ext)
    }

    return snapshotFileUrl
  }

  /// Computes the URL for a failed snapshot artifact.
  ///
  /// Failed snapshots are written to the `SNAPSHOT_ARTIFACTS` env directory
  /// or `NSTemporaryDirectory()`.
  ///
  /// - Parameters:
  ///   - filePath: The test file path.
  ///   - snapshotFileURL: The reference snapshot URL.
  /// - Returns: The URL where the failed snapshot artifact would be stored.
  public static func failedArtifactURL(
    filePath: StaticString,
    snapshotFileURL: URL
  ) -> URL {
    let fileUrl = URL(fileURLWithPath: "\(filePath)", isDirectory: false)
    let fileName = fileUrl.deletingPathExtension().lastPathComponent

    let artifactsUrl = URL(
      fileURLWithPath: ProcessInfo.processInfo.environment["SNAPSHOT_ARTIFACTS"]
        ?? NSTemporaryDirectory(),
      isDirectory: true
    )

    return artifactsUrl
      .appendingPathComponent(fileName)
      .appendingPathComponent(snapshotFileURL.lastPathComponent)
  }
}

// MARK: - Private Helpers

/// Sanitizes a path component by replacing non-word characters with hyphens.
/// This replicates the `sanitizePathComponent` function from the core library.
func sanitizePathComponent(_ string: String) -> String {
  return
    string
    .replacingOccurrences(of: "\\W+", with: "-", options: .regularExpression)
    .replacingOccurrences(of: "^-|-$", with: "", options: .regularExpression)
}
