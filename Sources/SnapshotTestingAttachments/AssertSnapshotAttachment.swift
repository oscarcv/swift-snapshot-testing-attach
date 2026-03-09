// AssertSnapshotAttachment.swift
// SnapshotTestingAttachments
//
// Wrapper functions around SnapshotTesting's verifySnapshot that collect
// snapshot data for use as Swift Testing Attachments.
//
// ARCHITECTURE:
// - `assertSnapshotWithAttachments` is the primary user-facing function.
//   It wraps `verifySnapshot`, collects attachment data, records Swift Testing
//   Attachments (on Swift 6.2+), and reports failures.
// - `verifySnapshotWithAttachments` is the lower-level function that returns
//   a `SnapshotAttachmentResult`, allowing callers to decide how to handle
//   attachment data themselves.

import Foundation
import SnapshotTesting

#if canImport(Testing)
  import Testing
#endif

// MARK: - Public API

/// Asserts a snapshot and automatically records Swift Testing `Attachment`s.
///
/// This is a drop-in enhancement for `assertSnapshot(of:as:…)` that additionally:
/// 1. Collects snapshot/diff data from disk after verification
/// 2. Records them as `Testing.Attachment` objects (Swift 6.2+)
/// 3. Falls back to the standard `assertSnapshot` behavior on older toolchains
///
/// - Parameters:
///   - value: A value to compare against a reference.
///   - snapshotting: A strategy for serializing, deserializing, and comparing values.
///   - name: An optional description of the snapshot.
///   - record: Whether or not to record a new reference.
///   - timeout: The amount of time a snapshot must be generated in.
///   - attachments: When to create attachments (default: `.onFailure`).
///   - fileID: The file ID in which failure occurred.
///   - filePath: The file path of the test case.
///   - testName: The name of the test function.
///   - line: The line number.
///   - column: The column number.
public func assertSnapshotWithAttachments<Value, Format>(
  of value: @autoclosure () throws -> Value,
  as snapshotting: Snapshotting<Value, Format>,
  named name: String? = nil,
  record: Bool? = nil,
  timeout: TimeInterval = 5,
  attachments: AttachmentOptions? = nil,
  fileID: StaticString = #fileID,
  file filePath: StaticString = #filePath,
  testName: String = #function,
  line: UInt = #line,
  column: UInt = #column
) {
  let resolvedOptions = _resolveAttachmentOptions(attachments)
  let result = _verifySnapshotWithAttachments(
    of: try value(),
    as: snapshotting,
    named: name,
    record: record,
    timeout: timeout,
    attachments: resolvedOptions,
    fileID: fileID,
    file: filePath,
    testName: testName,
    line: line,
    column: column
  )

  // Record Swift Testing Attachments (Swift 6.2+)
  _recordAttachments(result.attachmentData)

  // Report failure if any
  guard let message = result.failure else { return }

  #if canImport(Testing)
    if Test.current != nil {
      Issue.record(
        Comment(rawValue: message),
        sourceLocation: SourceLocation(
          fileID: fileID.description,
          filePath: filePath.description,
          line: Int(line),
          column: Int(column)
        )
      )
    } else {
      _reportXCTestFailure(message, filePath: filePath, line: line)
    }
  #else
    _reportXCTestFailure(message, filePath: filePath, line: line)
  #endif
}

/// Verifies a snapshot and returns the result with collected attachment data.
///
/// This is the lower-level API. Use it when you want to handle attachment data
/// manually instead of having it automatically recorded as `Testing.Attachment`s.
///
/// - Returns: A `SnapshotAttachmentResult` with the verification outcome and attachment data.
public func verifySnapshotWithAttachments<Value, Format>(
  of value: @autoclosure () throws -> Value,
  as snapshotting: Snapshotting<Value, Format>,
  named name: String? = nil,
  record: Bool? = nil,
  timeout: TimeInterval = 5,
  attachments: AttachmentOptions? = nil,
  fileID: StaticString = #fileID,
  file filePath: StaticString = #filePath,
  testName: String = #function,
  line: UInt = #line,
  column: UInt = #column
) -> SnapshotAttachmentResult {
  let resolvedOptions = _resolveAttachmentOptions(attachments)
  return _verifySnapshotWithAttachments(
    of: try value(),
    as: snapshotting,
    named: name,
    record: record,
    timeout: timeout,
    attachments: resolvedOptions,
    fileID: fileID,
    file: filePath,
    testName: testName,
    line: line,
    column: column
  )
}

