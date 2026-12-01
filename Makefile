.PHONY: all day1 day2 day3 day4 day5 day6 day7 day8 day9 day10 \
        day11 day12 day13 day14 day15 day16 day17 day18 day19 day20 \
        day21 day22 day23 day24 day25 \
        clean help

# ─────────────────────────────────────────────────────────────────────────────
# Advent of Code 2026 — Multi-language Solutions
# ─────────────────────────────────────────────────────────────────────────────

# Language choice per day
DAY1_LANG    := bash
DAY2_LANG    := bash
DAY3_LANG    := bash
# DAY4_LANG := rust
# DAY5_LANG := ruby
# ... etc

# ─────────────────────────────────────────────────────────────────────────────
# Directory and file resolution
# ─────────────────────────────────────────────────────────────────────────────

SRCDIR := src
DAYS_SOLVED := $(patsubst $(SRCDIR)/day%/,%,$(dir $(wildcard $(SRCDIR)/day*/)))

# Resolve solution file for a given day and part
# Usage: $(call solve_file,dayN,pt1) => src/dayN/pt1.<lang>
define solve_file
$(wildcard $(SRCDIR)/$(1)/$(2).*)
endef

# Resolve input file (prefer input.txt over example.txt)
define input_file
$(or $(wildcard $(SRCDIR)/$(1)/input.txt),$(wildcard $(SRCDIR)/$(1)/example.txt),/dev/null)
endef

# ─────────────────────────────────────────────────────────────────────────────
# Pattern rules for running solutions
# ─────────────────────────────────────────────────────────────────────────────

# day<N>-example: run pt1 and pt2 with example.txt
day%-example:
	@day="day$*"; \
	if [ -f "$(SRCDIR)/$$day/example.txt" ]; then \
		echo "[$$day — example input]"; \
		echo ""; \
		$(call run_part,$$day,pt1,example); \
		$(call run_part,$$day,pt2,example); \
	else \
		echo "[$$day] No example.txt found"; \
	fi

# day<N>-input: run pt1 and pt2 with input.txt
day%-input:
	@day="day$*"; \
	if [ -f "$(SRCDIR)/$$day/input.txt" ]; then \
		echo "[$$day — puzzle input]"; \
		echo ""; \
		$(call run_part,$$day,pt1,input); \
		$(call run_part,$$day,pt2,input); \
	else \
		echo "[$$day] No input.txt found"; \
	fi

# day<N>-pt<M>: run specific part with input.txt (or example.txt if input missing)
day%-pt1:
	@day="day$*"; \
	$(call run_part,$$day,pt1,input)

day%-pt2:
	@day="day$*"; \
	$(call run_part,$$day,pt2,input)

# ─────────────────────────────────────────────────────────────────────────────
# Execution helper
# ─────────────────────────────────────────────────────────────────────────────

# $(call run_part,dayN,ptX,input|example)
define run_part
	@day=$(1); part=$(2); input_type=$(3); \
	src="$$(call solve_file,$$day,$$part)"; \
	input="$$(if $$(filter $$input_type,input),$(SRCDIR)/$$day/input.txt,$(SRCDIR)/$$day/example.txt)"; \
	\
	if [ -z "$$src" ]; then \
		echo "  $$part: solution not found"; \
		exit 1; \
	fi; \
	\
	if [ ! -f "$$input" ]; then \
		echo "  $$part: input file not found ($$input)"; \
		exit 1; \
	fi; \
	\
	echo "  $$part:"; \
	if [ -x "$$src" ]; then \
		"$$src" < "$$input"; \
	else \
		case "$$src" in \
			*.sh) bash "$$src" < "$$input" ;; \
			*.rb) ruby "$$src" < "$$input" ;; \
			*.rs) rustc -O "$$src" -o /tmp/aoc_$$$$ && /tmp/aoc_$$$$ < "$$input" && rm /tmp/aoc_$$$$ ;; \
			*.c)  cc -O2 "$$src" -o /tmp/aoc_$$$$ && /tmp/aoc_$$$$ < "$$input" && rm /tmp/aoc_$$$$ ;; \
			*.go) go run "$$src" < "$$input" ;; \
			*.zig) zig build-exe -O ReleaseFast "$$src" -femit-bin=/tmp/aoc_$$$$ && /tmp/aoc_$$$$ < "$$input" && rm /tmp/aoc_$$$$ ;; \
			*)    echo "  Unsupported language: $$src"; exit 1 ;; \
		esac; \
	fi; \
	echo ""
endef

# ─────────────────────────────────────────────────────────────────────────────
# Main targets
# ─────────────────────────────────────────────────────────────────────────────

# Run all days (both parts) with input.txt
all: $(addprefix day,$(DAYS_SOLVED))-input

# Run a specific day (both parts) with input.txt
# Usage: make day1
day1 day2 day3 day4 day5 day6 day7 day8 day9 day10 \
day11 day12 day13 day14 day15 day16 day17 day18 day19 day20 \
day21 day22 day23 day24 day25:
	@$(MAKE) $@-input

help:
	@echo "Advent of Code 2026 — Available targets:"
	@echo ""
	@echo "  make day<N>              Run both parts of day N with input.txt"
	@echo "  make day<N>-input        Run both parts of day N with input.txt"
	@echo "  make day<N>-example      Run both parts of day N with example.txt"
	@echo "  make day<N>-pt1          Run part 1 of day N with input.txt"
	@echo "  make day<N>-pt2          Run part 2 of day N with input.txt"
	@echo ""
	@echo "  make all                 Run all days with input.txt"
	@echo "  make help                Show this message"
	@echo ""
	@echo "Available days (solved): $(DAYS_SOLVED)"

clean:
	@rm -f /tmp/aoc_*
	@echo "Cleaned up temporary binaries"
