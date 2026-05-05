import Foundation

public struct LangStats: Equatable {
    public var files: Int = 0
    public var code: Int = 0
    public var blank: Int = 0
    public var comment: Int = 0
    public var total: Int { code + blank + comment }

    public init(files: Int = 0, code: Int = 0, blank: Int = 0, comment: Int = 0) {
        self.files = files
        self.code = code
        self.blank = blank
        self.comment = comment
    }
}

public let skipDirs: Set<String> = [
    ".git", "node_modules", "target", ".build", "vendor",
    "dist", "__pycache__", "Pods", "DerivedData",
]

public let extensions: [String: String] = [
    "rs": "Rust", "swift": "Swift", "ts": "TypeScript", "tsx": "TypeScript",
    "js": "JavaScript", "jsx": "JavaScript", "py": "Python", "go": "Go",
    "rb": "Ruby", "java": "Java", "kt": "Kotlin", "c": "C", "h": "C",
    "cpp": "C++", "hpp": "C++", "cs": "C#", "m": "Objective-C",
    "toml": "TOML", "yaml": "YAML", "yml": "YAML", "json": "JSON",
    "md": "Markdown", "html": "HTML", "css": "CSS", "scss": "SCSS",
    "sh": "Shell", "bash": "Shell", "zsh": "Shell",
    "sql": "SQL", "proto": "Protobuf", "zig": "Zig", "lua": "Lua",
]

public let commentPrefixes: [String: [String]] = [
    "Rust": ["//"], "Swift": ["//"], "TypeScript": ["//"],
    "JavaScript": ["//"], "Python": ["#"], "Go": ["//"],
    "Ruby": ["#"], "Java": ["//"], "Kotlin": ["//"],
    "C": ["//"], "C++": ["//"], "C#": ["//"],
    "Shell": ["#"], "TOML": ["#"], "YAML": ["#"],
    "Zig": ["//"], "Lua": ["--"],
]

public func classifyLine(_ line: String, language: String) -> LineKind {
    let trimmed = line.trimmingCharacters(in: .whitespaces)
    if trimmed.isEmpty {
        return .blank
    }
    let prefixes = commentPrefixes[language] ?? []
    if prefixes.contains(where: { trimmed.hasPrefix($0) }) {
        return .comment
    }
    return .code
}

public enum LineKind {
    case code
    case blank
    case comment
}

public func countLines(in content: String, language: String) -> LangStats {
    let lines = content.components(separatedBy: .newlines)
    var s = LangStats()
    s.files = 1

    for line in lines {
        switch classifyLine(line, language: language) {
        case .blank:
            s.blank += 1
        case .comment:
            s.comment += 1
        case .code:
            s.code += 1
        }
    }
    return s
}

public func walk(_ dir: URL, stats: inout [String: LangStats]) {
    let fm = FileManager.default
    guard let items = try? fm.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: [.isDirectoryKey],
        options: [.skipsHiddenFiles]
    ) else { return }

    for item in items {
        let name = item.lastPathComponent
        let isDir = (try? item.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false

        if isDir {
            if !skipDirs.contains(name) {
                walk(item, stats: &stats)
            }
        } else {
            let ext = item.pathExtension.lowercased()
            guard let lang = extensions[ext] else { continue }

            guard let content = try? String(contentsOf: item, encoding: .utf8) else { continue }
            let result = countLines(in: content, language: lang)

            var existing = stats[lang] ?? LangStats()
            existing.files += result.files
            existing.code += result.code
            existing.blank += result.blank
            existing.comment += result.comment
            stats[lang] = existing
        }
    }
}

public func formatTable(_ stats: [String: LangStats]) -> String {
    if stats.isEmpty {
        return "No source files found."
    }

    var output = ""
    let sorted = stats.sorted { $0.value.code > $1.value.code }
    let maxLang = max(sorted.map { $0.key.count }.max() ?? 0, 8)

    let header = String(format: "%-\(maxLang)@  %6@  %8@  %8@  %8@  %8@",
                        "Language" as NSString, "Files" as NSString,
                        "Code" as NSString, "Comment" as NSString,
                        "Blank" as NSString, "Total" as NSString)
    output += header + "\n"
    output += String(repeating: "-", count: header.count) + "\n"

    var totalStats = LangStats()
    for (lang, s) in sorted {
        output += String(format: "%-\(maxLang)@  %6d  %8d  %8d  %8d  %8d",
                         lang as NSString, s.files, s.code, s.comment, s.blank, s.total) + "\n"
        totalStats.files += s.files
        totalStats.code += s.code
        totalStats.comment += s.comment
        totalStats.blank += s.blank
    }

    output += String(repeating: "-", count: header.count) + "\n"
    output += String(format: "%-\(maxLang)@  %6d  %8d  %8d  %8d  %8d",
                     "Total" as NSString, totalStats.files, totalStats.code,
                     totalStats.comment, totalStats.blank, totalStats.total)
    return output
}

public func formatJSON(_ stats: [String: LangStats]) -> String {
    var entries: [[String: Any]] = []
    for (lang, s) in stats.sorted(by: { $0.value.code > $1.value.code }) {
        entries.append([
            "language": lang, "files": s.files,
            "code": s.code, "comment": s.comment,
            "blank": s.blank, "total": s.total,
        ])
    }
    if let data = try? JSONSerialization.data(withJSONObject: entries, options: .prettyPrinted),
       let str = String(data: data, encoding: .utf8) {
        return str
    }
    return "[]"
}
