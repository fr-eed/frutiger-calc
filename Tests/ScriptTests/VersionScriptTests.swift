import Foundation
import Testing

@Suite("Version text and plist number")
struct VersionScriptTests {
    @Test("on a tagged commit the version is the tag")
    func readsVersionOnTaggedCommit() throws {
        let repositoryFolder = try makeScratchRepository()
        defer { removeScratchRepository(repositoryFolder) }

        try addTag("v1.0.1", in: repositoryFolder)

        let versionRun = try runCommand(["sh", "Scripts/generate_version.sh"], in: repositoryFolder)
        let versionFileText = try readVersionFile(in: repositoryFolder)
        let plainRun = try runCommand(["sh", "Scripts/read_plain_version.sh"], in: repositoryFolder)

        #expect(versionRun.exitCode == 0)
        #expect(versionRun.output == "v1.0.1")
        #expect(versionFileText == "let appVersion = \"v1.0.1\"\n")
        #expect(plainRun.exitCode == 0)
        #expect(plainRun.output == "1.0.1")
    }

    @Test("on an untagged commit the version is the last tag, a dash and 8 characters of the hash")
    func readsVersionOnUntaggedCommit() throws {
        let repositoryFolder = try makeScratchRepository()
        defer { removeScratchRepository(repositoryFolder) }

        try addTag("v1.0.1", in: repositoryFolder)
        try addEmptyCommit(in: repositoryFolder)

        let shortHash = try readShortHash(in: repositoryFolder)
        let expectedVersion = "v1.0.1-" + shortHash
        let versionRun = try runCommand(["sh", "Scripts/generate_version.sh"], in: repositoryFolder)
        let versionFileText = try readVersionFile(in: repositoryFolder)
        let plainRun = try runCommand(["sh", "Scripts/read_plain_version.sh"], in: repositoryFolder)

        #expect(shortHash.count == 8)
        #expect(versionRun.exitCode == 0)
        #expect(versionRun.output == expectedVersion)
        #expect(versionFileText == "let appVersion = \"\(expectedVersion)\"\n")
        #expect(plainRun.exitCode == 0)
        #expect(plainRun.output == "1.0.1")
    }

    @Test("a tag that does not start with v is not a release tag")
    func ignoresTagWithoutPrefix() throws {
        let repositoryFolder = try makeScratchRepository()
        defer { removeScratchRepository(repositoryFolder) }

        try addTag("v1.0.0", in: repositoryFolder)
        try addEmptyCommit(in: repositoryFolder)
        try addTag("nightly", in: repositoryFolder)

        let shortHash = try readShortHash(in: repositoryFolder)
        let versionRun = try runCommand(["sh", "Scripts/generate_version.sh"], in: repositoryFolder)

        #expect(versionRun.output == "v1.0.0-" + shortHash)
    }

    @Test("with no tag the scripts stop with an error")
    func stopsWithoutTag() throws {
        let repositoryFolder = try makeScratchRepository()
        defer { removeScratchRepository(repositoryFolder) }

        let versionRun = try runCommand(["sh", "Scripts/generate_version.sh"], in: repositoryFolder)
        let plainRun = try runCommand(["sh", "Scripts/read_plain_version.sh"], in: repositoryFolder)

        #expect(versionRun.exitCode != 0)
        #expect(versionRun.output == "")
        #expect(versionRun.errorOutput.contains("no release tag found"))
        #expect(plainRun.exitCode != 0)
        #expect(plainRun.output == "")
    }
}
