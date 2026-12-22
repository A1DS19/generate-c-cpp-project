#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL
export CCACHE_DISABLE=1
cd "$work"
for lang in c cpp; do
    gen="$repo/generate-$lang-project.sh"
    project=sample-$lang
    printf 'Count pulses\nReport a total\nPulse\nOne rising edge.\n\n\nno\n' | "$gen" "$project"
    test -s "$project/CLAUDE.md" && test -s "$project/agents/CONTEXT.md" || exit 1
    test ! -e "$project/src" && test ! -e "$project/.git" || exit 1
    printf 'yes\nyes\n' | "$gen" --resume "$project"
    if "$gen" "$project" </dev/null; then exit 1; fi
    (
        cd "$project"
        test "$(git branch --show-current)" = "feat/$project"
        test "$(git config core.hooksPath)" = .githooks
        git ls-files --error-unmatch Makefile .githooks/pre-push CLAUDE.md AGENTS.md
        test ! -e agents/handoff.md
        test ! -e agents/decisions.md
        git show HEAD~1:.githooks/pre-commit >/dev/null
        test -z "$(git status --porcelain)"
        make test
        make sanitize
        make tidy
        make run
        clangd --check="src/main.$lang" --log=error
        if [[ $lang == cpp ]]; then make setup-lsp; fi
        cmake --preset release && cmake --build --preset release && ctest --preset release
        file=src/main.$lang
        printf '\nint   staged_value=1;\n' >> "$file"
        git add "$file"
        printf '/* unstaged */\n' >> "$file"
        .githooks/pre-commit
        git show ":$file" | grep -q 'int staged_value = 1;'
        if git show ":$file" | grep 'unstaged'; then exit 1; fi
        grep 'unstaged' "$file"
        printf 'not valid C or C++\n' >> "tests/test_main.$lang"
        if make test >failed.log 2>&1; then echo "Broken tests passed!" >&2; exit 1; fi
        .githooks/pre-push </dev/null
        git init --bare -q "$work/$lang.git"
        git push -q "$work/$lang.git" HEAD:refs/heads/test
        verified=$(git rev-parse HEAD)
        git add "tests/test_main.$lang"
        git commit -qm 'Introduce deliberate fixture failure'
        if git push -q "$work/$lang.git" HEAD:refs/heads/test >rejected.log 2>&1; then
            echo "Pre-push accepted broken sources" >&2
            exit 1
        fi
        test "$(git -C "$work/$lang.git" rev-parse refs/heads/test)" = "$verified"
    )
done
echo "Both generator suites passed"
