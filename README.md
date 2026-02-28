# AXe for Intel Macs

The [AXe CLI](https://github.com/cameroncooke/AXe) Homebrew formula ships an arm64-only binary, which doesn't run on Intel (x86_64) Macs:

```
Bad CPU type in executable
```

This repo provides a build script that compiles AXe from source for x86_64 and installs it into the Homebrew Cellar.

## The Problem

The AXe Homebrew formula downloads a prebuilt arm64 binary from GitHub releases. The bundled IDB frameworks are universal (x86_64 + arm64), but the `axe` executable itself is arm64-only.

The root cause is in AXe's `build.sh` which [hardcodes the arm64 build path](https://github.com/cameroncooke/AXe/blob/main/scripts/build.sh#L402):

```bash
local executable_source=".build/arm64-apple-macosx/${build_config}/axe"
```

## Fix

### Prerequisites

- macOS on an Intel Mac
- Xcode with command-line tools
- AXe installed via Homebrew (for the universal frameworks):

```bash
brew install cameroncooke/axe/axe
```

### Install

```bash
git clone https://github.com/YOUR_USERNAME/axe-universal.git
cd axe-universal
chmod +x build-x86.sh
./build-x86.sh
```

### Verify

```bash
axe --version
axe list-simulators
```

## Notes

- Running `brew upgrade axe` will overwrite the x86_64 binary with arm64 again. Re-run `build-x86.sh` after upgrading.
- The proper fix would be for the upstream AXe project to ship a universal binary or detect the host architecture in `build.sh`.

## License

MIT
