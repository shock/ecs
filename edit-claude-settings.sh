#!/bin/bash

# Interactive Claude Settings Editor
# Pure bash script for editing Claude settings files with arrow key navigation

# ANSI color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Global trap to restore terminal state on any exit
cleanup_terminal() {
    echo -ne "\033[?25h"  # Show cursor
    echo -ne "\033[0m"    # Reset colors
    stty echo             # Ensure echo is enabled
    exit 1
}
trap cleanup_terminal EXIT INT TERM

# Editor selection
EDITOR_CMD="${EDITOR:-vim}"

# Function to find .claude directory recursively
find_claude_dir() {
    local current_dir="$PWD"

    # First check current directory
    if [[ -d "$current_dir/.claude" ]]; then
        echo "$current_dir/.claude"
        return 0
    fi

    # Search recursively up the directory tree
    while [[ "$current_dir" != "/" && "$current_dir" != "$HOME" ]]; do
        current_dir="$(dirname "$current_dir")"
        local claude_dir="$current_dir/.claude"
        if [[ -d "$claude_dir" ]]; then
            echo "$claude_dir"
            return 0
        fi
    done

    # If we reach / or $HOME without finding .claude
    if [[ "$current_dir" == "$HOME" ]]; then
        echo "$HOME/.claude"
        return 1  # Indicates we're using home directory but .claude might not exist
    else
        echo ""  # Empty string indicates no .claude found
        return 2
    fi
}

export FIRST_RUN=1

# Function to clear menu area without clearing terminal history
clear_menu_area() {
    local options=("$@")

    # Output enough blank lines to clear the menu area
    # Menu has header (4 lines) + options + footer (2 lines) + padding
    local lines_needed=$((4 + ${#options[@]} + 2 + 2))  # Add extra padding

    # If not first run, start by moving cursor up lines_needed minus 1
    if [[ -z "$FIRST_RUN" ]]; then
        echo -ne "\033[${lines_needed}A"
        # move cursor down one line to avoid overwriting prompt
        echo -ne "\033[1B"
    else
        unset FIRST_RUN
    fi

    for ((i=0; i<lines_needed; i++)); do
        echo "                                                                                                           "
    done
    # Move cursor back to top of menu area
    echo -ne "\033[${lines_needed}A"
}

# Function to display menu with selection
show_menu() {
    local options=("$@")
    local selected=0
    local total=${#options[@]}

    # Clear screen and position cursor at top
    clear_menu_area "${options[@]}"

    while true; do
        # Print header
        echo -e "${CYAN}┌─────────────────────────────────────────────--┐${NC}"
        echo -e "${CYAN}│${WHITE}      Claude Settings Editor${CYAN}                   │${NC}"
        echo -e "${CYAN}│${WHITE}  Use arrow keys to navigate, Enter to select${CYAN}  │${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────--┘${NC}"
        echo

        # Print options
        for i in "${!options[@]}"; do
            local option="${options[$i]}"
            if [[ $i -eq $selected ]]; then
                echo -e "${GREEN}❯ ${WHITE}$option${NC}"
            else
                echo -e "  ${option}"
            fi
        done

        echo
        echo -e "${YELLOW}Press Ctrl+C to exit${NC}"

        # Read key input
        read -s -n1 key
        case "$key" in
            $'\033') # ESC sequence
                read -s -n2 -t 1 key2
                case "$key2" in
                    '[A') # Up arrow
                        ((selected--))
                        if [[ $selected -lt 0 ]]; then
                            selected=$((total - 1))
                        fi
                        clear_menu_area "${options[@]}"
                        ;;
                    '[B') # Down arrow
                        ((selected++))
                        if [[ $selected -ge $total ]]; then
                            selected=0
                        fi
                        clear_menu_area "${options[@]}"
                        ;;
                esac
                ;;
            '') # Enter key
                break
                ;;
            'q'|'Q')
                echo -e "\n${YELLOW}Exiting...${NC}"
                exit 0
                ;;
        esac
    done

    return $selected
}

