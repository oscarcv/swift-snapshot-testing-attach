// Tests for assertSnapshotWithAttachments — the main wrapper function
// TDD: Tests define expected behavior
//
// NOTE: Swift Testing Attachment.record() requires Swift 6.2+ / Xcode 26+.
// On older toolchains, the attachment parts are compiled out, but the wrapper
// function still delegates correctly to verifySnapshot.

#if canImport(Testing)
  import Testing
  import Foundation
  import SnapshotTesting
  @testable import SnapshotTestingAttachments

  @Suite("AssertSnapshotWithAttachments Tests")
  struct AssertSnapshotAttachmentTests {

    // MARK: - Basic Delegation to verifySnapshot

    @Test("Wrapper calls verifySnapshot and succeeds when snapshots match")
    func successfulSnapshotMatch() {
      let value = "Hello, World!"

      // Record the initial snapshot using verifySnapshotWithAttachments (doesn't report issues)
      let recordResult = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "attachment-match-test",
        record: true,
        testName: "successfulSnapshotMatch()"
      )
      // Recording always produces a failure message ("Record mode is on")
      #expect(recordResult.failure != nil)

      // Now verify it matches — should succeed
      let verifyResult = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "attachment-match-test",
        record: false,
        testName: "successfulSnapshotMatch()"
      )
      #expect(verifyResult.failure == nil, "Expected snapshot to match on second run")
    }

    @Test("Wrapper detects failure when snapshot does not match")
    func snapshotMismatchDetected() {
      // Record with one value
      _ = verifySnapshotWithAttachments(
        of: "Original",
        as: .dump,
        named: "attachment-mismatch-test",
        record: true,
        testName: "snapshotMismatchDetected()"
      )

      // Verify with a different value — should fail
      let result = verifySnapshotWithAttachments(
        of: "Changed",
        as: .dump,
        named: "attachment-mismatch-test",
        record: false,
        testName: "snapshotMismatchDetected()"
      )
      #expect(result.failure != nil, "Expected a failure message for mismatched snapshot")
    }

    // MARK: - Attachment Recording Behavior

    @Test("Returns snapshot data alongside failure on mismatch")
    func attachmentDataOnFailure() {
      // Record with one value
      _ = verifySnapshotWithAttachments(
        of: "First version",
        as: .dump,
        named: "attachment-data-test",
        record: true,
        testName: "attachmentDataOnFailure()"
      )

      // Verify with different value
      let result = verifySnapshotWithAttachments(
        of: "Second version",
        as: .dump,
        named: "attachment-data-test",
        record: false,
        attachments: .onFailure,
        testName: "attachmentDataOnFailure()"
      )

      #expect(result.failure != nil)
      #expect(!result.attachmentData.isEmpty, "Expected attachment data on failure")
    }

    @Test("Returns attachment data when recording new snapshot")
    func attachmentDataOnRecord() {
      let result = verifySnapshotWithAttachments(
        of: "Brand new snapshot",
        as: .dump,
        named: "attachment-record-test-\(UUID().uuidString)",
        record: true,
        attachments: .onRecord,
        testName: "attachmentDataOnRecord()"
      )

      // Recording always produces a failure message (telling you to re-run)
      #expect(result.failure != nil)
      #expect(!result.attachmentData.isEmpty, "Expected attachment data when recording")
    }

    @Test("Returns no attachment data on success with onFailure option")
    func noAttachmentOnSuccessWithOnFailure() {
      let value = "Stable value"

      // Record first
      _ = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "attachment-no-data-test",
        record: true,
        testName: "noAttachmentOnSuccessWithOnFailure()"
      )

      // Verify — should succeed with no attachment data
      let result = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "attachment-no-data-test",
        record: false,
        attachments: .onFailure,
        testName: "noAttachmentOnSuccessWithOnFailure()"
      )

      #expect(result.failure == nil)
      #expect(result.attachmentData.isEmpty, "Should have no attachments on success with .onFailure")
    }

    // MARK: - SnapshotAttachmentResult

    @Test("SnapshotAttachmentResult correctly reports success")
    func resultSuccess() {
      let result = SnapshotAttachmentResult(failure: nil, attachmentData: [])
      #expect(result.isSuccess)
      #expect(!result.isFailure)
    }

    @Test("SnapshotAttachmentResult correctly reports failure")
    func resultFailure() {
      let result = SnapshotAttachmentResult(
        failure: "Snapshot mismatch",
        attachmentData: [
          .init(name: "ref.png", data: Data([0x89]))
        ]
      )
      #expect(result.isFailure)
      #expect(!result.isSuccess)
      #expect(result.attachmentData.count == 1)
      #expect(result.attachmentData.first?.name == "ref.png")
    }
  }
#endif
