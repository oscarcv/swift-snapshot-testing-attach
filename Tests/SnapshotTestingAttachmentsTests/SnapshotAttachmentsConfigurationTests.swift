// Tests for SnapshotAttachmentsConfiguration — global configuration
// TDD: Tests for withSnapshotAttachments scoping and TaskLocal resolution

#if canImport(Testing)
  import Testing
  import Foundation
  import SnapshotTesting
  @testable import SnapshotTestingAttachments

  @Suite("SnapshotAttachmentsConfiguration Tests")
  struct SnapshotAttachmentsConfigurationTests {

    @Test("Default configuration is nil when not set")
    func defaultIsNil() {
      #expect(SnapshotAttachmentsConfiguration.current == nil)
    }

    @Test("withSnapshotAttachments sets configuration for scope")
    func withSnapshotAttachmentsSetsConfig() {
      withSnapshotAttachments(options: .always) {
        let config = SnapshotAttachmentsConfiguration.current
        #expect(config != nil)
        #expect(config?.options == .always)
      }
      // Outside scope, config should be nil again
      #expect(SnapshotAttachmentsConfiguration.current == nil)
    }

    @Test("Nested withSnapshotAttachments overrides outer scope")
    func nestedScopes() {
      withSnapshotAttachments(options: .onRecord) {
        #expect(SnapshotAttachmentsConfiguration.current?.options == .onRecord)

        withSnapshotAttachments(options: .always) {
          #expect(SnapshotAttachmentsConfiguration.current?.options == .always)
        }

        // Back to outer scope
        #expect(SnapshotAttachmentsConfiguration.current?.options == .onRecord)
      }
    }

    @Test("Global config is used when no per-call option specified")
    func globalConfigUsedForAttachments() {
      let value = "Config test value"

      // Record baseline
      _ = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "config-test",
        record: true,
        testName: "globalConfigUsedForAttachments()"
      )

      // Set global config to onRecord, verify with mismatch
      withSnapshotAttachments(options: .onRecord) {
        let result = verifySnapshotWithAttachments(
          of: "Different value",
          as: .dump,
          named: "config-test",
          record: false,
          // No per-call 'attachments:' — should use global .onRecord
          testName: "globalConfigUsedForAttachments()"
        )
        // Failure detected but .onRecord won't attach on failure
        #expect(result.failure != nil)
        #expect(result.attachmentData.isEmpty, "onRecord should not attach on failure")
      }
    }

    @Test("Per-call option overrides global config")
    func perCallOverridesGlobal() {
      let value = "Override test value"

      // Record baseline
      _ = verifySnapshotWithAttachments(
        of: value,
        as: .dump,
        named: "override-test",
        record: true,
        testName: "perCallOverridesGlobal()"
      )

      // Set global config to onRecord (no failure attachments)
      withSnapshotAttachments(options: .onRecord) {
        let result = verifySnapshotWithAttachments(
          of: "Different value",
          as: .dump,
          named: "override-test",
          record: false,
          attachments: .onFailure,  // Per-call override
          testName: "perCallOverridesGlobal()"
        )
        #expect(result.failure != nil)
        #expect(!result.attachmentData.isEmpty, "Per-call .onFailure should override global .onRecord")
      }
    }
  }
#endif
