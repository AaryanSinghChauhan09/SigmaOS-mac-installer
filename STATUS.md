# SigmaOS-mac-installer — Status, Connections & AI Agent Development Rules

> **Last Inspected:** 2026-12-08 | **Component ID:** `sigmaos-mac-installer` | **License:** `GPL-3.0-or-later`

## 1. Current Working Status

- **Description:** macOS installer for SigmaOS — bootable image build, board qualification catalog, signing pipeline
- **Working State:** **Implemented & Tested**
- **Component Metadata:** Name `mac-installer` · Version `0.1.0` · Kind `component` · Category `sigmaos`
- **Declared Maturity:** `Unspecified` | **Active Registry (`COMPONENTS-ACTIVE.toml`):** No
- **Test Evidence:** No dedicated test suite detected
- **Next Milestone:** Tracked under `## What's next` below
- **Primary Language & Build:** `Shell / Config` (no build manifest)
- **Codebase Footprint:** 154 source file(s), 43338 non-empty LOC, 54 dedicated test file(s), Unit/Inline Tests: Yes
- **CI Workflows:** `checks.yml`, `edge-dispatch.yml`, `mac-acceptance.yml`, `mac-app-release.yml`, `mac-catalog-sign.yml`, `mac-catalog.yml`, `mac-image.yml`, `mac-mirror.yml`, `mac-pipeline-pins.yml`, `mac-promote.yml`, `mac-release-pipeline.yml`, `mac-upload-dry-run.yml`, `mac-upload.yml`, `recovery-app.yml`, `recovery-image.yml`
- **Git State:** Branch `main` · Remote `https://github.com/AaryanSinghChauhan09/SigmaOS-mac-installer.git` · Last Commit: `725ad65 (2026-12-08) chore: remove tracked .DS_Store` · Dirty Paths: 2

## 2. Connection Status (SigmaOS Fleet Interconnectivity)

- **Provides:** sigmaos-mac-installer
- **Consolidation / Suite Status:** Standalone (not part of a consolidated suite in `CONSOLIDATION.toml`)
- **Fleet Control Plane (`SigmaOS`):** `tools-sigmaos.sh` Present · `AGENTS.md` Present · `COMPONENTS.toml` Registered
- **GitHub Wiki Staging (`wiki/`):** Present & Clean
- **Reverse Dependents (0):** None
- **Declared Dependencies (0, 0 unresolved):**
- None declared (`depends_on = []`).

## 3. AI Agent Rules for Future Development

### 3.1 Core SigmaOS Engineering Rules (Mandatory)

- **No Demo & No Stub:** Every scaffold or placeholder must be upgraded to real, tested, production-ready code. Never leave `todo!()`, `unimplemented!()`, or dummy outputs.
- **SigmaOS Identity Only:** Shipped code, comments, UI strings, and docs must carry SigmaOS identity only — never reference upstream/external project names in shipped code or UI.
- **Verification Gate:** Before marking any change done:
  - Run `bash -n` on every shell script and enforce `set -euo pipefail`.
- **Testing Standard (AAA + FIRST):** Write Fast, Isolated, Repeatable, Self-Validating, Timely tests using Arrange-Act-Assert, including deterministic failure-path tests.
- **Security & Git Hygiene:** Single `main` branch (feature branches only for tested work, merged after tests pass). Never commit secrets/keys/tokens; use env vars or SigmaOS secret manager. Maintain `GPL-3.0-or-later` licensing and SOLID/DRY/KISS/YAGNI principles.
- **Registry Sync:** Keep `COMPONENT.toml` truthful and run `make verify` in `SigmaOS` when changing `[contract]` `provides` or `depends_on`.

### 3.2 Domain-Specific Rules (Package Management, Build Systems & ISO/Installer)

Architectural and reliability patterns inspired by mature open-source components in this domain:

- **Comparable Open-Source Inspirations:** pacman & libalpm (atomic package transactions & lockfiles); Nix & Cargo (reproducible, content-addressed build graphs); archiso & Calamares (live-ISO pipelines & defensive installers).

- Guard all destructive disk/package operations behind explicit `--dry-run` / confirmation checks and transaction lockfiles.
- Verify cryptographic signatures/checksums before extracting or installing artifacts; fail closed on mismatch.
- Keep builds reproducible and chroot-clean without relying on host-mutable global state.
- Validate shell pipelines with `bash -n`, `set -euo pipefail`, and QEMU/container smoke tests where applicable.

## 4. Future Development Plan (Open-Source Inspired Roadmap)

### 4.1 Immediate Actions (Stabilize & Verify)

- [ ] Maintain `cargo test` / CI green status and keep `COMPONENT.toml` & `wiki/` synced with fleet changes.

### 4.2 Architecture & Feature Roadmap (Package Management, Build Systems & ISO/Installer)

1. Implement atomic, lockfile-guarded transactions with pre/post-transaction hooks and rollback snapshots (pacman/Nix pattern).
2. Enforce cryptographic signature + SHA-256/BLAKE3 manifest verification across all build and install pipelines.
3. Wire reproducible chroot/container builds and QEMU boot/install smoke tests into CI.

<!-- sigmaos-whats-next:begin -->

## What's next

- **Declared maturity:** `Implemented`
- **Test evidence:** GitHub Actions CI workflow present
- Harden edge cases, extend differential tests against the reference behavior, and wire the component into the ISO image / dependent suites.
- Agent entry points: `AGENTS.md` (rules), `STATUS.md` (current state + fleet connections), `COMPONENT.toml` (contract), `wiki/` (full docs).

<!-- sigmaos-whats-next:end -->
