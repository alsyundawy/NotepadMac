/*
 *
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * https://github.com/alsyundawy/NotepadMac
 * ALSYUNDAWY IT SOLUTION <https://alsyundawy.com>
 *
 * NotepadMac is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * NotepadMac is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with NotepadMac.  If not, see <https://www.gnu.org/licenses/>.
 */

import Darwin
import Foundation

public enum GitLineStatus: Equatable, Hashable {
    case added
    case modified
    case deleted

    var markerNumber: Int {
        switch self {
        case .added: return 21
        case .modified: return 22
        case .deleted: return 23
        }
    }
}

public struct GitLineMarker: Equatable, Hashable {
    public let line: Int
    public let status: GitLineStatus

    public init(line: Int, status: GitLineStatus) {
        self.line = line
        self.status = status
    }
}

public struct GitRepositoryInfo: Equatable {
    public let rootPath: String
    public let branch: String

    public init(rootPath: String, branch: String) {
        self.rootPath = rootPath
        self.branch = branch
    }
}

/// Asynchronous `/usr/bin/git` CLI inspector for gutter change markers and branch status.
public final class GitGutterService {
    public static let shared = GitGutterService()

    private static let gitExecutablePath = "/usr/bin/git"
    private static let commandTimeoutSeconds: TimeInterval = 3.0
    private static let maxStdoutBytes = 1_048_576
    private static let maxLiveDiffBytes = 512_000
    private static let maxUntrackedMarkers = 2_000

    private let workQueue = DispatchQueue(
        label: "com.alsyundawy.notepadmac.gitgutter",
        qos: .utility
    )

    public init() {}

    public func inspectFileAsync(
        at fileURL: URL?,
        liveContent: String? = nil,
        generation: Int,
        completion: @escaping (GitRepositoryInfo?, [GitLineMarker], Int) -> Void
    ) {
        guard let targetURL = fileURL else {
            DispatchQueue.main.async {
                completion(nil, [], generation)
            }
            return
        }
        workQueue.async {
            let result = self.inspectFile(at: targetURL, liveContent: liveContent)
            DispatchQueue.main.async {
                completion(result.repo, result.markers, generation)
            }
        }
    }

    public func inspectFile(
        at fileURL: URL,
        liveContent: String? = nil
    ) -> (repo: GitRepositoryInfo?, markers: [GitLineMarker]) {
        guard FileManager.default.isExecutableFile(atPath: Self.gitExecutablePath) else {
            return (nil, [])
        }
        let resolvedFile = fileURL.resolvingSymlinksInPath()
        let parentDir = resolvedFile.deletingLastPathComponent()
        guard FileManager.default.fileExists(atPath: parentDir.path) else {
            return (nil, [])
        }

        guard let topOut = runGit(["rev-parse", "--show-toplevel"], in: parentDir),
              topOut.exitCode == 0 else {
            return (nil, [])
        }
        let rootPath = topOut.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rootPath.isEmpty else { return (nil, []) }

        let branch = resolveBranchName(in: parentDir)
        let repoInfo = GitRepositoryInfo(rootPath: rootPath, branch: branch)

        if let content = liveContent,
           content.utf8.count <= Self.maxLiveDiffBytes,
           let relativePath = computeRelativePath(file: resolvedFile, repoRootPath: rootPath),
           let headBlob = runGit(["show", "HEAD:\(relativePath)"], in: URL(fileURLWithPath: rootPath)),
           headBlob.exitCode == 0 {
            return (repoInfo, markersFromBufferComparison(headText: headBlob.stdout, currentText: content))
        }

        if let diffRes = runGit(
            ["diff", "--unified=0", "--no-ext-diff", "--no-textconv", "--no-renames", "HEAD", "--", resolvedFile.lastPathComponent],
            in: parentDir
        ), diffRes.exitCode == 0 {
            let markers = parseUnifiedDiff(diffRes.stdout)
            if !markers.isEmpty {
                return (repoInfo, markers)
            }
        }

        if let statusRes = runGit(["status", "--porcelain", "--", resolvedFile.lastPathComponent], in: parentDir),
           statusRes.exitCode == 0 {
            let trimmedStatus = statusRes.stdout.trimmingCharacters(in: .newlines)
            if trimmedStatus.hasPrefix("??") || trimmedStatus.hasPrefix("A") {
                let text = liveContent ?? (try? String(contentsOf: resolvedFile, encoding: .utf8)) ?? ""
                let lineCount = max(1, min(text.components(separatedBy: "\n").count, Self.maxUntrackedMarkers))
                return (repoInfo, (1...lineCount).map { GitLineMarker(line: $0, status: .added) })
            }
        }

        return (repoInfo, [])
    }

