<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

# Deployment, Verification & SEO Guide — NotepadMac (`1.2.0`)

- **Release Version:** `1.2.0` (`Build 2026.12`)
- **Repository:** `https://github.com/alsyundawy/NotepadMac`
- **GitHub Pages Portal:** `https://alsyundawy.github.io/NotepadMac/`
- **Maintainer:** Harry Dertin Sutisna Alsyundawy (`@alsyundawy`) — [ALSYUNDAWY IT SOLUTION](https://alsyundawy.com)

---

## 1. Local macOS Application Deployment

### A. Universal DMG / ZIP Installation (`arm64` 11.0+ & Intel `x86_64` 10.15 Catalina+)

1. Download **`NotepadMac-1.2.0-macOS-Universal.dmg`** (or `.zip`) from [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases/tag/v1.2.0).
2. Verify release checksums and keyless Sigstore bundle (`cosign` / `shasum -a 256`):

   ```bash
   shasum -a 256 -c SHA256SUMS.txt
   ```

3. Open the DMG and drag **`NotepadMac.app`** to **`/Applications`**.
4. Clear quarantine attributes for ad-hoc open-source bundles and verify Finder opening:

   ```bash
   xattr -cr /Applications/NotepadMac.app
   open -a NotepadMac /path/to/sample.swift
   ```

`AppDelegate` (`application(_:open:)`, `application(_:openFile:)`, `application(_:openFiles:)`) and SwiftUI `WindowGroup` (`.onOpenURL` + `.handlesExternalEvents`) replace the untouched initial blank tab cleanly without creating duplicate blank windows.

### B. Building Universal App & DMG on macOS CI / Authorized macOS Host

```bash
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/build-app.sh
./scripts/build-dmg.sh
```

---

## 2. GitHub Pages & SEO Static Web Deployment

NotepadMac publishes an offline-capable, telemetry-free static landing portal via `.github/workflows/jekyll-gh-pages.yml` and `_config.yml`:

- **Canonical URL:** `https://alsyundawy.github.io/NotepadMac/`
- **SEO & Discovery Files:**
  - `index.html`: Responsive HTML5 landing page with `viewport-fit=cover`, JSON-LD `SoftwareApplication` metadata, OpenGraph & Twitter cards, WCAG 2.1 AA contrast, inline critical CSS (`CLS = 0`), and live EN/ID switcher.
  - `_config.yml`: Enables `jekyll-seo-tag` and `jekyll-sitemap`, excluding native C/C++/Swift source trees from Jekyll builds.
  - `robots.txt` & `sitemap.xml`: Direct crawl indexing for search engines.
  - `site.webmanifest`: Standalone web app metadata referencing the 128px and 256px application icons.

---

## 3. VM Verification, Linting & Nginx Static Web Deployment

All heavy static analysis (`trunk`, `cppcheck`, `shellcheck`, `shfmt`, `yamllint`, `ruff`, `markdownlint`, `prettier`) and headless Chromium Playwright tests execute off-laptop on the project VM configured in `.env.vm` (template in `.env.vm.example`):

```bash
# 1. Verify single-source version, upstream lock & EN/ID localization parity
bash scripts/check-version-sync.sh
python3 scripts/check_upstream_versions.py --pinned-check
python3 scripts/check_i18n_parity.py

# 2. Offload repository linting and C/C++ bridge static analysis to VM
bash ~/.gemini/config/scripts/vm-exec.sh lint --all

# 3. Run cross-browser responsive, CWV & CSP E2E audit on VM
PW_BROWSER=chromium PW_RUNNER_DIR=/tmp/pw-runner node scripts/check_web_responsive.mjs
```

To deploy the static site portal (`index.html`, `robots.txt`, `sitemap.xml`, `site.webmanifest`, and `Resources/AppIcon.iconset/`) onto a local Nginx host directory (e.g., `/var/www/notepadmac`):

```bash
rsync -az --relative \
  index.html robots.txt sitemap.xml site.webmanifest \
  Resources/AppIcon.iconset/icon_128x128.png \
  Resources/AppIcon.iconset/icon_256x256.png \
  user@vm-host:/var/www/notepadmac/
```

---

## 4. CI/CD Supply-Chain Security & Attestation

- **SBOMs (`ci-sbom.yml` / `release.yml`)**: `scripts/generate_sbom.sh` and Anchore `syft` emit CycloneDX 1.5 (`notepadmac-1.2.0.cdx.json`, `notepadmac-swiftpm.cdx.json`) and SPDX 2.3 (`notepadmac-1.2.0.spdx.json`, `notepadmac-swiftpm.spdx.json`) manifests.
- **Keyless Signing (`release.yml`)**: Git tag builds generate `SHA256SUMS.txt` signed with keyless Cosign/Sigstore (`SHA256SUMS.txt.sigstore.json`).
- **Continuous Security (`ci-security.yml`, `codeql.yml`, `scheduled-security.yml`)**: Runs CodeQL (`actions`, `c-cpp`, `javascript-typescript`, `python`, `swift`), Trivy (`HIGH,CRITICAL`), Semgrep OSS, and Gitleaks cleanly on every push and weekly schedule.