# Function to edit a file
edit_file() {
    local file_path="$1"
    local file_dir="$(dirname "$file_path")"

    # Create directory if it doesn't exist
    if [[ ! -d "$file_dir" ]]; then
        echo -e "${YELLOW}Creating directory: $file_dir${NC}"
        mkdir -p "$file_dir"
    fi

    # Create file if it doesn't exist
    if [[ ! -f "$file_path" ]]; then
        echo -e "${YELLOW}Creating new file: $file_path${NC}"
        touch "$file_path"
    fi

    echo -e "${GREEN}Opening $file_path with $EDITOR_CMD${NC}"
    "$EDITOR_CMD" "$file_path"
}

# Function to get file path based on selection
get_file_path() {
    local selection="$1"
    local claude_dir="$2"

    case "$selection" in
        0) # Global settings
            echo "$HOME/.claude/settings.json"
            ;;
        1) # Project settings.json
            echo "$claude_dir/settings.json"
            ;;
        2) # Project settings.local.json
            echo "$claude_dir/settings.local.json"
            ;;
    esac
}

# Function to confirm file edit
confirm_edit() {
    local file_path="$1"

    echo -e "\n${YELLOW}About to edit: $file_path${NC}"
    echo -e "${YELLOW}Do you want to continue? (Y/n)${NC}"
    read -n1 -r confirm
    echo

    if [[ "$confirm" =~ [nN] ]]; then
        echo -e "${YELLOW}Edit cancelled.${NC}"
        return 1
    fi
    return 0
}

# Main function
main() {

    # Show initial file selection menu
    local options=(
        "~/.claude/settings.json (global)"
        ".claude/settings.json (project)"
        ".claude/settings.local.json (personal project)"
    )

    show_menu "${options[@]}"
    local selected=$?

    local selected_option="${options[$selected]}"
    echo -e "\n${GREEN}Selected: $selected_option${NC}"

    # Determine which file to edit and find appropriate .claude directory
    local file_path=""
    local claude_dir=""

    case "$selected" in
        0) # Global settings
            file_path="$HOME/.claude/settings.json"
            claude_dir="$HOME/.claude"
            ;;
        1|2) # Project settings files
            # Find .claude directory
            claude_dir="$(find_claude_dir)"
            local find_result=$?

            case "$find_result" in
                0) # Found .claude directory
                    echo -e "${GREEN}Found .claude directory: $claude_dir${NC}"
                    file_path="$(get_file_path "$selected" "$claude_dir")"
                    ;;
                1) # Using $HOME/.claude (directory might not exist)
                    echo -e "${YELLOW}No .claude directory found in project. Using $HOME/.claude${NC}"
                    claude_dir="$HOME/.claude"
                    file_path="$(get_file_path "$selected" "$claude_dir")"
                    ;;
                2) # No .claude found anywhere
                    echo -e "${RED}No .claude directory found!${NC}"
                    echo -e "${YELLOW}Would you like to create one in the current directory? (y/N)${NC}"
                    read -n1 -r create_choice
                    echo

                    if [[ "$create_choice" =~ [yY] ]]; then
                        claude_dir="$PWD/.claude"
                        mkdir -p "$claude_dir"
                        echo -e "${GREEN}Created $claude_dir${NC}"
                        file_path="$(get_file_path "$selected" "$claude_dir")"
                    else
                        echo -e "${YELLOW}No directory created. Exiting.${NC}"
                        exit 1
                    fi
                    ;;
            esac
            ;;
    esac

    # Check if file exists and ask to create if it doesn't
    if [[ ! -f "$file_path" ]]; then
        echo -e "${YELLOW}File does not exist: $file_path${NC}"
        echo -e "${YELLOW}Would you like to create it? (Y/n)${NC}"
        read -n1 -r create_file
        echo

        if [[ "$create_file" =~ [nN] ]]; then
            echo -e "${YELLOW}File not created. Exiting.${NC}"
            exit 1
        fi
    fi

    # Confirm edit
    if ! confirm_edit "$file_path"; then
        exit 1
    fi

    # Edit the file
    edit_file "$file_path"

    echo -e "\n${GREEN}Edit completed!${NC}"
}

# Run main function
main "$@"