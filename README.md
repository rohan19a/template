# C++ Starter

A minimal C++20 project built with a plain Makefile, with clang-format for formatting.

## Layout

```
include/        public headers
src/            sources (every .cpp under here is compiled automatically)
build/<config>/ build output, one folder per configuration
.clang-format   formatting rules
compile_flags.txt  include paths and flags for clangd / editor tooling
```

## Commands

| Command             | What it does                                                  |
| ------------------- | ------------------------------------------------------------- |
| `make`              | Debug build (`-O0 -g3`) → `build/debug/app`                   |
| `make release`      | Optimized build (`-O3 -DNDEBUG`) → `build/release/app`        |
| `make sanitize`     | AddressSanitizer + UBSan build → `build/sanitize/app`         |
| `make fast`         | Quickest compile (`-O0`, no debug info) → `build/fast/app`    |
| `make run`          | Build and run; `BUILD=release` etc. picks config, `ARGS="..."` passes arguments |
| `make format`       | Format every source and header in place                       |
| `make format-check` | Exit non-zero if anything is unformatted (for CI)             |
| `make clean`        | Delete `build/`                                               |
| `make help`         | List the targets                                              |

Builds run in parallel across all cores automatically. A `-j` you pass yourself wins.

### Options

- `CXX=g++`: use another compiler (default `clang++`)
- `JOBS=N`: number of parallel jobs
- `WERROR=1`: treat warnings as errors

Changing the compiler or flags rebuilds the affected configuration automatically.
`ccache` is used when it is installed.

## Requirements

- A C++20 compiler (clang++ or g++)
- GNU Make 3.81 or newer
- `clang-format` (for `make format`)
