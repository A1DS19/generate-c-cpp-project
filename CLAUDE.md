# generate-c-cpp-project

These Bash generators turn an approved project brief into a local C23 or C++23 starter. The generator checkout and the projects it creates have separate instructions. Change `lib/brief.sh` to update briefs for future projects.

## Stack

- `generate-c-project.sh` and `generate-cpp-project.sh` delegate to `lib/common.sh`. The installed user commands link to the checkout.
- `lib/brief.sh` records answers and asks for approval. `lib/c/` and `lib/cpp/` contain language-specific emitters.
- `lib/templates/` supplies the shared CMake, Ninja, clang-tidy and Git hook files. Executables and tests share the core library.

## Run & test

From this repository, run `./tests/run.sh` with the [generator prerequisites](readme.md#install) available. The suite creates temporary Git repositories, runs both generators and tests pushes against local bare repositories. Sanitizer checks need a compatible host.

Inside a generated project, run `cmake --workflow --preset verify`, `make sanitize` and `make tidy`. Run `./.githooks/setup.sh` after cloning a generated project.

## Conventions

- Follow the new-project workflow. Ask one question at a time, record each answer immediately and require explicit approval before initializing Git or generating code. Offer a documentation-only stopping point.
- Refuse to overwrite existing projects. Resume only matching drafts. Keep optional project notes empty of invented decisions or terminology by creating them only when needed.
- Keep common behavior in shared templates. Test both languages after changing a shared file. Verify failure paths as well as successful builds.
- Format only staged content before a commit. Test the outgoing snapshot before a push. Missing tests, build failures and excessive duplication must block a push.
- Present a plan and wait for approval before making changes. Work on a feature branch and run the relevant tests before reporting completion.
- Git: never add AI attribution to commits or PRs — no `Co-Authored-By: Claude …` trailers, no
  "Generated with Claude Code" footers. The user is the sole author in the contributor history.

## Project notes

Use the [glossary](agents/CONTEXT.md) for project terms, the [decision log](agents/decisions.md) for trade-offs and the [roadmap](agents/roadmap.md) for progress. Update them as terms, decisions and milestones are settled.

## Session handoff

Read `agents/handoff.md` first if it exists. When the user ends a session with “let’s continue tomorrow” or a similar request, overwrite that file with the date, what changed, current branch and outstanding work, then the first concrete step for next time. Keep it under 25 lines.
