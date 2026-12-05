# AGENTS.md - instructions for any AI (or human) working on this repository

This file is the single source of truth about the project. Read it completely before you
change anything. If the owner's current instruction conflicts with a rule in section 4, stop
and ask the owner instead of guessing.

Facts below are marked **[verified]** (checked against the code or by running something) or
**[inferred]** (probable, confirm by reading the code before relying on it). Never rely on
line numbers; they drift. Use `grep` to find things.

---

## 0. For the owner: how to use this file

Paste this at the start of a conversation with any AI, and attach or point it at the repository:

```
You are working on the "Periodic Table" (codename Elementa) repository.
Read AGENTS.md completely before doing anything and follow it.
Before editing, reply with: (1) what you understood, (2) the exact files you will change,
(3) the risks. Do not edit until I say "go". Work in small steps and tell me the exact
Windows commands to build and test. Never push, tag or publish anything yourself.

My request: <describe what you want to add / remove / change>
```

After every accepted change, ask the AI: "Update AGENTS.md (status, known issues, repo map)
if anything it describes has changed, and list every file you changed."

If an AI cannot see the repository, give it at least: `AGENTS.md`, `ui/index.html`,
`src-tauri/src/main.rs`, `src-tauri/tauri.conf.json`, `src-tauri/Cargo.toml`.

---

## 1. TL;DR

1. App: interactive periodic table, English + Persian (RTL), Bohr model, quizzes, spaced-repetition review, progress tracking.
2. Stack today: **Tauri v2 (Rust shell) around ONE frontend file, `ui/index.html`** (vanilla HTML/CSS/JS, no framework, no npm, no build step for the UI).
3. Delivered as a **portable Windows x64 `.exe` in a ZIP**. No installer, ever (`bundle.active` stays `false`).
4. User data lives in a **`Elementa-Data` folder next to the exe**; fallback is `%LOCALAPPDATA%\io.github.v1tsy.elementa` with an in-app notice.
5. The **interface is frozen**: do not change the look, animations, translations, RTL, Bohr model, or the 118 elements.
6. The long-term plan (Stages 1-6) moves logic into Rust. **Not started. Do nothing there until the owner says "start Stage 1".**
7. Releases are built by **GitHub Actions** on a version tag and land as a **draft** release. A human publishes it.
8. Never commit `backup/`, `dist/`, `target/`, `Elementa-Data/`, exported progress, or secrets.
9. Work in small steps, verify each step, report honestly what you did and did not run.
10. License: MIT, Copyright (c) 2026 v1tsy.

---

## 2. Project facts

| Item | Value |
|---|---|
| Display name (window title, `productName`) | **Periodic Table** |
| Project codename / repo name | **Elementa** (early test builds were called *Vitsy*) |
| Rust package / binary name | `elementa` (`src-tauri\target\release\elementa.exe`) |
| Executable inside the ZIP | `Elementa.exe` (built as `src-tauri\target\release\elementa.exe`, renamed when packaged) |
| Data folder | `Elementa-Data` (next to the exe) |
| App identifier (DO NOT CHANGE) | `io.github.v1tsy.elementa` |
| Version | `0.1.0` - lives in `src-tauri/Cargo.toml` and `src-tauri/tauri.conf.json` (must match) |
| Owner | GitHub `v1tsy`; Telegram `aevlune` (public credits in the app and README) |
| License | MIT, Copyright (c) 2026 v1tsy |
| Platform now | Windows 10/11 x64 (needs the Microsoft WebView2 Runtime) |
| Platform later | macOS, Linux (keep logic portable; avoid Windows-only code outside `cfg(windows)`) |
| Languages in the app | English, Persian (RTL) |
| Tauri | v2 (`tauri = "2"`, `tauri-plugin-opener = "2"`, `rust-version = "1.77.2"`) |

Repository URL: run `git remote -v`. (README and `Cargo.toml` assume `github.com/v1tsy/elementa`; confirm before relying on it.)

