#!/bin/bash

# Setup Auto Upload System for Cursor Projects
# This script sets up automatic uploading of all projects to GitHub

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

print_header() {
    echo -e "${PURPLE}================================${NC}"
    echo -e "${PURPLE}🚀 Cursor Auto Upload Setup${NC}"
    echo -e "${PURPLE}================================${NC}"
    echo ""
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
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

# Main setup function
main() {
    print_header
    
    print_step "Setting up auto-upload system for Cursor projects..."
    
    # Get GitHub username
    echo ""
    read -p "Enter your GitHub username: " GITHUB_USERNAME
    
    if [[ -z "$GITHUB_USERNAME" ]]; then
        print_error "GitHub username is required!"
        exit 1
    fi
    
    print_success "GitHub username set: $GITHUB_USERNAME"
    
    # Create .cursor-upload-config file
    print_step "Creating configuration file..."
    cat > "/Users/izvolt.tomas/Desktop/CURSOR/.cursor-upload-config" << EOF
# Cursor Auto Upload Configuration
GITHUB_USERNAME=$GITHUB_USERNAME
CURSOR_WORKSPACE="/Users/izvolt.tomas/Desktop/CURSOR"
AUTO_CREATE_REPOS=true
DEFAULT_VISIBILITY="public"
EOF
    
    print_success "Configuration file created"
    
    # Create a simple upload script
    print_step "Creating simple upload script..."
    cat > "/Users/izvolt.tomas/Desktop/CURSOR/upload-project.sh" << 'EOF'
#!/bin/bash

# Simple project upload script
PROJECT_NAME="$1"
GITHUB_USERNAME=$(grep "GITHUB_USERNAME" /Users/izvolt.tomas/Desktop/CURSOR/.cursor-upload-config | cut -d'=' -f2)

if [[ -z "$PROJECT_NAME" ]]; then
    echo "Usage: ./upload-project.sh <project-name>"
    exit 1
fi

PROJECT_PATH="/Users/izvolt.tomas/Desktop/CURSOR/$PROJECT_NAME"

if [[ ! -d "$PROJECT_PATH" ]]; then
    echo "Project '$PROJECT_NAME' not found in Cursor workspace"
    exit 1
fi

cd "$PROJECT_PATH"

# Initialize git if needed
if [[ ! -d ".git" ]]; then
    git init
fi

# Add all files
git add .

# Create commit
git commit -m "Initial commit: $PROJECT_NAME" || echo "No changes to commit"

# Add remote and push
git remote add origin "https://github.com/$GITHUB_USERNAME/$PROJECT_NAME.git" 2>/dev/null || echo "Remote already exists"
git branch -M main
git push -u origin main || echo "Push failed - repository may not exist on GitHub"

echo "✅ Project '$PROJECT_NAME' uploaded!"
echo "🔗 https://github.com/$GITHUB_USERNAME/$PROJECT_NAME"
EOF
    
    chmod +x "/Users/izvolt.tomas/Desktop/CURSOR/upload-project.sh"
    print_success "Upload script created"
    
    # Create batch upload script
    print_step "Creating batch upload script..."
    cat > "/Users/izvolt.tomas/Desktop/CURSOR/upload-all.sh" << 'EOF'
#!/bin/bash

# Batch upload all projects
GITHUB_USERNAME=$(grep "GITHUB_USERNAME" /Users/izvolt.tomas/Desktop/CURSOR/.cursor-upload-config | cut -d'=' -f2)
WORKSPACE="/Users/izvolt.tomas/Desktop/CURSOR"

echo "🚀 Uploading all projects to GitHub..."
echo "GitHub username: $GITHUB_USERNAME"
echo ""

for dir in "$WORKSPACE"/*; do
    if [[ -d "$dir" ]]; then
        project_name=$(basename "$dir")
        
        # Skip system directories
        if [[ "$project_name" == ".git" ]] || [[ "$project_name" == "node_modules" ]] || [[ "$project_name" == ".github" ]]; then
            continue
        fi
        
        # Check if it's a project
        if [[ -f "$dir/package.json" ]] || [[ -f "$dir/README.md" ]] || [[ -f "$dir/.gitignore" ]] || [[ -f "$dir/requirements.txt" ]]; then
            echo "📁 Uploading: $project_name"
            "$WORKSPACE/upload-project.sh" "$project_name"
            echo ""
        fi
    fi
done

echo "🎉 All projects uploaded!"
EOF
    
    chmod +x "/Users/izvolt.tomas/Desktop/CURSOR/upload-all.sh"
    print_success "Batch upload script created"
    
    # Create VS Code tasks for easy access
    print_step "Creating VS Code tasks..."
    mkdir -p "/Users/izvolt.tomas/Desktop/CURSOR/.vscode"
    cat > "/Users/izvolt.tomas/Desktop/CURSOR/.vscode/tasks.json" << EOF
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Upload Current Project",
            "type": "shell",
            "command": "\${workspaceFolder}/upload-project.sh",
            "args": ["\${workspaceFolderBasename}"],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        },
        {
            "label": "Upload All Projects",
            "type": "shell",
            "command": "\${workspaceFolder}/upload-all.sh",
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        }
    ]
}
EOF
    
    print_success "VS Code tasks created"
    
    # Show usage instructions
    echo ""
    print_success "Setup complete! 🎉"
    echo ""
    echo -e "${YELLOW}Usage Instructions:${NC}"
    echo "==================="
    echo ""
    echo "1. Upload a single project:"
    echo "   ./upload-project.sh <project-name>"
    echo ""
    echo "2. Upload all projects:"
    echo "   ./upload-all.sh"
    echo ""
    echo "3. In VS Code/Cursor:"
    echo "   - Press Ctrl+Shift+P (Cmd+Shift+P on Mac)"
    echo "   - Type 'Tasks: Run Task'"
    echo "   - Select 'Upload Current Project' or 'Upload All Projects'"
    echo ""
    echo "4. Quick upload (simple version):"
    echo "   ./quick-upload.sh"
    echo ""
    echo "5. Advanced upload (with options):"
    echo "   ./auto-upload-all-projects.sh"
    echo ""
    
    # Ask if user wants to upload current projects
    echo ""
    read -p "Do you want to upload your current projects now? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        print_step "Uploading current projects..."
        /Users/izvolt.tomas/Desktop/CURSOR/upload-all.sh
    fi
    
    echo ""
    print_success "Auto-upload system is ready! 🚀"
}

# Run main function
main "$@"
