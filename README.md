# Periodic Table

*Project name: **Elementa** - the repository, `Elementa.exe` and the `Elementa-Data` folder use it. (Early test builds were called Vitsy.)*

An interactive periodic table in **English and Persian (RTL)** with an animated Bohr model,
quizzes, memory review with spaced repetition, and progress tracking.
Runs as a single portable Windows `.exe` - no installer, no account, no telemetry.

> Status: early release (v0.1). The interface is complete; the application logic is being
> moved into Rust step by step. See [Roadmap](#roadmap).

## What it does

- Periodic table of all 118 elements with search (Ctrl + K), filters and colour-by-category
- Interactive Bohr model and electron configuration
- Quiz modes, XP, levels and achievements
- Memory review (spaced repetition) and progress records
- English / Persian with full right-to-left layout, themes and font options
- Export / import of your progress

## Download and run (Windows 10 / 11, 64-bit)

1. Download `Elementa-<version>-windows-x64-portable.zip` from the
   [Releases](../../releases) page and check its SHA-256 against `SHA256SUMS.txt`.
2. Extract the **whole** ZIP anywhere.
3. Double-click `Elementa.exe`.

**WebView2 Runtime.** Elementa draws its interface with Microsoft's WebView2 Runtime, which is
not bundled. Windows 11 includes it and most Windows 10 PCs already have it. If Elementa does
not start, install Microsoft's small Evergreen Bootstrapper from
<https://developer.microsoft.com/microsoft-edge/webview2/>.

**SmartScreen.** The executable is not code-signed yet, so Windows may show "Windows protected
your PC". Choose *More info*, then *Run anyway*.

## Where your data lives

| Situation | What happens |
|---|---|
| Normal | Data is stored in a `Elementa-Data` folder **next to `Elementa.exe`** |
| You move/copy the whole Elementa folder (including `Elementa-Data`) | Your progress goes with it (close Elementa first) |
| You copy only `Elementa.exe` elsewhere | That copy starts completely fresh |
| Elementa cannot write next to the exe (read-only or protected folder) | Fallback: data goes to `%LOCALAPPDATA%\io.github.v1tsy.elementa`, and Elementa shows a notice at start-up |

Deleting `Elementa-Data` resets Elementa. Use *Export progress* inside the app for backups and keep
the exported file private. A new install always starts with one empty profile, zero XP and the
default settings.

## Privacy

No accounts, analytics or tracking. The only network activity is loading fonts from Google
Fonts when you are online (offline, Elementa falls back to system fonts) and the links you click
yourself (the credits buttons open in your browser).

## Build from source

Prerequisites on Windows: [Rust](https://rustup.rs), Visual Studio Build Tools 2022 with
"Desktop development with C++", the WebView2 Runtime, and the Tauri CLI:

```
cargo install tauri-cli --version "^2" --locked
```

Run in development, or build only the executable:

```
cargo tauri dev
cargo tauri build
```

The executable is written to `src-tauri\target\release\elementa.exe`.

### Build the portable ZIP

Quick local build (no terminal typing): double-click `Build-Portable-TEST.bat`.
It builds `Elementa.exe` and opens the folder containing it. For a publishable release use
`Build-Portable-RELEASE.bat` (or the commands below), which also runs the license checks.

```
cargo install cargo-deny cargo-about --locked
powershell -ExecutionPolicy Bypass -File scripts\make-portable.ps1
```

The script verifies that the element table is unchanged, checks that no personal data or secrets
are in the repository, checks the dependency licenses, builds the exe and writes
`dist\Elementa-<version>-windows-x64-portable.zip` plus `dist\SHA256SUMS.txt`.
Before publishing, also run `scripts\check-hygiene.ps1` on the repository.

## Project layout

```
ui/            the interface (HTML, CSS, JavaScript)
src-tauri/     the Tauri/Rust application shell
scripts/       portable-build and repository-hygiene scripts
packaging/     the README.txt that ships inside the ZIP
```

## Working with AI assistants

See [AGENTS.md](AGENTS.md): it explains the project, its rules and how to build/test, so any AI
(or contributor) can make changes safely.

## Roadmap

1. Storage, element data, spaced repetition, quizzes and records move into Rust
2. Passphrase-protected export and backup files (Argon2id + XChaCha20-Poly1305)
3. Bundled fonts, a strict content-security policy, CI builds and code signing
4. macOS and Linux builds

## License

[MIT](LICENSE) - Copyright (c) 2026 v1tsy.
Third-party components are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Credits: [github.com/v1tsy](https://github.com/v1tsy) - [t.me/aevlune](https://t.me/aevlune)
