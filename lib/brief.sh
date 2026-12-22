#!/usr/bin/env bash

# The entry point supplies the command, name, standard and language.
: "${command:?}" "${name:?}" "${standard:?}" "${language:?}" "${target:?}"

ask() {
    printf '\n%s\n> ' "$1"
    if ! IFS= read -r answer; then
        echo "Stopped. Resume with $command --resume $target" >&2
        exit 1
    fi
}

required() {
    while true; do
        ask "$1"
        [[ $answer =~ [^[:space:]] ]] && return 0
    done
}

start_brief() {
    required "What should $name accomplish? I recommend one observable outcome for its user."
    cat > CLAUDE.md <<DOC
# $name

$answer

## Stack
$standard, CMake 3.25+, Ninja and CTest.

## Run & test
After implementation, arm hooks on each clone with \`./.githooks/setup.sh\`.
Use \`make run\` for the program, \`make test\` for the suite and \`make sanitize\` for memory checks.

Run \`cmake --workflow --preset verify\` for the same build and test steps used before a push.

## Conventions
- Read agents/roadmap.md before planning. Use agents/CONTEXT.md for settled terms and agents/decisions.md for costly trade-offs when present.
- Resolve one open question at a time. Record each answer immediately and confirm changed scope before implementation.
- Work on a feature branch. Write a failing test before the fix. Review code quality and agreement with the spec separately.
- Git: never add AI attribution to commits or PRs — no \`Co-Authored-By: Claude …\` trailers, no
  "Generated with Claude Code" footers. The user is the sole author in the contributor history.

## Session handoff
- At session start, read agents/handoff.md first if it exists.
- When the user ends a session with "let's continue tomorrow" (or similar), overwrite agents/handoff.md. Include the date, This session, State, and Next session with a concrete first step. Keep it under 25 lines.
DOC
    ln -s CLAUDE.md AGENTS.md
}

collect_brief() {
    mkdir -p agents
    if [[ ! -f CLAUDE.md ]]; then start_brief; fi
    if [[ ! -f agents/roadmap.md ]]; then
        required "What is the first acceptance criterion? I recommend a small, testable result."
        printf '# Roadmap\n\n## Goal\n%s\n\n## Milestones\n- [ ] %s\n' "$(sed -n '3p' CLAUDE.md)" "$answer" > agents/roadmap.md
    fi
    if [[ ! -f agents/CONTEXT.md ]]; then
        ask "Which domain term needs an agreed meaning? I recommend skipping generic terms (Enter to skip)."
        if [[ -n $answer ]]; then
            local term=$answer
            required "What does $term mean? I recommend one short sentence."
            printf '# %s — Context\n\n**%s**\n%s\n' "$name" "$term" "$answer" > agents/CONTEXT.md
        fi
    fi
    if [[ ! -f agents/decisions.md ]]; then
        ask "Any costly decision and its rationale? I recommend leaving reversible choices out (Enter to skip)."
        if [[ -n $answer ]]; then
            printf '# Decisions\n\n## %s — Initial trade-off\n%s\n' "$(date +%F)" "$answer" > agents/decisions.md
        fi
    fi
    printf 'ready-%s\n' "$language" > .project-draft
}

approve_brief() {
    local file
    cat CLAUDE.md agents/roadmap.md
    for file in agents/CONTEXT.md agents/decisions.md; do
        if [[ -f $file ]]; then cat "$file"; fi
    done
    printf '\n%s uses %s. Goal: %s First milestone: %s\n' "$name" "$standard" \
        "$(sed -n '3p' CLAUDE.md)" "$(grep -m1 '^- ' agents/roadmap.md)"
    ask "Is the brief correct? Type yes to approve. Otherwise edit the documents and resume."
    if [[ ${answer,,} != yes ]]; then return 1; fi
    ask "Generate the tested starter and commit it locally on feat/$name? I recommend yes for implementation, Enter for docs only."
    [[ ${answer,,} == yes ]]
}
