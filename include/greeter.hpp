#pragma once

#include <string>
#include <string_view>

namespace example {

// Builds a greeting for `name`. An empty name greets the world.
std::string greet(std::string_view name);

}  // namespace example
