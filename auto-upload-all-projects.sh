#!/bin/bash

# Auto Upload All Projects to GitHub
# This script automatically uploads all projects from your Cursor workspace to GitHub

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CURSOR_WORKSPACE="/Users/izvolt.tomas/Desktop/CURSOR"
GITHUB_USERNAME=""
DRY_RUN=false
SKIP_EXISTING=true

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if a directory is a project
is_project() {
    local dir="$1"
    
    # Check for common project indicators
    if [[ -f "$dir/package.json" ]] || [[ -f "$dir/requirements.txt" ]] || [[ -f "$dir/Cargo.toml" ]] || [[ -f "$dir/pom.xml" ]] || [[ -f "$dir/go.mod" ]] || [[ -f "$dir/Pipfile" ]] || [[ -f "$dir/composer.json" ]] || [[ -f "$dir/Gemfile" ]]; then
        return 0
    fi
    
    # Check for common project files
    if [[ -f "$dir/README.md" ]] || [[ -f "$dir/README.rst" ]] || [[ -f "$dir/README.txt" ]] || [[ -f "$dir/.gitignore" ]]; then
        return 0
    fi
    
    return 1
}

# Function to get project type
get_project_type() {
    local dir="$1"
    
    if [[ -f "$dir/package.json" ]]; then
        echo "Node.js/JavaScript"
    elif [[ -f "$dir/requirements.txt" ]] || [[ -f "$dir/Pipfile" ]]; then
        echo "Python"
    elif [[ -f "$dir/Cargo.toml" ]]; then
        echo "Rust"
    elif [[ -f "$dir/pom.xml" ]]; then
        echo "Java"
    elif [[ -f "$dir/go.mod" ]]; then
        echo "Go"
    elif [[ -f "$dir/composer.json" ]]; then
        echo "PHP"
    elif [[ -f "$dir/Gemfile" ]]; then
        echo "Ruby"
    else
        echo "Unknown"
    fi
}

# Function to create GitHub repository
create_github_repo() {
    local project_name="$1"
    local project_type="$2"
    local description="$3"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status "DRY RUN: Would create repository '$project_name' with description '$description'"
        return 0
    fi
    
    # Try to create repository using GitHub CLI if available
    if command -v gh &> /dev/null; then
        print_status "Creating repository '$project_name' using GitHub CLI..."
        if gh repo create "$project_name" --description "$description" --public --source=. --remote=origin --push; then
            print_success "Repository '$project_name' created successfully using GitHub CLI"
            return 0
        else
            print_warning "Failed to create repository using GitHub CLI, trying manual method..."
        fi
    fi
    
    # Manual method - provide instructions
    print_warning "Please create the repository manually:"
    echo "1. Go to https://github.com/new"
    echo "2. Repository name: $project_name"
    echo "3. Description: $description"
    echo "4. Make it Public"
    echo "5. Do NOT initialize with README"
    echo "6. Click 'Create repository'"
    echo ""
    read -p "Press Enter after creating the repository..."
    
    return 0
}

