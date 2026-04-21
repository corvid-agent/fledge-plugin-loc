# fledge-plugin-loc

A [fledge](https://github.com/CorvidLabs/fledge) plugin that counts lines of code by language.

Built in Swift — ships as a pre-built native binary (arm64 macOS). No Swift toolchain required to use.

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

# JSON output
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

## Rebuilding

If you need to rebuild from source:

```bash
swift build -c release
cp .build/release/fledge-plugin-loc bin/fledge-loc
```

## License

MIT
