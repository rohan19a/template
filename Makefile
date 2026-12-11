# =============================================================================
#  C++ starter Makefile
#
#  make            debug build (default)
#  make release    optimized build
#  make sanitize   AddressSanitizer + UndefinedBehaviorSanitizer build
#  make fast       quickest compile: no optimization, no debug info
#  make run        build and run (BUILD=release|sanitize|fast to pick config)
#  make format     clang-format every source file in place
#  make format-check  fail if any file is not formatted (for CI)
#  make clean      remove all build output
#  make help       list targets
#
#  Each configuration builds into its own folder (build/<config>/), so
#  switching between them never forces a full rebuild.
# =============================================================================

# ---- Project ----------------------------------------------------------------
TARGET     := app
SRC_DIR    := src
INC_DIR    := include
BUILD_ROOT := build

# ---- Toolchain --------------------------------------------------------------
# Use clang++ unless CXX was set on the command line or in the environment.
ifeq ($(origin CXX),default)
  CXX := clang++
endif
CLANG_FORMAT ?= clang-format

# Use ccache automatically when it is installed.
CCACHE := $(shell command -v ccache 2>/dev/null)
ifneq ($(CCACHE),)
  CXX := $(CCACHE) $(CXX)
endif

# Parallel jobs for the build targets (override with JOBS=N).
JOBS ?= $(shell sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)

# ---- Common flags -----------------------------------------------------------
CXXSTD   := -std=c++20
WARNINGS := -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wsign-conversion \
            -Wnon-virtual-dtor -Wold-style-cast -Woverloaded-virtual \
            -Wnull-dereference -Wimplicit-fallthrough

CPPFLAGS += -I$(INC_DIR) -MMD -MP
CXXFLAGS += $(CXXSTD) $(WARNINGS)

ifeq ($(WERROR),1)
  CXXFLAGS += -Werror
endif

# ---- Build configurations ---------------------------------------------------
BUILD ?= debug

ifeq ($(BUILD),debug)
  CXXFLAGS += -O0 -g3
else ifeq ($(BUILD),release)
  CXXFLAGS += -O3 -DNDEBUG
else ifeq ($(BUILD),sanitize)
  SANITIZERS := -fsanitize=address,undefined -fno-sanitize-recover=all \
                -fno-omit-frame-pointer
  CXXFLAGS   += -O1 -g $(SANITIZERS)
  LDFLAGS    += $(SANITIZERS)
else ifeq ($(BUILD),fast)
  CXXFLAGS += -O0 -pipe
else
  $(error Unknown BUILD '$(BUILD)': use debug, release, sanitize or fast)
endif

# ---- Files ------------------------------------------------------------------
BUILD_DIR  := $(BUILD_ROOT)/$(BUILD)
BIN        := $(BUILD_DIR)/$(TARGET)
SRCS       := $(shell find $(SRC_DIR) -name '*.cpp')
OBJS       := $(SRCS:$(SRC_DIR)/%.cpp=$(BUILD_DIR)/obj/%.o)
DEPS       := $(OBJS:.o=.d)
FLAGS_FILE := $(BUILD_DIR)/.flags

FORMAT_FILES := $(shell find $(SRC_DIR) $(INC_DIR) \
                  \( -name '*.cpp' -o -name '*.hpp' -o -name '*.h' -o -name '*.cc' \) )

# ---- User-facing targets ----------------------------------------------------
.DEFAULT_GOAL := debug
.PHONY: debug release sanitize fast build run format format-check clean help FORCE

# Add -j$(JOBS) unless the user already passed -j to make themselves
# (forcing it again would make GNU make disable its jobserver and warn).
PARALLEL = $(if $(strip $(filter -j% --jobserver%,$(MAKEFLAGS)) \
             $(findstring j,$(filter-out -%,$(firstword $(MAKEFLAGS))))),,-j$(JOBS))

# Re-invoke make with the chosen configuration and parallel jobs.
debug release sanitize fast:
	@$(MAKE) --no-print-directory $(PARALLEL) BUILD=$@ build

build: $(BIN)

run:
	@$(MAKE) --no-print-directory $(BUILD)
	@./$(BIN) $(ARGS)

format:
	$(CLANG_FORMAT) -i $(FORMAT_FILES)

format-check:
	$(CLANG_FORMAT) --dry-run --Werror $(FORMAT_FILES)

clean:
	rm -rf $(BUILD_ROOT)

help:
	@echo "Build targets (output goes to $(BUILD_ROOT)/<config>/$(TARGET)):"
	@echo "  make / make debug   debug build: -O0 -g3"
	@echo "  make release        optimized build: -O3 -DNDEBUG"
	@echo "  make sanitize       ASan + UBSan build"
	@echo "  make fast           fastest compile: -O0, no debug info"
	@echo ""
	@echo "Other targets:"
	@echo "  make run            build and run (BUILD=release|sanitize|fast, ARGS=\"...\")"
	@echo "  make format         format all sources in place with clang-format"
	@echo "  make format-check   check formatting without changing files"
	@echo "  make clean          delete $(BUILD_ROOT)/"
	@echo ""
	@echo "Options: CXX=g++  JOBS=N  WERROR=1"

# ---- Build rules ------------------------------------------------------------
$(BIN): $(OBJS)
	@mkdir -p $(@D)
	$(CXX) $(LDFLAGS) $(OBJS) $(LDLIBS) -o $@
	@echo "Built $@"

$(BUILD_DIR)/obj/%.o: $(SRC_DIR)/%.cpp $(FLAGS_FILE)
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

# Rebuild everything in this config when the compiler or flags change
# (for example `make CXX=g++` or `make WERROR=1`). The file is only
# rewritten when its contents differ, so unchanged flags cost nothing.
CURRENT_FLAGS := $(CXX) $(CPPFLAGS) $(CXXFLAGS) $(LDFLAGS) $(LDLIBS)
$(FLAGS_FILE): FORCE
	@mkdir -p $(@D)
	@echo '$(CURRENT_FLAGS)' | cmp -s - $@ || echo '$(CURRENT_FLAGS)' > $@

-include $(DEPS)
