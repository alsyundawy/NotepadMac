# Task List: NotepadMac

- [x] Task 1: Setup Package Structure & Build Manifests (v1.1.0 / C++20 / macOS 10.15+)
  - Acceptance: `Package.swift`, `Resources/Info.plist`, `sonar-project.properties`, `LICENSE`, `SPEC.md`, `README.md` updated cleanly
  - Verify: `swift package describe` succeeds
  - Files: `Package.swift`, `Resources/Info.plist`, `sonar-project.properties`, `README.md`

- [x] Task 2: Integrate Scintilla 5.7.0 Cocoa & Lexilla 5.6.0 Engine
  - Acceptance: Official Scintilla 5.7.0 + Lexilla 5.6.0 compiled into `ScintillaCocoa` under C++20 with zero warnings and zero dead files
  - Verify: `swift build --target ScintillaCocoa` exits with code 0
  - Files: `Sources/ScintillaCocoa/**/*`

- [x] Task 3: Integrate Embedded Lua 5.5.1 Engine & Scripting Service
  - Acceptance: Lua 5.5.1 integrated via `CLua` (`local global` support) with `LuaEngine` exposing editor APIs
  - Verify: Live test runner executes Lua 5.5.1 scripts and alters editor state
  - Files: `Sources/CLua/**/*`, `Sources/NotepadMac/Lua/**/*`

- [x] Task 4: Upgrade LexerRegistry (94 Languages) & Lexer-Aware Syntax Styling
  - Acceptance: Every language instantiates valid Lexilla 5.6.0 lexers and maps to explicit `SciLexer.h` style rules across all 15 themes
  - Verify: `./scripts/test-runner.sh` verifies all 94 language profiles & live `ScintillaView` colorization
  - Files: `Sources/NotepadMac/Lexers/**/*`, `Sources/NotepadMac/Editor/**/*`, `Sources/NotepadMac/Themes/**/*`

- [x] Task 5: Document Management, AppMetadata & Safety Architecture
  - Acceptance: `AppMetadata.version == "1.1.0"`, `AppMetadata.minimumMacOS == "macOS 10.15"`, tab reorder/rename/color APIs, unsaved guard, SHA-256 autosave recovery
  - Verify: Document lifecycle and tab reorder assertions pass
  - Files: `Sources/NotepadMac/Models/**/*`

- [x] Task 6: Refine Attached Top-Rounded Tab Bar, Update Views & Add Catalina Compatibility
  - Acceptance: Smooth attached tabs with slightly curved top two corners only (`6pt` `TopRoundedRectangle` + `TabThreeSidedBorder` circular arcs, clean resting dividers, uniform `30pt` height, animation-free switching, zero hover jitter), `2pt` accent stripe, Open Tabs switcher, custom colors, About/Preferences/Update views synced to `1.1.0`, `CatalinaCompat.swift` & `CatalinaAppRunner` for macOS 10.15
  - Verify: Target builds cleanly on `x86_64-apple-macosx10.15` & `arm64-apple-macosx11.0` and passes `swiftlint` with 0 violations
  - Files: `Sources/NotepadMac/Views/**/*`, `Sources/NotepadMac/NotepadMacApp.swift`

- [x] Task 7: Universal Binary Packaging & Empirical Verification (Catalina 10.15+ / Low-Resource `-j 2`)
  - Acceptance: `build-app.sh` and `build-dmg.sh` produce `NotepadMac-1.1.0-macOS-Universal.zip` and `.dmg` with `arm64` (11.0+) + `x86_64` (10.15+) Mach-O slices
  - Verify: `codesign --verify`, `lipo -info`, `hdiutil verify`, `./scripts/test-runner.sh`, `swiftlint`, `shellcheck`, and `shfmt` all pass
  - Files: `scripts/**/*`, `DOCNOTE.md`, `CHANGELOG.md`, `Tests/**/*`
