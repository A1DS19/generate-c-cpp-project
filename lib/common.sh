#!/usr/bin/env bash

prepare_directory() {
    if [[ $1 == --resume ]]; then
        [[ -d $target && ! -L $target ]] || return 1
        cd -- "$target" || return 1
        [[ -f .project-draft && ! -L .project-draft && ! -e .git ]] || return 1
        case $(<.project-draft) in
            "draft-$language"|"ready-$language") ;;
            *) echo "This draft belongs to another generator." >&2; return 1 ;;
        esac
        local entry
        while IFS= read -r -d '' entry; do
            case $entry in
                ./AGENTS.md) [[ $(readlink AGENTS.md) == CLAUDE.md ]] || return 1 ;;
                ./agents) [[ -d agents && ! -L agents ]] || return 1 ;;
                ./.project-draft|./CLAUDE.md|./agents/*.md) [[ -f $entry && ! -L $entry ]] || return 1 ;;
                *) echo "Refusing to overwrite $entry" >&2; return 1 ;;
            esac
        done < <(find . -mindepth 1 -print0)
    else
        if [[ -L $target || ( -e $target && ! -d $target ) ]]; then return 1; fi
        mkdir -p -- "$target"
        cd -- "$target" || return 1
        if [[ -n $(find . -mindepth 1 -print -quit) ]]; then
            echo "Directory is not empty. Use --resume only for a saved brief." >&2
            return 1
        fi
        printf 'draft-%s\n' "$language" > .project-draft
    fi
}

implement_project() {
    git var GIT_AUTHOR_IDENT >/dev/null
    git var GIT_COMMITTER_IDENT >/dev/null
    git init -q -b "feat/$name"
    cp -R "$SCRIPT_DIR/lib/templates/.githooks" .
    ./.githooks/setup.sh
    git add CLAUDE.md AGENTS.md agents .githooks
    git commit -qm "Record the approved scope and guard the first implementation"
    unlink .project-draft
    mkdir -p bin build docs include lib scripts src tests vendor
    touch {build,bin,lib,vendor}/.gitkeep
    create_gitignore
    create_cmake
    create_clangd
    create_clang_format
    create_sources
    create_project_scripts
    create_makefile
    create_docs "$name"
    create_readme "$name"
    cp "$SCRIPT_DIR/lib/templates/"{CMakePresets.json,.clang-tidy} .
    if command -v clang-format >/dev/null; then
        find src include tests -type f -exec clang-format -i {} +
    fi
    cmake --workflow --preset verify
    git add .gitignore .clang* CMakeLists.txt CMakePresets.json Doxyfile Makefile README.md bin build docs include lib scripts src tests vendor
    git commit -qm "Provide a working $standard baseline for the first milestone"
    echo "Starter verified. Next: cd $target && make run"
}

generate_project() {
    local language=$1 standard=C23 command=generate-$1-project
    shift
    if [[ $language == cpp ]]; then standard=C++23; fi
    if ! { [[ $# == 1 && $1 != -* ]] || [[ $# == 2 && $1 == --resume ]]; }; then
        echo "Usage: $command [--resume] <project-directory>" >&2
        return 2
    fi
    local target=${!#} name
    name=$(basename -- "$target")
    if [[ ! $name =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ ]]; then
        echo "Use a folder name containing letters, numbers, underscores or dashes." >&2
        return 2
    fi
    local module
    # shellcheck source=/dev/null
    source "$SCRIPT_DIR/lib/brief.sh"
    for module in gitignore cmake clangd clang_format sources project_scripts makefile readme docs; do
        # shellcheck source=/dev/null
        source "$SCRIPT_DIR/lib/$language/$module.sh"
    done
    prepare_directory "$1"
    if [[ $(<.project-draft) == draft-* ]]; then collect_brief; fi
    if approve_brief; then
        implement_project
    else
        echo "Brief saved. Next: $command --resume $target"
    fi
}
