// AttachmentOptions.swift
// SnapshotTestingAttachments
//
// Configuration for when snapshot testing should create Swift Testing Attachments.

/// Controls when snapshot data should be attached to Swift Testing test results.
///
/// Use this option set to specify under which circumstances snapshot data (reference images,
/// diff artifacts, etc.) should be recorded as `Testing.Attachment` objects.
///
/// ```swift
/// // Attach only when a snapshot test fails (default)
/// assertSnapshotWithAttachments(of: view, as: .image, attachments: .onFailure)
///
/// // Attach when recording new snapshots
/// assertSnapshotWithAttachments(of: view, as: .image, attachments: .onRecord)
///
/// // Always attach (both record and failure)
/// assertSnapshotWithAttachments(of: view, as: .image, attachments: .always)
/// ```
public struct AttachmentOptions: OptionSet, Sendable, Equatable {
  public let rawValue: Int

  public init(rawValue: Int) {
    self.rawValue = rawValue
  }

  /// Attach diff artifacts when a snapshot comparison fails.
  public static let onFailure = AttachmentOptions(rawValue: 1 << 0)

  /// Attach snapshot data when a new snapshot is recorded.
  public static let onRecord = AttachmentOptions(rawValue: 1 << 1)

  /// Convenience for combining both `.onFailure` and `.onRecord`.
  public static let always: AttachmentOptions = [.onFailure, .onRecord]

  /// The default attachment options (`.onFailure`).
  public static let defaults: AttachmentOptions = [.onFailure]
}
