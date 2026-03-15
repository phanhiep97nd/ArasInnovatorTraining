#!/bin/bash
# =============================================================================
# Aras Innovator - Start Script (Linux/macOS/WSL)
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "========================================"
echo "  Aras Innovator - Docker Environment"
echo "========================================"
echo ""

# Check .env file
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}[WARN] .env not found. Copying from .env.example...${NC}"
    cp .env.example .env
    echo -e "${RED}[ACTION] Please edit .env and set your values, then re-run this script.${NC}"
    exit 1
fi

# Check MSI installer
if [ ! -f "aras/setup/InnovatorSetup.msi" ]; then
    echo -e "${RED}[ERROR] InnovatorSetup.msi not found!${NC}"
    echo "  Please download Aras Innovator from https://www.aras.com/community"
    echo "  and place it at: aras/setup/InnovatorSetup.msi"
    exit 1
fi

# Check license config
if [ ! -f "aras/config/InnovatorServerConfig.xml" ]; then
    echo -e "${RED}[ERROR] InnovatorServerConfig.xml not found!${NC}"
    echo "  Please copy the template and fill in your license:"
    echo "  cp aras/config/InnovatorServerConfig.xml.template aras/config/InnovatorServerConfig.xml"
    exit 1
fi

echo -e "${GREEN}[OK] All prerequisites found.${NC}"
echo ""

# Check Docker
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}[ERROR] Docker is not running. Please start Docker Desktop.${NC}"
    exit 1
fi

echo -e "${YELLOW}[INFO] Note: Aras Innovator requires Windows Containers mode in Docker Desktop.${NC}"
echo "       If using Linux Containers, run SQL Server only:"
echo "       docker-compose -f docker-compose.sqlonly.yml up -d"
echo ""

read -p "Start full stack (Windows containers)? [y/N]: " choice
if [[ "$choice" =~ ^[Yy]$ ]]; then
    echo "Starting Aras Innovator full stack..."
    docker-compose up -d --build
    echo ""
    echo -e "${GREEN}Started! Access Aras Innovator at: http://localhost/Innovator${NC}"
    echo "  Username: admin"
    echo "  Password: innovator"
else
    echo "Starting SQL Server only (Linux containers)..."
    docker-compose -f docker-compose.sqlonly.yml up -d --build
    echo ""
    echo -e "${GREEN}SQL Server started on port 1433${NC}"
fi
