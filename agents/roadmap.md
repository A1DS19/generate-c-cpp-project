# Roadmap

## Goal

Turn a confirmed specification into a reproducible C or C++ starter with working tests and shared assistant instructions.

## Milestones

- [x] Support documentation-only drafts, explicit approval, resuming and overwrite protection.
- [x] Verify debug, release, sanitizer, clang-tidy and clangd checks for C23 and C++23.
- [x] Confirm staged formatting preserves unstaged work and a local test remote rejects a broken outgoing commit.

## Next checks

- [ ] Exercise the generated presets and hooks on a clean machine with a different compiler toolchain.
- [ ] Check symlink behavior on any additional target platforms before claiming support.