# Function to upload a single project
upload_project() {
    local project_path="$1"
    local project_name=$(basename "$project_path")
    local project_type=$(get_project_type "$project_path")
    
    print_status "Processing project: $project_name ($project_type)"
    
    # Check if already a git repository
    if [[ -d "$project_path/.git" ]]; then
        if [[ "$SKIP_EXISTING" == "true" ]]; then
            print_warning "Project '$project_name' is already a git repository, skipping..."
            return 0
        else
            print_status "Project '$project_name' is already a git repository, updating..."
        fi
    else
        print_status "Initializing git repository for '$project_name'..."
        cd "$project_path"
        git init
    fi
    
    # Create .gitignore if it doesn't exist
    if [[ ! -f "$project_path/.gitignore" ]]; then
        print_status "Creating .gitignore for '$project_name'..."
        cat > "$project_path/.gitignore" << EOF
# Dependencies
node_modules/
__pycache__/
*.pyc
*.pyo
*.pyd
.Python
env/
venv/
.venv/
pip-log.txt
pip-delete-this-directory.txt

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Build outputs
dist/
build/
*.egg-info/
.next/
out/

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Logs
logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Runtime data
pids
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/

# nyc test coverage
.nyc_output

# Dependency directories
jspm_packages/

# Optional npm cache directory
.npm

# Optional REPL history
.node_repl_history

# Output of 'npm pack'
*.tgz

# Yarn Integrity file
.yarn-integrity

# dotenv environment variables file
.env

# parcel-bundler cache (https://parceljs.org/)
.cache
.parcel-cache

# next.js build output
.next

# nuxt.js build output
.nuxt

# vuepress build output
.vuepress/dist

# Serverless directories
.serverless

# FuseBox cache
.fusebox/

# DynamoDB Local files
.dynamodb/

# TernJS port file
.tern-port
EOF
    fi
    
    # Create README if it doesn't exist
    if [[ ! -f "$project_path/README.md" ]]; then
        print_status "Creating README.md for '$project_name'..."
        cat > "$project_path/README.md" << EOF
# $project_name

A $project_type project.

## Description

This project was automatically uploaded from Cursor workspace.

## Getting Started

### Prerequisites

- [List any prerequisites here]

### Installation

\`\`\`bash
# Add installation instructions here
\`\`\`

### Usage

\`\`\`bash
# Add usage instructions here
\`\`\`

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is open source and available under the [MIT License](LICENSE).
EOF
    fi
    
    # Add all files
    print_status "Adding files to git repository..."
    git add .
    
    # Create commit
    print_status "Creating commit..."
    git commit -m "Initial commit: $project_name

- $project_type project
- Automatically uploaded from Cursor workspace
- Generated README and .gitignore files"

    # Create GitHub repository
    local description="$project_name - A $project_type project automatically uploaded from Cursor workspace"
    create_github_repo "$project_name" "$project_type" "$description"
    
    # Add remote and push
    if [[ "$DRY_RUN" == "false" ]]; then
        print_status "Adding GitHub remote and pushing..."
        git remote add origin "https://github.com/$GITHUB_USERNAME/$project_name.git" 2>/dev/null || true
        git branch -M main
        git push -u origin main
        
        print_success "Project '$project_name' uploaded successfully!"
        echo "Repository URL: https://github.com/$GITHUB_USERNAME/$project_name"
    fi
    
    cd "$CURSOR_WORKSPACE"
}

# Main function
main() {
    echo "🚀 Auto Upload All Projects to GitHub"
    echo "======================================"
    echo ""
    
    # Get GitHub username
    if [[ -z "$GITHUB_USERNAME" ]]; then
        read -p "Enter your GitHub username: " GITHUB_USERNAME
    fi
    
    # Ask for dry run
    read -p "Do you want to do a dry run first? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        DRY_RUN=true
        print_warning "Running in DRY RUN mode - no actual changes will be made"
    fi
    
    echo ""
    print_status "Scanning Cursor workspace: $CURSOR_WORKSPACE"
    
    # Find all projects
    local projects=()
    for dir in "$CURSOR_WORKSPACE"/*; do
        if [[ -d "$dir" ]] && [[ "$(basename "$dir")" != ".git" ]]; then
            if is_project "$dir"; then
                projects+=("$dir")
            fi
        fi
    done
    
    if [[ ${#projects[@]} -eq 0 ]]; then
        print_warning "No projects found in Cursor workspace"
        exit 0
    fi
    
    print_success "Found ${#projects[@]} project(s):"
    for project in "${projects[@]}"; do
        local name=$(basename "$project")
        local type=$(get_project_type "$project")
        echo "  - $name ($type)"
    done
    
    echo ""
    read -p "Do you want to upload all these projects? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_status "Upload cancelled"
        exit 0
    fi
    
    # Upload each project
    for project in "${projects[@]}"; do
        echo ""
        echo "=========================================="
        upload_project "$project"
        echo "=========================================="
    done
    
    echo ""
    print_success "All projects processed!"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_warning "This was a dry run. Run the script again without dry run to actually upload."
    fi
}

# Run main function
main "$@"
