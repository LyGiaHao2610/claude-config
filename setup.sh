#!/bin/bash

# ============================================================
# Claude Config Setup Script
# Tạo symlinks từ project đến config trung tâm
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Config
BASE_CONFIG="$HOME/claude-config"
SHARED_DIRS=("agents" "commands" "skills" "templates")
PROJECT_DIRS=("docs" "plans")

# Functions
print_header() {
    echo -e "\n${BLUE}════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  🚀 Claude Config Setup${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

show_usage() {
    echo "Usage: $0 <project-path>"
    echo ""
    echo "Examples:"
    echo "  $0 /path/to/my-project"
    echo "  $0 ."
    echo "  $0 ~/Projects/my-app"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -l, --list     List all configured projects"
    echo "  -u, --update   Update all configured projects"
    echo ""
}

list_projects() {
    echo -e "\n${BLUE}Configured Projects:${NC}\n"
    
    if [ -f "$BASE_CONFIG/.projects" ]; then
        while IFS= read -r project; do
            if [ -d "$project" ]; then
                echo -e "  ${GREEN}✓${NC} $project"
            else
                echo -e "  ${RED}✗${NC} $project (not found)"
            fi
        done < "$BASE_CONFIG/.projects"
    else
        echo "  No projects configured yet."
    fi
    echo ""
}

update_all_projects() {
    echo -e "\n${BLUE}Updating all projects...${NC}\n"
    
    if [ -f "$BASE_CONFIG/.projects" ]; then
        while IFS= read -r project; do
            if [ -d "$project" ]; then
                setup_project "$project" "quiet"
            fi
        done < "$BASE_CONFIG/.projects"
        print_success "All projects updated!"
    else
        print_warning "No projects configured yet."
    fi
}

setup_project() {
    local PROJECT_PATH="$1"
    local QUIET="$2"
    
    # Resolve to absolute path
    PROJECT_PATH=$(cd "$PROJECT_PATH" 2>/dev/null && pwd)
    
    if [ -z "$PROJECT_PATH" ]; then
        print_error "Invalid project path"
        exit 1
    fi
    
    if [ -z "$QUIET" ]; then
        print_info "Setting up: $PROJECT_PATH"
    fi
    
    # Create .claude directory if not exists
    mkdir -p "$PROJECT_PATH/.claude"
    
    # Create symlinks for shared directories
    for dir in "${SHARED_DIRS[@]}"; do
        local target="$BASE_CONFIG/.claude/$dir"
        local link="$PROJECT_PATH/.claude/$dir"
        
        # Remove existing (file, link, or directory)
        if [ -e "$link" ] || [ -L "$link" ]; then
            rm -rf "$link"
        fi
        
        # Create symlink
        ln -s "$target" "$link"
        
        if [ -z "$QUIET" ]; then
            print_success "Linked: .claude/$dir"
        fi
    done
    
    # Create project-specific directories with templates
    for dir in "${PROJECT_DIRS[@]}"; do
        local project_dir="$PROJECT_PATH/.claude/$dir"
        
        if [ ! -d "$project_dir" ]; then
            mkdir -p "$project_dir"
            
            # Copy template files
            if [ -d "$BASE_CONFIG/.claude/$dir" ]; then
                # Only copy template/guide files, not actual content
                if [ -f "$BASE_CONFIG/.claude/$dir/HUONG-DAN.md" ]; then
                    cp "$BASE_CONFIG/.claude/$dir/HUONG-DAN.md" "$project_dir/"
                fi
            fi
            
            if [ -z "$QUIET" ]; then
                print_success "Created: .claude/$dir (project-specific)"
            fi
        else
            if [ -z "$QUIET" ]; then
                print_info "Exists: .claude/$dir (keeping existing)"
            fi
        fi
    done
    
    # Copy template docs for new projects
    local docs_dir="$PROJECT_PATH/.claude/docs"
    if [ ! -f "$docs_dir/boi-canh-san-pham.md" ]; then
        cp "$BASE_CONFIG/.claude/docs/boi-canh-san-pham.md" "$docs_dir/"
        cp "$BASE_CONFIG/.claude/docs/cong-nghe.md" "$docs_dir/"
        cp "$BASE_CONFIG/.claude/docs/he-thong-thiet-ke.md" "$docs_dir/"
        
        if [ -z "$QUIET" ]; then
            print_info "Copied template docs (customize these for your project)"
        fi
    fi
    
    # Symlink CLAUDE.md
    local claude_md="$PROJECT_PATH/CLAUDE.md"
    if [ -e "$claude_md" ] || [ -L "$claude_md" ]; then
        rm -f "$claude_md"
    fi
    ln -s "$BASE_CONFIG/CLAUDE.md" "$claude_md"
    
    if [ -z "$QUIET" ]; then
        print_success "Linked: CLAUDE.md"
    fi
    
    # Register project
    if [ -z "$QUIET" ]; then
        # Add to projects list (avoid duplicates)
        touch "$BASE_CONFIG/.projects"
        if ! grep -Fxq "$PROJECT_PATH" "$BASE_CONFIG/.projects" 2>/dev/null; then
            echo "$PROJECT_PATH" >> "$BASE_CONFIG/.projects"
        fi
    fi
    
    if [ -z "$QUIET" ]; then
        echo ""
        print_success "Setup complete for: $PROJECT_PATH"
        echo ""
        echo -e "${BLUE}Structure created:${NC}"
        echo "  $PROJECT_PATH/"
        echo "  ├── CLAUDE.md → ~/claude-config/CLAUDE.md"
        echo "  └── .claude/"
        echo "      ├── agents/    → ~/claude-config/.claude/agents/"
        echo "      ├── commands/  → ~/claude-config/.claude/commands/"
        echo "      ├── skills/    → ~/claude-config/.claude/skills/"
        echo "      ├── templates/ → ~/claude-config/.claude/templates/"
        echo "      ├── docs/      (project-specific) ← CUSTOMIZE THIS"
        echo "      └── plans/     (project-specific)"
        echo ""
        echo -e "${YELLOW}Next steps:${NC}"
        echo "  1. Edit .claude/docs/boi-canh-san-pham.md with your product info"
        echo "  2. Edit .claude/docs/he-thong-thiet-ke.md with your design system"
        echo "  3. Edit .claude/docs/cong-nghe.md with your tech stack"
        echo ""
    fi
}

# Main
print_header

# Parse arguments
case "$1" in
    -h|--help)
        show_usage
        exit 0
        ;;
    -l|--list)
        list_projects
        exit 0
        ;;
    -u|--update)
        update_all_projects
        exit 0
        ;;
    "")
        print_error "Missing project path"
        show_usage
        exit 1
        ;;
    *)
        if [ ! -d "$1" ]; then
            print_error "Directory not found: $1"
            exit 1
        fi
        setup_project "$1"
        ;;
esac

