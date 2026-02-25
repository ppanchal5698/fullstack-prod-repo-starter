#!/bin/bash

# Docker Fullstack Project - Automated Fix Application Script
# This script backs up current files and applies all fixes

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}=================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}=================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Start
clear
print_header "Docker Fullstack Fix Application Script"
echo ""

# Check if we're in the right directory
if [ ! -f "docker-compose.yml" ]; then
    print_error "docker-compose.yml not found. Are you in the project root?"
    exit 1
fi

print_info "This script will:"
echo "  1. Backup existing configuration files"
echo "  2. Apply all fixes and improvements"
echo "  3. Create missing files"
echo "  4. Set up environment configuration"
echo ""

read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Aborted by user"
    exit 0
fi

# Create backup directory
BACKUP_DIR="backup-$(date +%Y%m%d-%H%M%S)"
print_info "Creating backup directory: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# Backup existing files
print_header "Step 1: Backing up existing files"

backup_file() {
    if [ -f "$1" ]; then
        cp "$1" "$BACKUP_DIR/"
        print_success "Backed up: $1"
    else
        print_warning "File not found (will be created): $1"
    fi
}

backup_file "docker-compose.yml"
backup_file "docker-compose.prod.yml"
backup_file "backend/Dockerfile"
backup_file "backend/requirements.txt"
backup_file "frontend/Dockerfile"
backup_file "frontend/package.json"
backup_file "README.md"

# Create directories if they don't exist
print_header "Step 2: Creating directory structure"

mkdir -p backend/app
mkdir -p frontend/src
mkdir -p infra/scripts
print_success "Directory structure created"

# Apply fixes (Note: In actual use, you'd copy from the fixed files)
print_header "Step 3: Applying fixes"
print_warning "Please manually copy the fixed files from the outputs directory"
print_info "Run the following commands:"
echo ""
echo "# Backend files"
echo "cp path/to/backend-Dockerfile backend/Dockerfile"
echo "cp path/to/backend-requirements.txt backend/requirements.txt"
echo "cp path/to/backend-.dockerignore backend/.dockerignore"
echo "cp path/to/backend-app-main.py backend/app/main.py"
echo ""
echo "# Frontend files"
echo "cp path/to/frontend-Dockerfile frontend/Dockerfile"
echo "cp path/to/frontend-package.json frontend/package.json"
echo "cp path/to/frontend-next.config.js frontend/next.config.js"
echo "cp path/to/frontend-.dockerignore frontend/.dockerignore"
echo ""
echo "# Root files"
echo "cp path/to/docker-compose.yml ."
echo "cp path/to/docker-compose.prod.yml ."
echo "cp path/to/.env.example ."
echo "cp path/to/README.md ."
echo ""

# Create .env if it doesn't exist
print_header "Step 4: Environment configuration"

if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        cp .env.example .env
        print_success "Created .env from .env.example"
        print_warning "Please edit .env with your configuration"
    else
        print_error ".env.example not found. Please copy it first."
    fi
else
    print_info ".env already exists (not overwriting)"
fi

# Clean up old containers and volumes
print_header "Step 5: Cleanup (optional)"
read -p "Do you want to remove old containers and volumes? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Stopping and removing containers..."
    docker-compose down -v || print_warning "Failed to stop containers (might not be running)"
    print_success "Cleanup completed"
else
    print_info "Skipped cleanup"
fi

# Final instructions
print_header "✓ Migration Preparation Complete!"
echo ""
print_info "Next steps:"
echo "1. Copy all fixed files using the commands shown above"
echo "2. Edit .env with your configuration"
echo "3. Build and start services:"
echo "   docker-compose build --no-cache"
echo "   docker-compose up -d"
echo "4. Verify health:"
echo "   docker-compose ps"
echo "   curl http://localhost:8000/health"
echo ""
print_info "Backup saved in: $BACKUP_DIR"
print_success "Review FIXES_SUMMARY.md for detailed changes"
echo ""
print_header "Done! 🚀"