    public func parseUnifiedDiff(_ diffOutput: String) -> [GitLineMarker] {
        guard !diffOutput.isEmpty else { return [] }
        var markers: [GitLineMarker] = []

        for rawLine in diffOutput.components(separatedBy: "\n") {
            guard rawLine.hasPrefix("@@ "), let hunk = parseHunkHeader(rawLine) else {
                continue
            }
            if hunk.oldCount == 0 && hunk.newCount > 0 {
                for offset in 0..<hunk.newCount {
                    markers.append(GitLineMarker(line: hunk.newStart + offset, status: .added))
                }
            } else if hunk.oldCount > 0 && hunk.newCount == 0 {
                markers.append(GitLineMarker(line: max(1, hunk.newStart), status: .deleted))
            } else if hunk.oldCount > 0 && hunk.newCount > 0 {
                let modifiedCount = min(hunk.oldCount, hunk.newCount)
                for offset in 0..<modifiedCount {
                    markers.append(GitLineMarker(line: hunk.newStart + offset, status: .modified))
                }
                if hunk.newCount > hunk.oldCount {
                    for offset in hunk.oldCount..<hunk.newCount {
                        markers.append(GitLineMarker(line: hunk.newStart + offset, status: .added))
                    }
                }
            }
        }
        return markers
    }

    // MARK: - Private Helpers

    private func markersFromBufferComparison(headText: String, currentText: String) -> [GitLineMarker] {
        let rows = DocumentDiffService.compare(left: headText, right: currentText)
        var markers: [GitLineMarker] = []
        var lastKnownLine = 1
        for row in rows {
            if let rLine = row.rightLine {
                lastKnownLine = rLine
            }
            switch row.kind {
            case .unchanged:
                break
            case .inserted:
                if let rLine = row.rightLine {
                    markers.append(GitLineMarker(line: rLine, status: .added))
                }
            case .modified:
                if let rLine = row.rightLine {
                    markers.append(GitLineMarker(line: rLine, status: .modified))
                }
            case .deleted:
                markers.append(GitLineMarker(line: max(1, lastKnownLine), status: .deleted))
            }
        }
        return markers
    }

    private struct DiffHunk {
        let oldCount: Int
        let newStart: Int
        let newCount: Int
    }

    private func parseHunkHeader(_ line: String) -> DiffHunk? {
        guard let endRange = line.range(of: " @@", range: line.index(line.startIndex, offsetBy: 3)..<line.endIndex) else {
            return nil
        }
        let body = String(line[line.index(line.startIndex, offsetBy: 3)..<endRange.lowerBound])
        let parts = body.split(separator: " ")
        guard parts.count >= 2,
              parts[0].hasPrefix("-"),
              parts[1].hasPrefix("+") else {
            return nil
        }

        let oldSpec = parts[0].dropFirst().split(separator: ",", maxSplits: 1)
        let newSpec = parts[1].dropFirst().split(separator: ",", maxSplits: 1)
        guard let newStart = Int(newSpec[0]) else {
            return nil
        }
        let oldCount = oldSpec.count > 1 ? (Int(oldSpec[1]) ?? 1) : 1
        let newCount = newSpec.count > 1 ? (Int(newSpec[1]) ?? 1) : 1
        return DiffHunk(oldCount: oldCount, newStart: newStart, newCount: newCount)
    }

