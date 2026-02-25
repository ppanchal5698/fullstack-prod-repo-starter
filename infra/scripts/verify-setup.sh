#!/bin/bash

# Docker Fullstack Project - Verification Script
# Checks if all fixes have been properly applied

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASSED=0
FAILED=0
WARNINGS=0

print_header() {
    echo -e "${BLUE}=================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}=================================${NC}"
}

check_pass() {
    echo -e "${GREEN}✓ $1${NC}"
    ((PASSED++))
}

check_fail() {
    echo -e "${RED}✗ $1${NC}"
    ((FAILED++))
}

check_warn() {
    echo -e "${YELLOW}⚠ $1${NC}"
    ((WARNINGS++))
}

check_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Start verification
clear
print_header "Docker Fullstack Configuration Verification"
echo ""

# Check 1: Required files exist
print_header "1. Checking Required Files"

check_file() {
    if [ -f "$1" ]; then
        check_pass "File exists: $1"
    else
        check_fail "File missing: $1"
    fi
}

check_file "docker-compose.yml"
check_file "docker-compose.prod.yml"
check_file ".env.example"
check_file "backend/Dockerfile"
check_file "backend/requirements.txt"
check_file "backend/.dockerignore"
check_file "backend/app/main.py"
check_file "frontend/Dockerfile"
check_file "frontend/package.json"
check_file "frontend/next.config.js"
check_file "frontend/.dockerignore"

if [ -f ".env" ]; then
    check_pass "Environment file exists: .env"
else
    check_warn ".env file not found - create it from .env.example"
fi

echo ""

# Check 2: Docker Compose configuration
print_header "2. Checking Docker Compose Configuration"

if docker-compose config > /dev/null 2>&1; then
    check_pass "docker-compose.yml syntax is valid"
else
    check_fail "docker-compose.yml has syntax errors"
fi

# Check for required services
if grep -q "db:" docker-compose.yml; then
    check_pass "Database service configured"
else
    check_fail "Database service missing"
fi

if grep -q "redis:" docker-compose.yml; then
    check_pass "Redis service configured"
else
    check_warn "Redis service not found"
fi

if grep -q "healthcheck:" docker-compose.yml; then
    check_pass "Health checks configured"
else
    check_warn "Health checks not found"
fi

echo ""

# Check 3: Backend configuration
print_header "3. Checking Backend Configuration"

if grep -q "from fastapi import FastAPI" backend/app/main.py; then
    check_pass "FastAPI application found"
else
    check_fail "FastAPI application not properly configured"
fi

if grep -q "/health" backend/app/main.py; then
    check_pass "Health check endpoint found"
else
    check_fail "Health check endpoint missing"
fi

if grep -q "CORSMiddleware" backend/app/main.py; then
    check_pass "CORS middleware configured"
else
    check_warn "CORS middleware not found"
fi

if grep -q "USER appuser" backend/Dockerfile; then
    check_pass "Backend runs as non-root user"
else
    check_fail "Backend running as root (security issue)"
fi

echo ""

# Check 4: Frontend configuration
print_header "4. Checking Frontend Configuration"

if grep -q "output: 'standalone'" frontend/next.config.js; then
    check_pass "Next.js standalone output configured"
else
    check_fail "Standalone output not configured"
fi

if grep -q "FROM.*AS production" frontend/Dockerfile; then
    check_pass "Multi-stage production build configured"
else
    check_fail "Production build stage missing"
fi

if grep -q "USER nextjs" frontend/Dockerfile; then
    check_pass "Frontend runs as non-root user"
else
    check_fail "Frontend running as root (security issue)"
fi

echo ""

# Check 5: Environment variables
print_header "5. Checking Environment Configuration"

if [ -f ".env" ]; then
    if grep -q "POSTGRES_PASSWORD" .env; then
        check_pass "Database password configured"
    else
        check_warn "POSTGRES_PASSWORD not set"
    fi
    
    if grep -q "SECRET_KEY" .env; then
        check_pass "SECRET_KEY configured"
    else
        check_warn "SECRET_KEY not set"
    fi
    
    if grep -q "NEXT_PUBLIC_API_URL" .env; then
        check_pass "API URL configured"
    else
        check_warn "NEXT_PUBLIC_API_URL not set"
    fi
else
    check_fail ".env file not found"
fi

echo ""

# Check 6: Docker availability
print_header "6. Checking Docker Installation"

if command -v docker &> /dev/null; then
    check_pass "Docker is installed"
    DOCKER_VERSION=$(docker --version)
    check_info "Version: $DOCKER_VERSION"
else
    check_fail "Docker not found"
fi

if command -v docker-compose &> /dev/null; then
    check_pass "Docker Compose is installed"
    COMPOSE_VERSION=$(docker-compose --version)
    check_info "Version: $COMPOSE_VERSION"
else
    check_fail "Docker Compose not found"
fi

echo ""

# Check 7: Running services (if applicable)
print_header "7. Checking Running Services (if started)"

if docker-compose ps | grep -q "Up"; then
    check_info "Services are running, checking health..."
    
    # Check if services are healthy
    if docker-compose ps | grep -q "backend.*healthy"; then
        check_pass "Backend service is healthy"
    else
        check_warn "Backend service not healthy (or health check pending)"
    fi
    
    if docker-compose ps | grep -q "db.*healthy"; then
        check_pass "Database service is healthy"
    else
        check_warn "Database service not healthy (or health check pending)"
    fi
    
    # Try to connect to backend
    if curl -s http://localhost:8000/health > /dev/null 2>&1; then
        check_pass "Backend health endpoint responding"
    else
        check_warn "Backend health endpoint not responding"
    fi
    
    # Try to connect to frontend
    if curl -s http://localhost:3000 > /dev/null 2>&1; then
        check_pass "Frontend is accessible"
    else
        check_warn "Frontend not accessible"
    fi
else
    check_info "Services not running (use 'docker-compose up' to start)"
fi

echo ""

# Summary
print_header "Verification Summary"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All critical checks passed!${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠ Please review warnings above${NC}"
    fi
    echo ""
    echo -e "${BLUE}Ready to start:${NC}"
    echo "  docker-compose up --build"
    exit 0
else
    echo -e "${RED}✗ Some checks failed. Please review and fix issues above.${NC}"
    echo ""
    echo "Common fixes:"
    echo "  1. Copy all fixed files from outputs directory"
    echo "  2. Create .env from .env.example"
    echo "  3. Review FIXES_SUMMARY.md for details"
    exit 1
fi
