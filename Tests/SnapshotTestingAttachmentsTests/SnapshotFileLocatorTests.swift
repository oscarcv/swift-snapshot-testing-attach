// Tests for SnapshotFileLocator — deterministic path computation
// TDD Red Phase: These tests define the expected behavior before implementation

#if canImport(Testing)
  import Testing
  import Foundation
  @testable import SnapshotTestingAttachments

  @Suite("SnapshotFileLocator Tests")
  struct SnapshotFileLocatorTests {

    // MARK: - Snapshot File URL

    @Test("Computes snapshot URL with named snapshot")
    func snapshotFileURLWithName() {
      let url = SnapshotFileLocator.snapshotFileURL(
        filePath: "/Tests/MyTests/MyTest.swift",
        testName: "testExample()",
        name: "dark mode",
        pathExtension: "png",
        snapshotDirectory: nil
      )

      #expect(url.lastPathComponent == "testExample.dark-mode.png")
      #expect(url.deletingLastPathComponent().lastPathComponent == "MyTest")
      #expect(
        url.deletingLastPathComponent().deletingLastPathComponent().lastPathComponent
          == "__Snapshots__"
      )
    }

    @Test("Computes snapshot URL without name uses counter-based identifier")
    func snapshotFileURLWithoutName() {
      let url = SnapshotFileLocator.snapshotFileURL(
        filePath: "/Tests/MyTests/FeatureTest.swift",
        testName: "testFeature()",
        name: nil,
        pathExtension: "txt",
        snapshotDirectory: nil
      )

      // Without a name, the identifier defaults to "1" (first call counter)
      #expect(url.pathExtension == "txt")
      #expect(url.deletingLastPathComponent().lastPathComponent == "FeatureTest")
    }

    @Test("Computes snapshot URL with custom snapshot directory")
    func snapshotFileURLWithCustomDirectory() {
      let customDir = NSTemporaryDirectory() + "CustomSnapshots"
      let url = SnapshotFileLocator.snapshotFileURL(
        filePath: "/Tests/MyTests/MyTest.swift",
        testName: "testSomething()",
        name: "variant",
        pathExtension: "png",
        snapshotDirectory: customDir
      )

      #expect(url.deletingLastPathComponent().path == customDir)
      #expect(url.lastPathComponent == "testSomething.variant.png")
    }

    @Test("Computes snapshot URL without path extension")
    func snapshotFileURLWithoutExtension() {
      let url = SnapshotFileLocator.snapshotFileURL(
        filePath: "/Tests/MyTests/MyTest.swift",
        testName: "testPlain()",
        name: "plain",
        pathExtension: nil,
        snapshotDirectory: nil
      )

      // No extension should be appended — the filename has "testPlain.plain" with no extra extension
      #expect(url.lastPathComponent == "testPlain.plain")
      // The URL path should be under __Snapshots__/MyTest/
      #expect(url.deletingLastPathComponent().lastPathComponent == "MyTest")
    }

    @Test("Sanitizes test name with special characters")
    func sanitizesSpecialCharacters() {
      let url = SnapshotFileLocator.snapshotFileURL(
        filePath: "/Tests/MyTests/MyTest.swift",
        testName: "test Something (cool) [1]",
        name: "héllo wörld",
        pathExtension: "png",
        snapshotDirectory: nil
      )

      // Special characters should be replaced with hyphens
      #expect(!url.lastPathComponent.contains(" "))
      #expect(!url.lastPathComponent.contains("("))
      #expect(!url.lastPathComponent.contains("["))
    }

    // MARK: - Failed Artifact URL

    @Test("Computes failed artifact URL in temp directory")
    func failedArtifactURL() {
      let snapshotFileURL = URL(fileURLWithPath: "/Snapshots/MyTest/testExample.dark-mode.png")
      let artifactURL = SnapshotFileLocator.failedArtifactURL(
        filePath: "/Tests/MyTests/MyTest.swift",
        snapshotFileURL: snapshotFileURL
      )

      #expect(artifactURL.lastPathComponent == "testExample.dark-mode.png")
      #expect(artifactURL.deletingLastPathComponent().lastPathComponent == "MyTest")
    }
  }
#endif
