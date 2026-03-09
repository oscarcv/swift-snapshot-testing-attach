// SnapshotAttachmentResult.swift
// SnapshotTestingAttachments
//
// The result type returned by verifySnapshotWithAttachments,
// containing both the verification result and collected attachment data.

import Foundation

/// Data collected for a potential Swift Testing attachment.
public struct AttachmentData: Sendable {
  /// A descriptive name for the attachment (e.g., "reference.png", "diff.png").
  public let name: String

  /// The raw binary data to attach.
  public let data: Data

  public init(name: String, data: Data) {
    self.name = name
    self.data = data
  }
}

/// The result of a snapshot verification that includes attachment data.
///
/// Use `verifySnapshotWithAttachments` to obtain this result. It contains:
/// - The failure message (if any) from the underlying `verifySnapshot`
/// - Collected attachment data that can be recorded via `Testing.Attachment`
public struct SnapshotAttachmentResult: Sendable {
  /// The failure message from `verifySnapshot`, or `nil` if the snapshot matched.
  public let failure: String?

  /// Collected attachment data (reference snapshots, diff artifacts, etc.).
  public let attachmentData: [AttachmentData]

  public init(failure: String?, attachmentData: [AttachmentData]) {
    self.failure = failure
    self.attachmentData = attachmentData
  }

  /// Whether the snapshot verification succeeded.
  public var isSuccess: Bool { failure == nil }

  /// Whether the snapshot verification failed.
  public var isFailure: Bool { failure != nil }
}
