import Foundation
import LocLib

let args = CommandLine.arguments
let dir = args.count > 1 && !args[1].hasPrefix("-") ? args[1] : "."
let json = args.contains("--json")

var stats: [String: LangStats] = [:]
walk(URL(fileURLWithPath: dir), stats: &stats)

if json {
    print(formatJSON(stats))
} else {
    print(formatTable(stats))
}
