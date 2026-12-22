# SigmaOS-mac-installer Component Wiki

macOS installer for SigmaOS — bootable image build, board qualification catalog, signing pipeline

## Overview

SigmaOS-mac-installer is a SigmaOS component. **Kind:** component · **Category:** sigmaos

**Provides:** `sigmaos-mac-installer`

**Depends on:** (none)

**License:** GPL-3.0-or-later · **Maturity:** Implemented

## Engineering principles

SigmaOS components follow fleet-wide rules: single responsibility,
fail-fast errors, secure defaults, SOLID/GRASP, DRY/KISS/YAGNI,
AAA + FIRST testing, SigmaOS identity only, GPL-3.0-or-later, and
`#![forbid(unsafe_code)]` outside kernel/driver modules.

## Development & verification

Build/test/lint gates are documented in `AGENTS.md` and `README.md` for this component.

See `AGENTS.md` and `COMPONENT.toml` for the full contract and agent rules.

## See Also

- [Home](Home.md)
- [SigmaOS connector](https://github.com/AaryanSinghChauhan09/SigmaOS) — fleet registry and hub

---

*This page summarizes registry metadata; implementation details are established from the component repository's source, CI, and release evidence.*
