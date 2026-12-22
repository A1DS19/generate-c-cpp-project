# Decisions

## 2026-12-21 — Require approval before implementation

Generating files immediately made it easy to bypass the user's new-project workflow. Record the brief first and support a resumable specification-only path. Once implementation is requested, commit the brief and hooks before the tested starter.

## 2026-12-21 — Share one working brief across assistants

Generated projects keep `CLAUDE.md` as the editable source and link `AGENTS.md` to it. This keeps instructions synchronized and requires a checkout that preserves symbolic links.

## 2026-12-21 — Verify the exact outgoing tree

The previous C++ target could report success with no tests and failed to link when tests were enabled. Link the executable and tests against a shared core, fail on empty CTest suites and check an archive of each outgoing commit tip to isolate it from local changes.
