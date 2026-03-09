// SnapshotAttachmentsTrait.swift
// SnapshotTestingAttachments
//
// A Swift Testing trait that enables automatic attachment of snapshot data
// and sets the global SnapshotAttachmentsConfiguration for the test scope.

#if canImport(Testing)
  import Testing

  /// A Swift Testing trait that configures automatic attachment of snapshot data.
  ///
  /// Apply this trait to a test suite or individual test to globally configure
  /// snapshot attachment behavior for all `assertSnapshotWithAttachments` calls.
  ///
  /// ```swift
  /// // Attach on failure (default):
  /// @Suite(.snapshotAttachments())
  /// struct MySnapshotTests { ... }
  ///
  /// // Attach on both failure and record:
  /// @Suite(.snapshotAttachments(.always))
  /// struct MySnapshotTests { ... }
  /// ```
  public struct SnapshotAttachmentsTrait: SuiteTrait, TestTrait {
    /// Trait applies recursively to all tests in the suite.
    public let isRecursive = true

    /// Configuration for when to create attachments.
    public let attachmentOptions: AttachmentOptions

    public init(attachmentOptions: AttachmentOptions = .defaults) {
      self.attachmentOptions = attachmentOptions
    }
  }

  extension SnapshotAttachmentsTrait {
    /// Creates the trait with specified options.
    ///
    /// Usage:
    /// ```swift
    /// @Suite(.snapshotAttachments())        // defaults to onFailure
    /// @Suite(.snapshotAttachments(.always))  // attach on failure + record
    /// ```
    public static func snapshotAttachments(
      _ options: AttachmentOptions = .defaults
    ) -> SnapshotAttachmentsTrait {
      SnapshotAttachmentsTrait(attachmentOptions: options)
    }
  }

  #if compiler(>=6.1)
    extension SnapshotAttachmentsTrait: TestScoping {
      /// Sets the `SnapshotAttachmentsConfiguration` for the test scope.
      public func provideScope(
        for test: Test,
        testCase: Test.Case?,
        performing function: () async throws -> Void
      ) async throws {
        try await withSnapshotAttachments(options: attachmentOptions) {
          try await function()
        }
      }
    }
  #endif
#endif
