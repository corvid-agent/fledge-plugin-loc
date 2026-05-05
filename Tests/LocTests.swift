import XCTest
import Foundation
@testable import LocLib

final class ClassifyLineTests: XCTestCase {

    func testBlankLines() {
        XCTAssertEqual(classifyLine("", language: "Rust"), .blank)
        XCTAssertEqual(classifyLine("   ", language: "Python"), .blank)
        XCTAssertEqual(classifyLine("\t", language: "Go"), .blank)
    }

    func testCommentLines() {
        XCTAssertEqual(classifyLine("// hello", language: "Rust"), .comment)
        XCTAssertEqual(classifyLine("  // indented", language: "Swift"), .comment)
        XCTAssertEqual(classifyLine("# comment", language: "Python"), .comment)
        XCTAssertEqual(classifyLine("-- lua comment", language: "Lua"), .comment)
    }

    func testCodeLines() {
        XCTAssertEqual(classifyLine("let x = 1", language: "Swift"), .code)
        XCTAssertEqual(classifyLine("fn main() {", language: "Rust"), .code)
        XCTAssertEqual(classifyLine("def foo():", language: "Python"), .code)
    }

    func testCommentPrefixNotAppliedToWrongLanguage() {
        // "#" is a comment in Python but not in Rust
        XCTAssertEqual(classifyLine("# not a rust comment", language: "Rust"), .code)
    }
}

final class CountLinesTests: XCTestCase {

    func testBasicSwift() {
        let content = """
        // A comment
        let x = 1

        let y = 2
        """
        let stats = countLines(in: content, language: "Swift")
        XCTAssertEqual(stats.files, 1)
        XCTAssertEqual(stats.comment, 1)
        XCTAssertEqual(stats.code, 2)
        XCTAssertEqual(stats.blank, 1)
        XCTAssertEqual(stats.total, 4)
    }

    func testPython() {
        let content = """
        # header
        import os

        def main():
            pass
        """
        let stats = countLines(in: content, language: "Python")
        XCTAssertEqual(stats.comment, 1)
        XCTAssertEqual(stats.code, 3)
        XCTAssertEqual(stats.blank, 1)
    }

    func testEmptyContent() {
        let stats = countLines(in: "", language: "Rust")
        XCTAssertEqual(stats.files, 1)
        XCTAssertEqual(stats.code, 0)
        XCTAssertEqual(stats.comment, 0)
        XCTAssertEqual(stats.blank, 1)
    }
}

final class ExtensionMappingTests: XCTestCase {

    func testCommonExtensions() {
        XCTAssertEqual(extensions["rs"], "Rust")
        XCTAssertEqual(extensions["swift"], "Swift")
        XCTAssertEqual(extensions["py"], "Python")
        XCTAssertEqual(extensions["ts"], "TypeScript")
        XCTAssertEqual(extensions["tsx"], "TypeScript")
        XCTAssertEqual(extensions["yml"], "YAML")
        XCTAssertEqual(extensions["yaml"], "YAML")
    }
}

final class SkipDirsTests: XCTestCase {

    func testContainsExpected() {
        XCTAssertTrue(skipDirs.contains(".git"))
        XCTAssertTrue(skipDirs.contains("node_modules"))
        XCTAssertTrue(skipDirs.contains("target"))
        XCTAssertTrue(skipDirs.contains(".build"))
    }
}

final class WalkTests: XCTestCase {

    func testCountsFiles() throws {
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("loc-test-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let rustFile = tmp.appendingPathComponent("main.rs")
        try "fn main() {\n    println!(\"hi\");\n}\n"
            .write(to: rustFile, atomically: true, encoding: .utf8)

        let pyFile = tmp.appendingPathComponent("script.py")
        try "# script\nimport sys\n\nprint(sys.argv)\n"
            .write(to: pyFile, atomically: true, encoding: .utf8)

        var stats: [String: LangStats] = [:]
        walk(tmp, stats: &stats)

        XCTAssertEqual(stats["Rust"]?.files, 1)
        XCTAssertEqual(stats["Rust"]?.code, 3)
        XCTAssertEqual(stats["Python"]?.files, 1)
        XCTAssertEqual(stats["Python"]?.comment, 1)
        XCTAssertEqual(stats["Python"]?.code, 2)
        XCTAssertEqual(stats["Python"]?.blank, 1)
    }

    func testSkipsGitDir() throws {
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("loc-test-\(UUID().uuidString)")
        let gitDir = tmp.appendingPathComponent(".git")
        try FileManager.default.createDirectory(at: gitDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let hiddenFile = gitDir.appendingPathComponent("config.rs")
        try "let x = 1\n"
            .write(to: hiddenFile, atomically: true, encoding: .utf8)

        var stats: [String: LangStats] = [:]
        walk(tmp, stats: &stats)

        XCTAssertNil(stats["Rust"])
    }

    func testSkipsNodeModules() throws {
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("loc-test-\(UUID().uuidString)")
        let nmDir = tmp.appendingPathComponent("node_modules")
        try FileManager.default.createDirectory(at: nmDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let jsFile = nmDir.appendingPathComponent("index.js")
        try "const x = 1;\n"
            .write(to: jsFile, atomically: true, encoding: .utf8)

        var stats: [String: LangStats] = [:]
        walk(tmp, stats: &stats)

        XCTAssertNil(stats["JavaScript"])
    }
}

final class FormatTests: XCTestCase {

    func testTableEmpty() {
        let result = formatTable([:])
        XCTAssertEqual(result, "No source files found.")
    }

    func testTableContainsLanguage() {
        let stats: [String: LangStats] = [
            "Rust": LangStats(files: 2, code: 100, blank: 20, comment: 10)
        ]
        let result = formatTable(stats)
        XCTAssertTrue(result.contains("Rust"))
        XCTAssertTrue(result.contains("100"))
        XCTAssertTrue(result.contains("Total"))
    }

    func testJSONStructure() {
        let stats: [String: LangStats] = [
            "Swift": LangStats(files: 1, code: 50, blank: 5, comment: 3)
        ]
        let result = formatJSON(stats)
        XCTAssertTrue(result.contains("\"language\""))
        XCTAssertTrue(result.contains("\"Swift\""))
        XCTAssertTrue(result.contains("\"code\""))
        XCTAssertTrue(result.contains("50"))
    }

    func testJSONEmpty() {
        let result = formatJSON([:])
        XCTAssertEqual(result, "[\n\n]")
    }
}
