.PHONY: all clean help \
        day1 day2 day3 day4 day5 day6 day7 day8 day9 day10 \
        day11 day12 day13 day14 day15 day16 day17 day18 day19 day20 \
        day21 day22 day23 day24 day25

# ─────────────────────────────────────────────────────────────────────────────
# Advent of Code 2026 — Multi-language Solutions
# ─────────────────────────────────────────────────────────────────────────────

SRCDIR := src

# Language choice per day (for reference only)
DAY1_LANG    := rust
DAY2_LANG    := bash
DAY3_LANG    := bash

# Discover solved days from directory structure
DAYS_SOLVED := $(patsubst $(SRCDIR)/day%/,%,$(dir $(wildcard $(SRCDIR)/day*/)))

# ─────────────────────────────────────────────────────────────────────────────
# Targets — use ./aoc-run for execution
# ─────────────────────────────────────────────────────────────────────────────

day%-pt1:
	@./aoc-run $* 1 input

day%-pt2:
	@./aoc-run $* 2 input

day%-pt1-example:
	@./aoc-run $* 1 example

day%-pt2-example:
	@./aoc-run $* 2 example

day%-example:
	@./aoc-run $* both example

day%-input:
	@./aoc-run $* both input

day1 day2 day3 day4 day5 day6 day7 day8 day9 day10 \
day11 day12 day13 day14 day15 day16 day17 day18 day19 day20 \
day21 day22 day23 day24 day25:
	@$(MAKE) $@-input

all: $(addprefix day,$(DAYS_SOLVED))-input

help:
	@echo "Advent of Code 2026 — Available targets:"
	@echo ""
	@echo "  make day<N>              Run both parts of day N with input.txt"
	@echo "  make day<N>-input        Run both parts of day N with input.txt"
	@echo "  make day<N>-example      Run both parts of day N with example.txt"
	@echo "  make day<N>-pt1          Run part 1 of day N with input.txt"
	@echo "  make day<N>-pt2          Run part 2 of day N with input.txt"
	@echo "  make day<N>-pt1-example  Run part 1 of day N with example.txt"
	@echo "  make day<N>-pt2-example  Run part 2 of day N with example.txt"
	@echo ""
	@echo "  make all                 Run all days with input.txt"
	@echo "  make help                Show this message"
	@echo ""
	@echo "Available days (solved): $(DAYS_SOLVED)"

clean:
	@rm -f /tmp/aoc_*
	@echo "Cleaned up temporary binaries"
