#!/usr/bin/env bash
create_sources() {
    cat > include/main.hpp <<'EOF_HEADER'
#pragma once
#include <string>
#include <string_view>

std::string greeting(std::string_view name);
EOF_HEADER

    cat > tests/test_main.cpp <<'EOF_TEST'
#include "main.hpp"
#include <cstdlib>
#include <iostream>

int main() {
    if (greeting("C++") != "Hello, C++!" || greeting("") != "Hello, World!") {
        std::cerr << "Unexpected greeting\n";
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
EOF_TEST

    cat > src/greeting.cpp <<'EOF_CORE'
#include "main.hpp"

std::string greeting(std::string_view name) {
    return "Hello, " + std::string(name.empty() ? "World" : name) + "!";
}
EOF_CORE

    cat > src/main.cpp <<'EOF_MAIN'
#include "main.hpp"
#include <iostream>

int main() {
    std::cout << greeting("") << '\n' << greeting("Modern C++") << '\n';
}
EOF_MAIN
}
