import Foundation
import Testing
@testable import CodexBarCore

struct CodexBarCoreResourcesPortableTests {
    @Test(arguments: ["bundle", "resources"])
    func `direct and symlink executables resolve the same adjacent resources`(pathExtension: String) throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("CodexBarCoreResourcesPortableTests-\(UUID().uuidString)")
        let physicalDirectory = root.appendingPathComponent("physical", isDirectory: true)
        let symlinkDirectory = root.appendingPathComponent("links", isDirectory: true)
        try FileManager.default.createDirectory(at: physicalDirectory, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: symlinkDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let executableURL = physicalDirectory.appendingPathComponent("CodexBarCLI")
        try Data().write(to: executableURL)

        let sourceBundle = try #require(CodexBarCoreResources.bundle)
        let resourceURL = physicalDirectory.appendingPathComponent("CodexBar_CodexBarCore.\(pathExtension)")
        try FileManager.default.copyItem(
            at: sourceBundle.bundleURL.resolvingSymlinksInPath(),
            to: resourceURL)

        let symlinkURL = symlinkDirectory.appendingPathComponent("codexbar")
        try FileManager.default.createSymbolicLink(at: symlinkURL, withDestinationURL: executableURL)

        let directBundle = try #require(CodexBarCoreResources.resolve(
            mainBundle: .main,
            executableURL: executableURL,
            swiftPMBuildDirectory: nil))
        let symlinkBundle = try #require(CodexBarCoreResources.resolve(
            mainBundle: .main,
            executableURL: symlinkURL,
            swiftPMBuildDirectory: nil))

        let expectedPath = Self.canonicalPathComponents(resourceURL)
        #expect(Self.canonicalPathComponents(directBundle.bundleURL) == expectedPath)
        #expect(Self.canonicalPathComponents(symlinkBundle.bundleURL) == expectedPath)
    }

    @Test
    func `packaged helper loads Sucrase through the shared resource link without a build directory`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let helpers = root.appendingPathComponent("Contents/Helpers")
        let resources = root.appendingPathComponent("Contents/Resources")
        try FileManager.default.createDirectory(at: helpers, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
        let name = "CodexBar_CodexBarCore.bundle"
        let source = try #require(CodexBarCoreResources.bundle)
        try FileManager.default.copyItem(
            at: source.bundleURL.resolvingSymlinksInPath(),
            to: resources.appendingPathComponent(name))
        try FileManager.default.createSymbolicLink(
            atPath: helpers.appendingPathComponent(name).path,
            withDestinationPath: "../Resources/\(name)")
        let resolved = try #require(CodexBarCoreResources.resolve(
            mainBundle: .main,
            executableURL: helpers.appendingPathComponent("CodexBarCLI"),
            swiftPMBuildDirectory: nil))
        _ = try BundledSucrase.load(from: resolved)
    }

    private static func canonicalPathComponents(_ url: URL) -> [String] {
        url.resolvingSymlinksInPath().standardizedFileURL.pathComponents
    }
}
