# fledge-plugin-loc

Fledge plugin: count lines of code by language. Built in Swift.

A [fledge](https://github.com/CorvidLabs/fledge) plugin that walks your project tree, classifies source files by language, and prints a breakdown of code, comment, and blank lines. Supports 25+ languages out of the box. Ships as a pre-built native binary (arm64 macOS) so no Swift toolchain is required to use it.

## Supported Languages

Rust, Swift, TypeScript, JavaScript, Python, Go, Ruby, Java, Kotlin, C, C++, C#, Objective-C, TOML, YAML, JSON, Markdown, HTML, CSS, SCSS, Shell, SQL, Protobuf, Zig, Lua.

## Install

```bash
fledge plugin install corvid-agent/fledge-plugin-loc
```

## Usage

```bash
# Count LOC in current directory
fledge loc

# Count LOC in a specific directory
fledge loc src/

# JSON output (for scripting / piping)
fledge loc --json
```

## Example Output

```
Language  Files      Code   Comment     Blank     Total
----------------------------------------------------------
Rust          12      1847       203       412      2462
TOML           3        87         4        18       109
Markdown       2        45         0        12        57
----------------------------------------------------------
Total         17      1979       207       442      2628
```

## How It Works

1. Recursively walks the directory tree, skipping common non-source directories (`.git`, `node_modules`, `target`, `.build`, `vendor`, etc.).
2. Maps file extensions to languages (e.g., `.rs` -> Rust, `.py` -> Python).
3. Classifies each line as code, comment, or blank using language-specific comment prefixes.
4. Aggregates stats per language and prints a sorted table or JSON array.

## Building from Source

Requires Swift 5.9+.

```bash
swift build -c release
cp .build/release/fledge-plugin-loc bin/fledge-loc
```

## Running Tests

```bash
swift test
```

## License

MIT
