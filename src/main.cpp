#include <iostream>
#include <string_view>

#include "greeter.hpp"

int main(int argc, char* argv[]) {
    std::string_view name = argc > 1 ? argv[1] : "";
    std::cout << example::greet(name) << '\n';
    return 0;
}