### Verifiable fingerprints [verified]
- Original single-file app (never modify): `backup/original/PeriodicTable.html`, SHA-256 `00719ce32941b8103a0a44aa286ad5c18f609a5fe7bab2988c582b4d1447e5b4`. (This folder is local only and is NOT in git.)
- Current `ui/index.html` differs from the original in **exactly one line**: the `const LS={...}` storage wrapper, where the four occurrences of `window.ipc` were replaced by `window.__PT_NATIVE_IPC__`. Reason: Tauri's webview also defines `window.ipc`, which made the original wrapper skip localStorage and lose data.
- Element table: the template string `const D=\`...\`` has **118 rows**; SHA-256 of its body (UTF-8, CRLF normalised to LF) is `259acc47a07306253a32599d5f98654158ee89595aef31a27ecd2d75bd47d894`, stored in `scripts/elements.sha256`.
- Fresh state on first launch [verified]: one default profile ("Player"), 0 XP, empty history/achievements/daily activity/review cards, no storage keys until the user does something.

---

## 3. Status and roadmap

**Status (update this section when things change)**

- Stage 0 - Tauri shell around the unchanged UI: **done, confirmed by the owner on Windows.**
- Rename Vitsy -> **Elementa** (exe, data folder, identifier, Rust package, docs, scripts, CI): **done in the repository; the owner still has to build once so `Cargo.lock` picks up the new package name, then commit it.** Early test builds used `Vitsy-Data` and `io.github.v1tsy.vitsy`; that test data is intentionally NOT migrated, and git/hygiene rules still ignore those old names.
- Portable data folder with AppData fallback and in-app notice, license files, hygiene/portable scripts, GitHub Actions release workflow, display name "Periodic Table": **written and tested as far as possible without Windows/Rust; the owner has not yet confirmed a full build or a CI run.** If you are asked to debug a build or CI failure, start there.
- Stages 1-6: **not started, on hold.**

