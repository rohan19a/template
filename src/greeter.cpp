#include "greeter.hpp"

namespace example {

std::string greet(std::string_view name) {
    if (name.empty()) {
        name = "world";
    }
    std::string greeting = "Hello, ";
    greeting += name;
    greeting += '!';
    return greeting;
}

}  // namespace example
