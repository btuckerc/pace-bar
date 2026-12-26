import Crypto
import CZlib
import Foundation

enum BundledSucrase {
    static let name = "sucrase-\(UserProviderPluginLoader.sucraseVersion).min.js"
    private static let packedSize = 60597
    private static let sourceSize = 295_215
    private static let digest = "de8db4f8bb6519237abef25d4bed3e3fead20b56b939f1c220f8d14c4eaa8c10"

    static func load(from bundle: Bundle) throws -> String {
        guard let url = bundle.url(forResource: self.name, withExtension: "blood") else {
            throw ProviderPluginError.load("Missing bundled \(self.name).blood")
        }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        return try self.decode(file.read(upToCount: self.packedSize + 1) ?? Data())
    }

    static func decode(_ packed: Data) throws -> String {
        // Pin the whole stream, including deflate padding. Never allocate based on file contents.
        let invalid = ProviderPluginError.load("Invalid bundled \(self.name).blood")
        guard packed.count == self.packedSize,
              SHA256.hash(data: packed).map({ String(format: "%02x", $0) }).joined() == self.digest
        else { throw invalid }

        var source = Data(count: self.sourceSize)
        var size = uLongf(self.sourceSize)
        let status = source.withUnsafeMutableBytes { output in
            packed.withUnsafeBytes { input in
                uncompress(
                    output.bindMemory(to: Bytef.self).baseAddress,
                    &size,
                    input.bindMemory(to: Bytef.self).baseAddress,
                    uLong(input.count))
            }
        }
        guard status == Z_OK, size == self.sourceSize,
              let text = String(data: source, encoding: .utf8)
        else { throw invalid }
        return text
    }
}
