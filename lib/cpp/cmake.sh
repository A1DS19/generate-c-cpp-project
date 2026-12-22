#!/usr/bin/env bash
create_cmake() {
    sed -e 's/@LANG@/CXX/g' -e 's/@EXT@/cpp/g' -e 's|@SOURCES@|"src/*.cpp" "src/*.cxx" "src/*.cc"|' \
        -e 's|@VENDOR@|"vendor/*/src/*.cpp" "vendor/*/src/*.cxx"|' "$SCRIPT_DIR/lib/templates/CMakeLists.txt.in" > CMakeLists.txt
}
