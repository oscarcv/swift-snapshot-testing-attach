// Tests for SnapshotAttachmentsTrait — Swift Testing trait
// TDD Red Phase: These tests define the expected trait behavior

#if canImport(Testing)
  import Testing
  @testable import SnapshotTestingAttachments

  @Suite("SnapshotAttachmentsTrait Tests")
  struct SnapshotAttachmentsTraitTests {

    @Test("Trait has default onFailure option")
    func traitDefaultOptions() {
      let trait = SnapshotAttachmentsTrait(attachmentOptions: .defaults)
      #expect(trait.attachmentOptions.contains(.onFailure))
      #expect(trait.isRecursive)
    }

    @Test("Trait can be created with custom options")
    func traitCustomOptions() {
      let trait = SnapshotAttachmentsTrait(attachmentOptions: .always)
      #expect(trait.attachmentOptions.contains(.onFailure))
      #expect(trait.attachmentOptions.contains(.onRecord))
    }

    @Test("Static factory method creates trait with defaults")
    func staticFactoryDefault() {
      let trait: SnapshotAttachmentsTrait = .snapshotAttachments()
      #expect(trait.attachmentOptions == .defaults)
    }

    @Test("Static factory method creates trait with custom options")
    func staticFactoryCustom() {
      let trait: SnapshotAttachmentsTrait = .snapshotAttachments(.always)
      #expect(trait.attachmentOptions == .always)
    }
  }
#endif
