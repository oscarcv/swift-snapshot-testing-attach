// SnapshotAttachmentsConfiguration.swift
// SnapshotTestingAttachments
//
// Global configuration for snapshot attachment behavior.
// Uses @TaskLocal for scoped configuration, similar to
// SnapshotTestingConfiguration in swift-snapshot-testing.

import Foundation

/// Global configuration for snapshot attachment behavior.
///
/// Use `withSnapshotAttachments` to set the configuration for a scope,
/// or apply the `.snapshotAttachments()` trait to a Swift Testing suite.
///
/// ```swift
/// // Configure globally for an XCTestCase:
/// override func invokeTest() {
///   withSnapshotAttachments(options: .always) {
///     super.invokeTest()
///   }
/// }
///
/// // Configure for a scope:
/// withSnapshotAttachments(options: .onFailure) {
///   assertSnapshotWithAttachments(of: view, as: .image)
/// }
/// ```
public struct SnapshotAttachmentsConfiguration: Sendable {
  @TaskLocal public static var current: SnapshotAttachmentsConfiguration?

  /// Attachment options for this configuration scope.
  public var options: AttachmentOptions

  public init(options: AttachmentOptions = .defaults) {
    self.options = options
  }
}

// MARK: - Scoping Functions

/// Configures snapshot attachment behavior for the duration of an operation.
///
/// Use this to set global attachment defaults. Individual `assertSnapshotWithAttachments`
/// calls can still override with their own `attachments:` parameter.
///
/// ```swift
/// withSnapshotAttachments(options: .always) {
///   // All snapshots in this scope attach on both failure and record
///   assertSnapshotWithAttachments(of: view1, as: .image)
///   assertSnapshotWithAttachments(of: view2, as: .image)
/// }
/// ```
///
/// - Parameters:
///   - options: The attachment options to use.
///   - operation: The operation to perform.
public func withSnapshotAttachments<R>(
  options: AttachmentOptions,
  operation: () throws -> R
) rethrows -> R {
  try SnapshotAttachmentsConfiguration.$current.withValue(
    SnapshotAttachmentsConfiguration(options: options)
  ) {
    try operation()
  }
}

/// Configures snapshot attachment behavior for the duration of an asynchronous operation.
///
/// See `withSnapshotAttachments(options:operation:)` for more information.
public func withSnapshotAttachments<R>(
  options: AttachmentOptions,
  operation: () async throws -> R
) async rethrows -> R {
  try await SnapshotAttachmentsConfiguration.$current.withValue(
    SnapshotAttachmentsConfiguration(options: options)
  ) {
    try await operation()
  }
}