**Roadmap (do not start without the owner's explicit go-ahead; one stage at a time, owner confirms each)**

1. Rust persistence: load/save state as files inside `Elementa-Data` (atomic writes, backup copy, schema version, validation); swap the `LS` wrapper to use it; one-time migration from the old webview localStorage. Plan: a pure-Rust `crates/core` workspace member (no Tauri dependency) plus thin Tauri commands.
2. Element data and electron-configuration logic in Rust (UI keeps the same data shape).
3. Spaced repetition in Rust.
4. Quizzes, scoring/XP, achievements, records in Rust (Rust returns structured questions; the UI keeps wording so Persian text is unchanged).
5. Passphrase-protected export/backup: Argon2id + XChaCha20-Poly1305, native save/open dialogs. Live data must stay readable **without** a password at launch.
6. Hardening: strict CSP, bundled fonts, minimal permissions, code signing, CI for macOS/Linux.

---

## 4. HARD RULES (invariants)

These are the owner's requirements. Breaking one is a bug even if everything compiles.

1. **UI is frozen.** Do not change visuals, CSS, animations, glass effects, custom dropdowns, Persian RTL, translations, the Bohr model, or default settings, unless the owner explicitly asks for that exact change.
2. **Data is sacred.** Keep all 118 elements and their values. If an element value must change, follow recipe 9.4 (update the fingerprint on purpose).
3. **Storage behavior is fixed:** data goes to `<folder of the exe>\Elementa-Data\` (WebView2 profile in `Elementa-Data\webview`); if that cannot be created/written, fall back to the default per-user location and show the in-app notice. Moving the whole folder keeps progress; copying only the exe starts fresh.
4. **Never change the identifier** `io.github.v1tsy.elementa` or the `Elementa-Data` folder name without an explicit migration plan approved by the owner (progress would be orphaned).
5. **No installer.** Keep `"bundle": { "active": false }`. Output is a portable ZIP.
6. **Never touch `backup/`.** Never commit it. Never delete the owner's existing AppData folder or any personal data.
7. **No personal data or secrets in the repo or the release:** no exported progress, no test profiles, no tokens, no personal paths. Run `scripts\check-hygiene.ps1` before every commit that adds files.
8. **Never push, tag, create or publish a release yourself.** Give the owner the exact commands instead. Releases are always **drafts**.
9. **Small steps.** One logical change at a time; build/test; then continue. Do not rewrite everything at once.
10. **No silent scope creep.** Do not start roadmap stages, rename things, upgrade major dependencies, or "clean up" unrelated code unless asked.
11. **Be honest about verification.** If you could not compile, run, or test something, say so. Never claim a test passed that you did not run.
12. **Ask before** anything destructive, anything that touches the owner's GitHub, or anything where two reasonable readings of the request exist.

---

## 5. Repository map

```
AGENTS.md                       this file
README.md                       public README (users + building)
LICENSE                         MIT, (c) 2026 v1tsy
THIRD_PARTY_NOTICES.md          Lucide (ISC) + Feather (MIT) icon notices; Tauri; fonts; TODO: element-data source
about.toml, about.hbs           cargo-about config/template -> THIRD_PARTY_LICENSES.html (shipped in the ZIP)
deny.toml                       cargo-deny license allow-list
Build-Portable-TEST.bat         double-click local build, skips the license gate (output marked TEST-ONLY)
Build-Portable-RELEASE.bat      double-click full release build (license gate + hygiene)
.gitignore / .gitattributes     ignore rules; ui/index.html kept LF; *.bat kept CRLF
.github/workflows/release.yml   CI: tag v*.*.* -> build portable ZIP -> DRAFT release
packaging/README.txt            becomes README.txt inside the ZIP (plain text for end users)
scripts/make-portable.ps1       the release build script (see 7.2)
scripts/check-hygiene.ps1       blocks personal data / secrets / forbidden files
scripts/elements.sha256         fingerprint of the element table
ui/index.html                   THE APP FRONTEND (HTML + CSS + JS in one file)
src-tauri/Cargo.toml            Rust package "elementa"; release profile (size-optimised, LTO)
src-tauri/Cargo.lock            MUST be committed (generated by the first build)
src-tauri/build.rs              tauri-build
src-tauri/tauri.conf.json       productName, identifier, frontendDist "../ui", windows: [], bundle inactive
src-tauri/.cargo/config.toml    static C runtime on Windows MSVC (no VC++ Redistributable needed)
src-tauri/capabilities/default.json  permissions for window "main"
src-tauri/icons/                icon.ico, icon.png (placeholder artwork)
src-tauri/src/main.rs           creates the window, portable data folder, fallback
src-tauri/src/shim.js           routes credits links to the system browser
src-tauri/src/notice.js         shows the AppData-fallback notice inside the page
backup/                         LOCAL ONLY (git-ignored): original file + checksum
dist/, src-tauri/target/, src-tauri/gen/   build output, git-ignored
```

---

## 6. How the app works

### 6.1 Frontend (`ui/index.html`) - ~163 KB, one file

- Layout: a `<style>` block (CSS), the markup (sidebar, table, modals, an SVG icon sprite), then one `<script>` with all logic.
- No frameworks, no npm, no bundler. Edit the file directly.
- The Bohr model is a plain **2D canvas** (not Three.js). Pure rendering.
- Sidebar buttons [verified ids]: Periodic Table `#bp`, Quiz Modes `#bq`, Records `#br`, Summary `#bm`, Memory Review `#bs`, language toggle `#bl`, Settings `#set`, collapse `#cl`.
- **i18n pattern:** `g('English text','متن فارسی')` returns the string for the current language (`fa` flag). Most UI strings are written inline this way; some data tables have `[en, fa]` pairs. Always provide both languages.
- The language is **not persisted**: the app starts in English every launch [verified, identical in the original].
- Icons: SVG `<symbol id="i-NAME">` sprite used via `ic('NAME')`. 42 icons [verified] (Lucide/Feather-style; see licensing).
- Helpers [verified to exist]: `toast(msg, kind)`, `g()`, `ic()`, `esc()` (HTML-escape), `cfm()` (confirm dialog), `open()` (modal).
- **Rendering uses `innerHTML` with template strings.** Always pass user-provided text (profile names, imports) through `esc()`. Note `toast()` inserts its message as HTML.
- Credits links (GitHub, Telegram) are rendered into `#soc` by `soc()`.

**State and storage** [verified]
- `S` = settings object (`let S={th:..,gl:..,fs:..,...}` - the defaults live here). Saved by `sv()` to key `ptS`.
- `Qd` = user/quiz data store (profiles in `us`, current profile `cu`; history, XP, achievements, daily activity, review cards). Saved by `svQ()` to key `ptQ`. `U()` returns the current profile.
- `LS` is the storage wrapper. It reads `window.__PT_STATE__` first (a host-injected map), then `localStorage`. If `window.__PT_NATIVE_IPC__` ever exists it expects a native host: reads return `null` and writes are posted as `{k,v}` JSON via `postMessage`. **Nothing defines `__PT_NATIVE_IPC__` today**, so the app uses plain localStorage inside the WebView2 profile. This wrapper is the seam where Stage 1 plugs in Rust.
- Export/import of progress: functions `expm`, `impd`, `impm` [names verified]. The exported JSON contains the settings and the user data store; treat it as private data.

**Data tables** [names verified, meanings partly inferred]
- `D` - element table as a CSV-like template string (118 rows). `E` - the parsed elements array (`E.length === 118`).
- `NA` - Persian names [inferred]; `EX` - electron-configuration exceptions [inferred]; `C` - categories [inferred]; `QM` - quiz modes (EN/FA names) [verified]; `AC` - achievements [inferred].
- Logic functions that Stages 3-4 will move to Rust [names verified]: `nxt` (next review interval), `rate`, `srv`, `gen` (question generation), `okf`/`nz` (answer checking/normalising), `cfg` (electron configuration), `sdash`, `est`, `xp`, `lv`.

### 6.2 Rust shell (`src-tauri/`)

- `tauri.conf.json` has `"windows": []`: **the main window is created in `main.rs`** (label `main`; the capability file targets that label).
- Startup flow in `main.rs`:
  1. `portable_webview_dir()` tries `<exe dir>\Elementa-Data\webview` and does a write probe (`.write-test`).
  2. `build_window()` creates the window "Periodic Table" (1280x820, min 900x600, centered) and injects `window.__ELEMENTA_STORAGE__ = { mode: "portable" | "appdata" }` plus `notice.js`.
  3. If the window fails in portable mode, it retries once without a custom data directory (AppData mode).
- `notice.js` shows a toast (EN/FA via the page's `g()`) only in `appdata` mode, 1.5 s after load.
- `shim.js` (installed as the plugin `ptshim`) intercepts clicks on `https://` links and calls the opener plugin. The capability `opener:allow-open-url` allows **only** `https://github.com/v1tsy` and `https://t.me/aevlune`. Changing a credits URL requires changing both the page and `capabilities/default.json`.
- CSP is currently `null` (disabled) on purpose until Stage 6; the page loads Google Fonts and uses inline scripts/styles.
- `.cargo/config.toml` statically links the C runtime so the exe does not need the VC++ Redistributable [configured; owner has not verified with `dumpbin` yet].

### 6.3 Storage behavior

| Situation | Result |
|---|---|
| Normal | WebView2 profile (including localStorage) in `Elementa-Data\webview` beside the exe |
| Whole folder moved/copied (app closed) | Progress preserved |
| Only the exe copied elsewhere | Fresh start (its own new `Elementa-Data`) |
| Folder not writable (e.g. Program Files) | Fallback to `%LOCALAPPDATA%\io.github.v1tsy.elementa`; in-app notice |
| `cargo tauri dev` | Exe is under `src-tauri\target\debug`, so dev data is a separate, fresh `Elementa-Data` there |

### 6.4 Network behavior [verified by scanning the page]
The only network use: Google Fonts (Inter, Geist, IBM Plex Sans, Vazirmatn, Noto Sans Arabic, Noto Naskh Arabic) when online, and links the user clicks. No analytics, no accounts. Keep it that way.

---

## 7. Build, test, release

### 7.1 Commands (Windows, PowerShell; quote paths that contain spaces)

Prerequisites: Rust (rustup, MSVC toolchain), Visual Studio Build Tools 2022 "Desktop development with C++", WebView2 Runtime, Git.

```
cargo install tauri-cli --version "^2" --locked     # once
cargo tauri dev                                      # run in development
cargo tauri build                                    # release exe only (bundling is off)
```
Always use `cargo tauri ...`, not plain `cargo build`, so the frontend is embedded correctly.

Portable ZIP:
- Quick local build: double-click `Build-Portable-TEST.bat` (skips the license gate; the output is named `...-TEST-ONLY`; never publish it).
- Release build: `cargo install cargo-deny cargo-about --locked` once, then double-click `Build-Portable-RELEASE.bat` (or run `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\make-portable.ps1`).

### 7.2 What `scripts/make-portable.ps1` does (in order)
1. Checks the Tauri CLI exists; reads the version from `src-tauri/Cargo.toml`; cleans `dist\`.
2. Verifies the element table: 118 rows and SHA-256 equal to `scripts/elements.sha256`.
3. Runs `scripts/check-hygiene.ps1` (requires a git repo for release builds; skipped with a warning only for TEST builds outside git).
4. Release builds only: `cargo deny check licenses` and `cargo about generate` -> `THIRD_PARTY_LICENSES.html`.
5. `cargo tauri build`.
6. Stages exactly these files: `Elementa.exe`, `LICENSE`, `THIRD_PARTY_NOTICES.md`, `README.txt` (from `packaging/README.txt`), and `THIRD_PARTY_LICENSES.html` (release only). It fails if anything else is present.
7. Writes `dist\Elementa-<version>-windows-x64-portable.zip` and `dist\SHA256SUMS.txt` (hashes of the ZIP and of `Elementa.exe`).

Keep `.ps1` and `.bat` files **ASCII-only** (Windows PowerShell 5.1 mis-reads non-ASCII without a BOM); `.bat` files use CRLF.

### 7.3 Releasing via GitHub Actions (`.github/workflows/release.yml`)
- Trigger: push a tag matching `v*.*.*`. Manual "Run workflow" = dry run (build + downloadable artifact, no release).
- Runner `windows-latest`; actions `checkout@v6`, `cache@v5`, `upload-artifact@v7` (Node 24 runtimes). It caches the installed tools (`cargo-tauri`, `cargo-deny`, `cargo-about`) under the key `cargo-tools-<os>-v1`; bump `v1` to force a reinstall.
- It checks that the tag equals `v` + the version in `Cargo.toml`, and that `Cargo.toml` and `tauri.conf.json` agree.
- It runs the **same** `scripts\make-portable.ps1` as the RELEASE `.bat`, then `gh release create --draft --verify-tag` with the ZIP and `SHA256SUMS.txt`. It never publishes.
- Owner flow: dry run -> test the artifact -> `git tag -a vX.Y.Z -m "..."` -> `git push origin vX.Y.Z` -> review the draft on GitHub -> test the exe -> press **Publish** manually.

### 7.4 Bumping the version
Change `version` in `src-tauri/Cargo.toml` and `src-tauri/tauri.conf.json` to the same value, build once so `Cargo.lock` updates, commit all three, then tag `v<version>`.

### 7.5 Testing the frontend without Windows [verified approach]
Block network (fonts), load `ui/index.html` headlessly, and assert behavior. Example (Python + Playwright):

```python
from playwright.sync_api import sync_playwright
import pathlib
url = pathlib.Path("ui/index.html").resolve().as_uri()
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_context().new_page()
    errs = []; pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.route("**/*", lambda r: r.abort() if r.request.url.startswith("http") else r.continue_())
    pg.goto(url); pg.wait_for_timeout(1200)
    assert pg.evaluate("E.length") == 118 and not errs
    # persistence round trip
    pg.evaluate("S.fs=17;sv();Qd.us[Qd.cu].xp=250;svQ()"); pg.reload(); pg.wait_for_timeout(800)
    assert pg.evaluate("S.fs") == 17 and pg.evaluate("U().xp") == 250
    b.close()
```
This cannot test the Rust shell, WebView2, or the exe. Say so in your report.

---

## 8. Working agreement for AI agents

**Before editing**
1. Read this file. Run `git status` and `git log --oneline -5` if you have a shell.
2. Reply with: understanding of the request, the exact files you will change, risks, and which hard rules apply. Wait for "go".

**While editing**
3. Smallest possible diff. Keep existing style. No drive-by refactors.
4. Verify APIs against the current Tauri v2 documentation; do not use Tauri v1 APIs or guess signatures.
5. Any new Rust code must be portable (no Windows-only assumptions outside `cfg(windows)`).
6. If you add or change a user-visible string, provide English and Persian.

**Definition of done**
- [ ] Request implemented, nothing else changed.
- [ ] Hard rules in section 4 still hold (element fingerprint, storage behavior, identifier, UI untouched unless asked).
- [ ] Relevant checks actually run, with results reported (section 7.5 test; `scripts\check-hygiene.ps1`; the build on the owner's PC).
- [ ] New dependencies or assets are licensed and recorded (section 11).
- [ ] This file, `README.md`, `packaging/README.txt` updated if behavior or structure changed.
- [ ] No personal data, no secrets, no `backup/`, `dist/`, `target/`, `Elementa-Data/` in the change.

**Report format (always)**
1. Files changed (list). 2. Exact commands the owner should run on Windows, in order. 3. What you ran and the real results; what you could NOT run. 4. Risks/follow-ups. 5. The commit message you suggest.

---

## 9. Recipes for common changes

**9.1 Change or add UI text / a translation.** Edit the `g('en','fa')` pair (or the data pair) in `ui/index.html`. Keep both languages; keep RTL-safe punctuation. Run the 7.5 test.

**9.2 Add or change a setting.** Add the default to `let S={...}` (new keys must have safe defaults so old saves still load), apply it in the UI code, persist via `sv()`. Do not rename existing keys.

**9.3 Change a color / layout / animation.** Only if the owner asks. Edit the CSS block; test both languages and both themes by eye on Windows.

**9.4 Change element data.** Edit rows in `const D=...` (keep the column order and 118 rows unless the owner asks otherwise). The build will fail the fingerprint check on purpose. Compute the new fingerprint with Python (`sha256` of the template body with CRLF->LF, UTF-8) or copy the "found" value that `make-portable.ps1` prints on mismatch, write it to `scripts/elements.sha256`, and state in your report exactly what changed in the data and why. Record the data source in `THIRD_PARTY_NOTICES.md`.

**9.5 Add or remove a feature in the UI.** `grep` every identifier (functions, ids, CSS classes, `LS` keys, `S`/`Qd` fields) before removing; keep saved-data compatibility (never crash on old data; never delete user data fields silently).

**9.6 Add a Rust command (Stage 1+).** Define the command, register it in the Tauri builder, and add its permission to `src-tauri/capabilities/default.json` (least privilege). Keep core logic in a Tauri-free crate with unit tests; keep the command layer thin. Validate all input coming from the page.

**9.7 Add a dependency.** Prefer none. If needed: check its license against `deny.toml`/`about.toml` allow-lists, add the license to both lists only if it is permissive and the owner agrees, run the RELEASE build, and mention it in `THIRD_PARTY_NOTICES.md`.

**9.8 Change a credits link.** Update the page (`soc()`), `src-tauri/capabilities/default.json` (`allow` list), and README/credits text together.

**9.9 Rename the app.** Display name = `productName` in `tauri.conf.json`, the window title in `main.rs`, README, `packaging/README.txt`, release title in the workflow. Renaming `Elementa.exe`, `Elementa-Data` or the identifier is a data-affecting change: needs a migration plan and the owner's approval.

**9.10 Cut a release.** Section 7.3/7.4. Never publish for the owner.

---

## 10. Security and privacy rules

- No secrets, tokens, keys, personal paths, or exported progress in the repo, issues, logs, or release notes. `scripts/check-hygiene.ps1` enforces this for git-tracked files; do not weaken its rules.
- Least privilege: the only Tauri permission beyond `core:default` is opening the two credits URLs. Do not add `fs`, `shell`, `http`, or wildcard URL scopes without a stated need and the owner's approval.
- Escape untrusted text before putting it in `innerHTML` (`esc()`); validate imported progress (type, size, version) before merging it (Stage 5 will formalize this).
- Never add telemetry or any network call without the owner's explicit approval; update the README privacy section if the network behavior changes.
- GitHub Actions: keep permissions minimal (`contents: write` only on the release job), pass tag names via environment variables, not by interpolating them into scripts, and keep third-party actions to a minimum.

---

## 11. Licensing rules

- Project license: MIT (c) 2026 v1tsy. All code you add is MIT.
- Icons: Lucide (ISC) with MIT-licensed Feather-derived icons (`x`, `x-circle`) - notices are in `THIRD_PARTY_NOTICES.md`. New icons must come from a permissively licensed set and be added to the notices.
- Fonts are loaded from Google Fonts and are not redistributed. If fonts get bundled (Stage 6), include each font's license text.
- Rust dependencies: `deny.toml` is the allow-list; the shipped `THIRD_PARTY_LICENSES.html` is generated from `Cargo.lock`. Verified: Tauri and `tauri-plugin-opener` are "Apache-2.0 OR MIT". Not yet verified by a tool run: the transitive dependencies (the first RELEASE build/CI run will do it).
- Open item: the **source of the element property data** is undocumented (`THIRD_PARTY_NOTICES.md` has a TODO). Ask the owner; add attribution if the source's license requires it.
- Microsoft WebView2 is not redistributed; it is a documented requirement.

---

## 12. Known issues and backlog

- Language choice is not remembered between launches (pre-existing; starts in English).
- "Download file" in Export may not work inside the webview; use Copy. Planned: native save dialog (Stage 5).
- Fonts come from Google Fonts online; offline falls back to Segoe UI/Tahoma (Stage 6: bundle).
- CSP is disabled (Stage 6).
- The exe is unsigned; Windows SmartScreen may warn (README explains "More info > Run anyway").
- Placeholder icon (`src-tauri/icons`); replace with `cargo tauri icon <1024px.png>` when the owner has artwork.
- `Cargo.lock` must be committed; CI and notices depend on it.
- Unverified until the owner runs them: the static-runtime setting (`dumpbin /dependents Elementa.exe` should not list `VCRUNTIME140.dll`), the license gate on the full dependency tree, and the first GitHub Actions run.

---

## 13. Owner preferences and communication

- The owner works on Windows and runs builds/tests personally, then reports errors back. Give **exact PowerShell commands**, in order, with paths quoted.
- The owner wants to see **which files change and why before** changes are made, and wants approval gates before pushing, tagging, or publishing.
- The owner prefers step-by-step progress with each stage confirmed before the next.
- Explain trade-offs briefly and plainly; do not bury decisions. Ask at most one question when something is truly ambiguous, and propose a default.
- Persian and English must both keep working.

---

## 14. Quick glossary

| Term | Meaning |
|---|---|
| Portable build | The exe + `Elementa-Data` folder; no installation, no registry |
| WebView2 | Microsoft's browser engine that draws the UI; not bundled |
| Fingerprint | SHA-256 of the element table in `scripts/elements.sha256` |
| TEST build | `Build-Portable-TEST.bat`; skips license gate; never published |
| RELEASE build | Full checks; what CI runs |
| Draft release | A GitHub release only the owner can see until they press Publish |
| Stage N | A step in the roadmap (section 3) |