// MARK: - Internal Implementation

private func _verifySnapshotWithAttachments<Value, Format>(
  of value: @autoclosure () throws -> Value,
  as snapshotting: Snapshotting<Value, Format>,
  named name: String?,
  record: Bool?,
  timeout: TimeInterval,
  attachments: AttachmentOptions,
  fileID: StaticString,
  file filePath: StaticString,
  testName: String,
  line: UInt,
  column: UInt
) -> SnapshotAttachmentResult {
  // Run the standard verification
  let failure = verifySnapshot(
    of: try value(),
    as: snapshotting,
    named: name,
    record: record,
    timeout: timeout,
    fileID: fileID,
    file: filePath,
    testName: testName,
    line: line,
    column: column
  )

  // Collect attachment data based on options and outcome
  var collectedAttachments: [AttachmentData] = []

  let snapshotFileURL = SnapshotFileLocator.snapshotFileURL(
    filePath: filePath,
    testName: testName,
    name: name,
    pathExtension: snapshotting.pathExtension,
    snapshotDirectory: nil
  )

  let isFailure = failure != nil
  let isRecording = failure?.contains("Record mode is on") == true
    || failure?.contains("Automatically recorded snapshot") == true

  // Attach snapshot data on failure
  if isFailure && !isRecording && attachments.contains(.onFailure) {
    // Attach the reference snapshot if it exists
    if let referenceData = try? Data(contentsOf: snapshotFileURL) {
      collectedAttachments.append(
        AttachmentData(
          name: "reference-\(snapshotFileURL.lastPathComponent)",
          data: referenceData
        )
      )
    }

    // Attach the failed (actual) snapshot from the artifacts directory
    let failedURL = SnapshotFileLocator.failedArtifactURL(
      filePath: filePath,
      snapshotFileURL: snapshotFileURL
    )
    if let failedData = try? Data(contentsOf: failedURL) {
      collectedAttachments.append(
        AttachmentData(
          name: "failed-\(snapshotFileURL.lastPathComponent)",
          data: failedData
        )
      )
    }
  }

  // Attach snapshot data on record
  if isRecording && attachments.contains(.onRecord) {
    if let recordedData = try? Data(contentsOf: snapshotFileURL) {
      collectedAttachments.append(
        AttachmentData(
          name: "recorded-\(snapshotFileURL.lastPathComponent)",
          data: recordedData
        )
      )
    }
  }

  return SnapshotAttachmentResult(
    failure: failure,
    attachmentData: collectedAttachments
  )
}

// MARK: - Configuration Resolution

/// Resolves attachment options from: per-call override > global config > trait > default.
private func _resolveAttachmentOptions(_ perCallOptions: AttachmentOptions?) -> AttachmentOptions {
  // 1. Per-call override takes priority
  if let perCallOptions = perCallOptions {
    return perCallOptions
  }

  // 2. Global TaskLocal configuration
  if let config = SnapshotAttachmentsConfiguration.current {
    return config.options
  }

  // 3. Trait-based configuration (Swift Testing)
  #if canImport(Testing)
    if let test = Test.current {
      for trait in test.traits.reversed() {
        if let attachmentTrait = trait as? SnapshotAttachmentsTrait {
          return attachmentTrait.attachmentOptions
        }
      }
    }
  #endif

  // 4. Default
  return .defaults
}

// MARK: - Attachment Recording

/// Records attachment data as Swift Testing Attachments (requires Swift 6.2+).
private func _recordAttachments(_ attachments: [AttachmentData]) {
  guard !attachments.isEmpty else { return }

  #if canImport(Testing) && compiler(>=6.2)
    for attachment in attachments {
      Attachment.record(attachment.data, named: attachment.name)
    }
  #endif
}

// MARK: - XCTest Fallback

import XCTest

private func _reportXCTestFailure(
  _ message: String,
  filePath: StaticString,
  line: UInt
) {
  XCTFail(message, file: filePath, line: line)
}
