#!/bin/bash

# Quick Upload Script for Cursor Projects
# Simple script to upload all projects to GitHub

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🚀 Quick Upload to GitHub${NC}"
echo "=========================="
echo ""

# Get GitHub username
read -p "Enter your GitHub username: " GITHUB_USERNAME

# Current workspace
WORKSPACE="/Users/izvolt.tomas/Desktop/CURSOR"

echo -e "${BLUE}Scanning for projects...${NC}"

# Find all directories that look like projects
for dir in "$WORKSPACE"/*; do
    if [[ -d "$dir" ]]; then
        project_name=$(basename "$dir")
        
        # Skip if it's not a project directory
        if [[ "$project_name" == ".git" ]] || [[ "$project_name" == "node_modules" ]]; then
            continue
        fi
        
        # Check if it has project files
        if [[ -f "$dir/package.json" ]] || [[ -f "$dir/README.md" ]] || [[ -f "$dir/.gitignore" ]]; then
            echo -e "${YELLOW}Found project: $project_name${NC}"
            
            cd "$dir"
            
            # Initialize git if needed
            if [[ ! -d ".git" ]]; then
                echo "  Initializing git..."
                git init
            fi
            
            # Add all files
            echo "  Adding files..."
            git add .
            
            # Create commit
            echo "  Creating commit..."
            git commit -m "Initial commit: $project_name" || echo "  No changes to commit"
            
            # Add remote
            echo "  Adding GitHub remote..."
            git remote add origin "https://github.com/$GITHUB_USERNAME/$project_name.git" 2>/dev/null || echo "  Remote already exists"
            
            # Set main branch and push
            echo "  Pushing to GitHub..."
            git branch -M main
            git push -u origin main || echo -e "${YELLOW}  Push failed - repository may not exist on GitHub${NC}"
            
            echo -e "${GREEN}  ✅ $project_name uploaded!${NC}"
            echo "  🔗 https://github.com/$GITHUB_USERNAME/$project_name"
            echo ""
            
            cd "$WORKSPACE"
        fi
    fi
done

echo -e "${GREEN}🎉 Upload complete!${NC}"
echo ""
echo "Note: If any projects failed to push, you may need to create the repositories on GitHub first:"
echo "1. Go to https://github.com/new"
echo "2. Create repositories with the same names as your project folders"
echo "3. Run this script again"
