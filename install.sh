#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$HOME/.local/bin"
languages=(c cpp)
if (( $# )); then languages=("$@"); fi
for lang in "${languages[@]}"; do
    [[ $lang == c || $lang == cpp ]] || exit 2
    destination="$HOME/.local/bin/generate-$lang-project"
    source_path="$PWD/generate-$lang-project.sh"
    if [[ -L $destination && $(readlink "$destination") == "$source_path" ]]; then continue; fi
    ln -sT "$source_path" "$destination"
done
echo 'Keep this checkout in place and put ~/.local/bin first on PATH.'
