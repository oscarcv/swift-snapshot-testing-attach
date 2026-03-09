// Tests for AttachmentOptions — configuration for when to create attachments
// TDD Red Phase: These tests define the expected behavior before implementation

#if canImport(Testing)
  import Testing
  @testable import SnapshotTestingAttachments

  @Suite("AttachmentOptions Tests")
  struct AttachmentOptionsTests {

    @Test("Default option is onFailure")
    func defaultOption() {
      let options: AttachmentOptions = .defaults
      #expect(options.contains(.onFailure))
      #expect(!options.contains(.onRecord))
    }

    @Test("Can combine multiple options")
    func combinedOptions() {
      let options: AttachmentOptions = [.onFailure, .onRecord]
      #expect(options.contains(.onFailure))
      #expect(options.contains(.onRecord))
    }

    @Test("Always option includes both onFailure and onRecord")
    func alwaysOption() {
      let options: AttachmentOptions = .always
      #expect(options.contains(.onFailure))
      #expect(options.contains(.onRecord))
    }

    @Test("Empty options contain nothing")
    func emptyOptions() {
      let options: AttachmentOptions = []
      #expect(!options.contains(.onFailure))
      #expect(!options.contains(.onRecord))
    }
  }
#endif
