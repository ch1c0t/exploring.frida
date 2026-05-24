# Variables
CC = gcc
CFLAGS = -Wall -Wextra -O2
SRC_DIR = src
BIN_DIR = bin

# Find all .c files in the source directory
SRCS = $(wildcard $(SRC_DIR)/*.c)

# Generate a list of binary paths (bin/filename) by replacing src/%.c with bin/%
BINS = $(patsubst $(SRC_DIR)/%.c, $(BIN_DIR)/%, $(SRCS))

# Default target to build all binaries
all: $(BIN_DIR) $(BINS)

# Rule to create the binary directory if it doesn't exist
$(BIN_DIR):
	mkdir -p $(BIN_DIR)

# Pattern rule to compile each .c file into its own binary
$(BIN_DIR)/%: $(SRC_DIR)/%.c
	$(CC) $(CFLAGS) $< -o $@

# Clean target to remove compiled binaries
clean:
	rm -rf $(BIN_DIR)

.PHONY: all clean
