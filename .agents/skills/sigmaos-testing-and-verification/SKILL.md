---
name: sigmaos-testing-and-verification
description: Isolated autopkgtest-style verification, AAA tests, and safety checks for SigmaOS-mac-installer (Python).
---

# SigmaOS-mac-installer — Testing & Verification Skill

Apply this skill before finalizing any code, config, or script change in `SigmaOS-mac-installer` (inspired by Debian `autopkgtest`, `piuparts`, and `sbuild` clean-room gates).

## 1. Observed Baseline

- **Language:** `Python` · **Source Files:** 101 (35440 LOC) · **Dedicated Test Files:** 0
- **Rust `#![forbid(unsafe_code)]`:** N/A

## 2. Test Design Standards (AAA + FIRST)

- Structure every test with explicit **Arrange / Act / Assert** phases and keep tests Fast, Isolated, Repeatable, Self-validating, and Timely (offline, no network).
- Test both happy paths and negative/failure paths: malformed inputs, invalid CLI flags, missing files, permission errors, and boundary values.
- Never add `todo!()`, `unimplemented!()`, or placeholder assertions; every check must execute real implementation code.

## 3. Mandatory Verification Gate

Run on the final tree before committing or reporting pass:

```sh
python3 -m py_compile *.py
```
