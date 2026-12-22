#!/usr/bin/env bash
create_cmake() {
    sed -e 's/@LANG@/C/g' -e 's/@EXT@/c/g' -e 's|@SOURCES@|"src/*.c"|' \
        -e 's|@VENDOR@|"vendor/*/src/*.c"|' "$SCRIPT_DIR/lib/templates/CMakeLists.txt.in" > CMakeLists.txt
}
