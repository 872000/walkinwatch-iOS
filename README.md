# WalkInWatch iOS Tooling

## Swift compile check

Run `scripts/check_swift_compile.sh` from the `walkinwatch-ios` directory to verify the Xcode project still compiles.

```bash
./scripts/check_swift_compile.sh
```

The script builds the `walkinwatch-ios` scheme against the iOS Simulator SDK with code signing disabled, so it works locally and in CI. Use the optional flags (`--scheme`, `--configuration`, `--sdk`, `--destination`) to target other build variants when needed.

### Finder shortcut

Prefer point-and-click? Double-click `CheckSwiftCompile.command` in Finder to launch the same compile check in Terminal.
