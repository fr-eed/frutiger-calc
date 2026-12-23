import Foundation

struct CommandRun {
    let output: String
    let errorOutput: String
    let exitCode: Int32
}

let packageFolder = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()

func makeGitEnvironment() -> [String: String] {
    var environment = ProcessInfo.processInfo.environment

    environment["GIT_DIR"] = nil
    environment["GIT_WORK_TREE"] = nil
    environment["GIT_INDEX_FILE"] = nil
    environment["GIT_CONFIG_GLOBAL"] = "/dev/null"
    environment["GIT_CONFIG_NOSYSTEM"] = "1"
    environment["GIT_AUTHOR_NAME"] = "Script Tests"
    environment["GIT_AUTHOR_EMAIL"] = "script-tests@example.invalid"
    environment["GIT_COMMITTER_NAME"] = "Script Tests"
    environment["GIT_COMMITTER_EMAIL"] = "script-tests@example.invalid"

    return environment
}

func readTrimmedText(from pipe: Pipe) -> String {
    let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
    let outputText = String(decoding: outputData, as: UTF8.self)

    return outputText.trimmingCharacters(in: .whitespacesAndNewlines)
}

func runCommand(_ arguments: [String], in folder: URL) throws -> CommandRun {
    let process = Process()
    let outputPipe = Pipe()
    let errorPipe = Pipe()

    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = arguments
    process.currentDirectoryURL = folder
    process.environment = makeGitEnvironment()
    process.standardOutput = outputPipe
    process.standardError = errorPipe

    try process.run()

    let output = readTrimmedText(from: outputPipe)
    let errorOutput = readTrimmedText(from: errorPipe)

    process.waitUntilExit()

    return CommandRun(output: output, errorOutput: errorOutput, exitCode: process.terminationStatus)
}

func makeScratchRepository() throws -> URL {
    let fileManager = FileManager.default
    let folderName = "frutiger-calc-script-tests-" + UUID().uuidString
    let repositoryFolder = fileManager.temporaryDirectory.appendingPathComponent(folderName)
    let scriptsFolder = repositoryFolder.appendingPathComponent("Scripts")
    let versionFolder = repositoryFolder.appendingPathComponent("Sources/CalculatorApp")

    try fileManager.createDirectory(at: scriptsFolder, withIntermediateDirectories: true)
    try fileManager.createDirectory(at: versionFolder, withIntermediateDirectories: true)

    for scriptName in ["generate_version.sh", "read_plain_version.sh"] {
        let sourceFile = packageFolder.appendingPathComponent("Scripts/" + scriptName)
        let targetFile = scriptsFolder.appendingPathComponent(scriptName)

        try fileManager.copyItem(at: sourceFile, to: targetFile)
    }

    _ = try runCommand(["git", "init", "--quiet"], in: repositoryFolder)
    _ = try runCommand(["git", "add", "Scripts"], in: repositoryFolder)
    _ = try runCommand(["git", "commit", "--quiet", "-m", "Add the scripts"], in: repositoryFolder)

    return repositoryFolder
}

func addEmptyCommit(in repositoryFolder: URL) throws {
    _ = try runCommand(["git", "commit", "--quiet", "--allow-empty", "-m", "Change nothing"], in: repositoryFolder)
}

func addTag(_ tagName: String, in repositoryFolder: URL) throws {
    _ = try runCommand(["git", "tag", tagName], in: repositoryFolder)
}

func readShortHash(in repositoryFolder: URL) throws -> String {
    let hashRun = try runCommand(["git", "rev-parse", "HEAD"], in: repositoryFolder)
    let shortHash = hashRun.output.prefix(8)

    return String(shortHash)
}

func readVersionFile(in repositoryFolder: URL) throws -> String {
    let versionFile = repositoryFolder.appendingPathComponent("Sources/CalculatorApp/version.swift")

    return try String(contentsOf: versionFile, encoding: .utf8)
}

func removeScratchRepository(_ repositoryFolder: URL) {
    try? FileManager.default.removeItem(at: repositoryFolder)
}
