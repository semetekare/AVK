CC = gcc
CFLAGS = -O2 -g -std=c17 -Wall -Wextra -Wpedantic
BIN = ../.cache/task05

.DELETE_ON_ERROR:
.PHONY: all check fixed opt
all: $(BIN)/heat fixed opt
fixed: $(BIN)/heat_fixed
opt: $(BIN)/heat_opt

$(BIN):
	mkdir -p $@

$(BIN)/heat $(BIN)/heat_opt: $(BIN)/%: src/%.c | $(BIN)
	$(CC) $(CFLAGS) $< -o $@ -lm

$(BIN)/heat_fixed: $(BIN)/v1.c
	$(CC) $(CFLAGS) $< -o $@ -lm

# Основная серия v1..v8 и два отдельных опыта от v7 и v8.
$(BIN)/v1.c: src/heat.c
$(BIN)/v2.c: $(BIN)/v1.c
$(BIN)/v3.c: $(BIN)/v2.c
$(BIN)/v4.c: $(BIN)/v3.c
$(BIN)/v5.c: $(BIN)/v4.c
$(BIN)/v6.c: $(BIN)/v5.c
$(BIN)/v7.c: $(BIN)/v6.c
$(BIN)/v8.c $(BIN)/v8b.c: $(BIN)/v7.c
$(BIN)/v10.c: $(BIN)/v8.c

$(BIN)/v%.c: steps/v%.patch | $(BIN)
	patch -s -o - $(filter %.c,$^) < $< > $@

$(BIN)/v%: $(BIN)/v%.c
	$(CC) $(CFLAGS) $< -o $@ -lm

PROGRAM = $(BIN)/heat_opt
check: $(PROGRAM)
	$(PROGRAM) --n 512 --steps 100 --out $(BIN)/512x100.txt
	python3 check.py expected/512x100.txt $(BIN)/512x100.txt
	$(PROGRAM) --n 2048 --steps 200 --out $(BIN)/2048x200.txt
	python3 check.py expected/2048x200.txt $(BIN)/2048x200.txt
