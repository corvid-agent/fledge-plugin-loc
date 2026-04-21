import Foundation

struct LangStats {
    var files: Int = 0
    var code: Int = 0
    var blank: Int = 0
    var comment: Int = 0
    var total: Int { code + blank + comment }
}

let skipDirs: Set<String> = [
    ".git", "node_modules", "target", ".build", "vendor",
    "dist", "__pycache__", "Pods", "DerivedData",
]

let extensions: [String: String] = [
    "rs": "Rust", "swift": "Swift", "ts": "TypeScript", "tsx": "TypeScript",
    "js": "JavaScript", "jsx": "JavaScript", "py": "Python", "go": "Go",
    "rb": "Ruby", "java": "Java", "kt": "Kotlin", "c": "C", "h": "C",
    "cpp": "C++", "hpp": "C++", "cs": "C#", "m": "Objective-C",
    "toml": "TOML", "yaml": "YAML", "yml": "YAML", "json": "JSON",
    "md": "Markdown", "html": "HTML", "css": "CSS", "scss": "SCSS",
    "sh": "Shell", "bash": "Shell", "zsh": "Shell",
    "sql": "SQL", "proto": "Protobuf", "zig": "Zig", "lua": "Lua",
]

let commentPrefixes: [String: [String]] = [
    "Rust": ["//"], "Swift": ["//"], "TypeScript": ["//"],
    "JavaScript": ["//"], "Python": ["#"], "Go": ["//"],
    "Ruby": ["#"], "Java": ["//"], "Kotlin": ["//"],
    "C": ["//"], "C++": ["//"], "C#": ["//"],
    "Shell": ["#"], "TOML": ["#"], "YAML": ["#"],
    "Zig": ["//"], "Lua": ["--"],
]

func walk(_ dir: URL, stats: inout [String: LangStats]) {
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
            let lines = content.components(separatedBy: .newlines)
            let prefixes = commentPrefixes[lang] ?? []

            var s = stats[lang] ?? LangStats()
            s.files += 1

            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    s.blank += 1
                } else if prefixes.contains(where: { trimmed.hasPrefix($0) }) {
                    s.comment += 1
                } else {
                    s.code += 1
                }
            }
            stats[lang] = s
        }
    }
}

func printTable(_ stats: [String: LangStats]) {
    if stats.isEmpty {
        print("No source files found.")
        return
    }

    let sorted = stats.sorted { $0.value.code > $1.value.code }
    let maxLang = max(sorted.map { $0.key.count }.max() ?? 0, 8)

    let header = String(format: "%-\(maxLang)@  %6@  %8@  %8@  %8@  %8@",
                        "Language" as NSString, "Files" as NSString,
                        "Code" as NSString, "Comment" as NSString,
                        "Blank" as NSString, "Total" as NSString)
    print(header)
    print(String(repeating: "-", count: header.count))

    var totalStats = LangStats()
    for (lang, s) in sorted {
        print(String(format: "%-\(maxLang)@  %6d  %8d  %8d  %8d  %8d",
                     lang as NSString, s.files, s.code, s.comment, s.blank, s.total))
        totalStats.files += s.files
        totalStats.code += s.code
        totalStats.comment += s.comment
        totalStats.blank += s.blank
    }

    print(String(repeating: "-", count: header.count))
    print(String(format: "%-\(maxLang)@  %6d  %8d  %8d  %8d  %8d",
                 "Total" as NSString, totalStats.files, totalStats.code,
                 totalStats.comment, totalStats.blank, totalStats.total))
}

func printJSON(_ stats: [String: LangStats]) {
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
        print(str)
    }
}

let args = CommandLine.arguments
let dir = args.count > 1 && !args[1].hasPrefix("-") ? args[1] : "."
let json = args.contains("--json")

var stats: [String: LangStats] = [:]
walk(URL(fileURLWithPath: dir), stats: &stats)

if json {
    printJSON(stats)
} else {
    printTable(stats)
}
