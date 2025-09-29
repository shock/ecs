# Makefile for installing editable-claude-settings.sh into TARGET directory

# Targets
TARGET ?= /opt/local/bin

# Executable name
EXECUTABLE = edit-claude-settings.sh

# Default target
install: $(EXECUTABLE)
		cp $(EXECUTABLE) $(TARGET)
		@echo "Executable installed to $(TARGET)"

# Phony targets
.PHONY:
