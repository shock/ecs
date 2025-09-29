# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Status

This is currently an empty repository with no code committed. The repository contains:
- Basic git configuration
- Claude Code settings with Bash permissions enabled
- No package.json, source code, or build configuration yet

## Development Setup

When starting development in this repository:

1. **Initialize the project structure** - Create appropriate directories and files based on the intended project type
2. **Set up build tools** - Add package.json, build scripts, and development dependencies
3. **Configure development environment** - Set up linting, testing, and other development tools

## Claude Code Configuration

Current Claude Code permissions allow:
- Bash commands with tree pattern matching (`Bash(tree:*)`)
- Bash commands with bash pattern matching (`Bash(bash:*)`)
- Execution of the edit-claude-settings.sh script (`Bash(./edit-claude-settings.sh:*)`)

Additional permissions may need to be configured as the project grows and more tools are required.

## Interactive Claude Settings Editor

This repository includes `edit-claude-settings.sh` - a pure bash script for editing Claude settings files:

### Features
- Interactive arrow key navigation
- Recursive directory search for `.claude` folders
- Support for multiple settings files:
  - `.claude/settings.local.json` (local project)
  - `.claude/settings.json` (local project)
  - `~/.claude/settings.json` (global)
- Uses `$EDITOR` environment variable (defaults to `vim`)

### Usage
```bash
./edit-claude-settings.sh
```

The script will:
1. Search recursively up the directory tree for `.claude` folders
2. Present an interactive menu to select which directory to use
3. Show available settings files for editing
4. Open the selected file in your preferred editor