# Guided C23 and C++23 project generators

Create a project brief first. The command offers to generate and test a starter once you approve the brief. Neither generator contacts an AI service or pushes to a remote.

## Install

Use Bash, Git with a configured identity, CMake 3.25+, Ninja, GNU Make, a C23 or C++23 compiler, clang-format, clang-tidy and jscpd 5. Fedora users can install the workstation's base and languages roles. For a standalone installation run these commands in the generator checkout.

```bash
./install.sh
export PATH="$HOME/.local/bin:$PATH"
jscpd --version
```

The commands link directly to the checkout. Keep it in place. The original language-specific installers also work. Existing unrelated commands under ~/.local/bin are preserved.

## Start a project

```bash
generate-c-project pulse-counter
generate-cpp-project packet-viewer
```

Choose a new or empty directory. Names can include letters, digits, underscores and hyphens. The generator asks one question at a time. It writes your goal to CLAUDE.md and your first acceptance criterion to agents/roadmap.md. AGENTS.md links to the same brief for Codex. A domain term or costly trade-off creates agents/CONTEXT.md or agents/decisions.md only when applicable. Reserve agents/handoff.md for an explicit end-of-session handoff.

Read the summary and type `yes` to accept it. To keep a specification only, decline the second prompt. Edit the Markdown files as needed and return to the approval step with the original command and directory.

```bash
generate-cpp-project --resume packet-viewer
```

The implementation prompt requires another explicit `yes`. It creates a local feat/<name> branch, commits the brief and hooks, then generates a starter and runs the debug tests before the second commit. The sample program illustrates the toolchain. Your domain milestone stays open. If compilation fails, keep the checkout, fix the failure, run `make test` and commit the reviewed files. The generator refuses to overwrite an implementation.

## Build and test

| Command | Purpose |
|---|---|
| `make run` | Build and run the example in bin |
| `make test` | Configure the Ninja debug preset, build, and fail on missing or failing tests |
| `make sanitize` | Run tests with AddressSanitizer and UndefinedBehaviorSanitizer on GCC or Clang |
| `make tidy` | Run clang-tidy during compilation and run the tests |
| `make format` | Apply the project's clang-format style |
| `make docs` | Generate API documentation with Doxygen |
| `make help` | List additional targets |

Use `cmake --workflow --preset verify` to configure, build and run the debug tests in one step. CMake presets use distinct build directories. To reproduce a release check, run `cmake --preset release`, `cmake --build --preset release`, then `ctest --preset release`. Clangd reads the compile database copied to the project root. The main program and test executable share the core library. Place third-party sources under vendor/<library>/src and headers under vendor/<library>/include.

## Quality gates

Run `./.githooks/setup.sh` after cloning a generated project. Git stores the hooks path locally. Pre-commit formats staged C and C++ blobs when clang-format is available. Partially staged work stays separate. Pre-push checks each outgoing committed snapshot in a temporary directory, so unstaged changes cannot mask failures. It requires a successful debug build, a nonempty CTest suite and at most 5% duplication under jscpd. Build output and generated and vendor directories are excluded.

## Maintaining the generators

Run `tests/run.sh` from this repository. It uses temporary directories and a fixture Git identity. It covers approval, resuming, overwrite protection, both compilers' language templates, staged-only formatting, the outgoing snapshot and failing tests. LeakSanitizer requires a normal host or compatible container.

The workflow follows the local new-project skill. Reference documentation includes [CMake presets](https://cmake.org/cmake/help/latest/manual/cmake-presets.7.html), [CTest](https://cmake.org/cmake/help/latest/manual/ctest.1.html), [clang-tidy](https://clang.llvm.org/extra/clang-tidy/), [Codex project instructions](https://developers.openai.com/codex/guides/agents-md/) and [Claude project memory](https://code.claude.com/docs/en/memory).