    private func resolveBranchName(in directory: URL) -> String {
        if let sym = runGit(["symbolic-ref", "--short", "HEAD"], in: directory), sym.exitCode == 0 {
            let trimmed = sym.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return trimmed }
        }
        if let sha = runGit(["rev-parse", "--short", "HEAD"], in: directory), sha.exitCode == 0 {
            let trimmed = sha.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return trimmed }
        }
        return "HEAD"
    }

    private func computeRelativePath(file: URL, repoRootPath: String) -> String? {
        let rootComps = URL(fileURLWithPath: repoRootPath).resolvingSymlinksInPath().pathComponents
        let fileComps = file.pathComponents
        guard fileComps.count > rootComps.count else { return nil }
        let matchedExact = Array(fileComps.prefix(rootComps.count)) == rootComps
        let matchedCaseFold = zip(fileComps.prefix(rootComps.count), rootComps).allSatisfy {
            $0.caseInsensitiveCompare($1) == .orderedSame
        }
        guard matchedExact || matchedCaseFold else { return nil }
        return fileComps.dropFirst(rootComps.count).joined(separator: "/")
    }

    private func sanitizedGitEnvironment() -> [String: String] {
        var env = ProcessInfo.processInfo.environment
        let blockedKeys = [
            "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_OBJECT_DIRECTORY",
            "GIT_ALTERNATE_OBJECT_DIRECTORIES", "GIT_CONFIG", "GIT_CONFIG_PARAMETERS",
            "GIT_CONFIG_COUNT", "GIT_EXTERNAL_DIFF", "GIT_EXEC_PATH"
        ]
        for key in blockedKeys {
            env.removeValue(forKey: key)
        }
        env["GIT_OPTIONAL_LOCKS"] = "0"
        env["GIT_TERMINAL_PROMPT"] = "0"
        env["GIT_CONFIG_NOSYSTEM"] = "1"
        return env
    }

    private func runGit(_ arguments: [String], in directory: URL) -> (exitCode: Int32, stdout: String)? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: Self.gitExecutablePath)
        process.arguments = [
            "--no-pager",
            "-c", "core.fsmonitor=false",
            "-c", "color.ui=false",
            "-c", "diff.external=false",
            "-c", "core.quotePath=false",
            "-c", "protocol.file.allow=never"
        ] + arguments
        process.currentDirectoryURL = directory
        process.environment = sanitizedGitEnvironment()

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        let outLock = NSLock()
        var outBuffer = Data()
        var exceededLimit = false

        let readGroup = DispatchGroup()
        readGroup.enter()
        DispatchQueue.global(qos: .utility).async {
            let handle = stdoutPipe.fileHandleForReading
            while true {
                let chunk = handle.availableData
                if chunk.isEmpty { break }
                outLock.lock()
                if outBuffer.count + chunk.count > Self.maxStdoutBytes {
                    exceededLimit = true
                    outLock.unlock()
                    if process.isRunning {
                        process.terminate()
                    }
                    break
                }
                outBuffer.append(chunk)
                outLock.unlock()
            }
            try? handle.close()
            readGroup.leave()
        }

        readGroup.enter()
        DispatchQueue.global(qos: .utility).async {
            let handle = stderrPipe.fileHandleForReading
            while !handle.availableData.isEmpty {}
            try? handle.close()
            readGroup.leave()
        }

        let exitSemaphore = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in
            exitSemaphore.signal()
        }

        do {
            try process.run()
        } catch {
            try? stdoutPipe.fileHandleForReading.close()
            try? stderrPipe.fileHandleForReading.close()
            return nil
        }

        if exitSemaphore.wait(timeout: .now() + Self.commandTimeoutSeconds) == .timedOut {
            process.terminate()
            if exitSemaphore.wait(timeout: .now() + 0.3) == .timedOut && process.isRunning {
                kill(process.processIdentifier, SIGKILL)
                _ = exitSemaphore.wait(timeout: .now() + 0.3)
            }
            process.waitUntilExit()
            _ = readGroup.wait(timeout: .now() + 0.5)
            return nil
        }

        process.waitUntilExit()
        guard readGroup.wait(timeout: .now() + 1.0) == .success else {
            return nil
        }

        outLock.lock()
        let isOversize = exceededLimit
        let captured = outBuffer
        outLock.unlock()
        guard !isOversize, let stdout = String(data: captured, encoding: .utf8) else {
            return nil
        }
        return (process.terminationStatus, stdout)
    }
}
