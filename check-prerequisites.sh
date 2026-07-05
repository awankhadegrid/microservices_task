#!/bin/bash

echo "========================================="
echo "Checking Prerequisites"
echo "========================================="

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ISSUES=0

# Check Java
echo ""
echo "Checking Java..."
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d'.' -f1)
    if [ "$JAVA_VERSION" -ge 17 ]; then
        echo -e "${GREEN}✓ Java $JAVA_VERSION installed${NC}"
        java -version 2>&1 | head -1
    else
        echo -e "${RED}✗ Java 17 or higher required (found Java $JAVA_VERSION)${NC}"
        ISSUES=$((ISSUES + 1))
    fi
else
    echo -e "${RED}✗ Java not found${NC}"
    echo "  Install: brew install openjdk@17"
    ISSUES=$((ISSUES + 1))
fi

# Check Maven
echo ""
echo "Checking Maven..."
if command -v mvn &> /dev/null; then
    echo -e "${GREEN}✓ Maven installed${NC}"
    mvn -version | head -1
else
    echo -e "${RED}✗ Maven not found${NC}"
    echo "  Install: brew install maven"
    ISSUES=$((ISSUES + 1))
fi

# Check PostgreSQL
echo ""
echo "Checking PostgreSQL..."
if command -v psql &> /dev/null; then
    echo -e "${GREEN}✓ PostgreSQL installed${NC}"
    psql --version
    
    # Check if running
    if brew services list | grep postgresql | grep started &> /dev/null; then
        echo -e "${GREEN}✓ PostgreSQL is running${NC}"
    else
        echo -e "${YELLOW}⚠ PostgreSQL is installed but not running${NC}"
        echo "  Start: brew services start postgresql"
        ISSUES=$((ISSUES + 1))
    fi
else
    echo -e "${RED}✗ PostgreSQL not found${NC}"
    echo "  Install: brew install postgresql"
    ISSUES=$((ISSUES + 1))
fi

# Check ports
echo ""
echo "Checking required ports..."
for PORT in 8761 8080 8081 8082; do
    if lsof -ti:$PORT &> /dev/null; then
        echo -e "${YELLOW}⚠ Port $PORT is in use${NC}"
        echo "  Process: $(lsof -ti:$PORT | xargs ps -p | tail -1)"
        ISSUES=$((ISSUES + 1))
    else
        echo -e "${GREEN}✓ Port $PORT is available${NC}"
    fi
done

# Check database
echo ""
echo "Checking databases..."
if command -v psql &> /dev/null; then
    # Check springweb database
    if psql -U postgres -lqt | cut -d \| -f 1 | grep -qw springweb; then
        echo -e "${GREEN}✓ Database 'springweb' exists${NC}"
    else
        echo -e "${YELLOW}⚠ Database 'springweb' not found${NC}"
        echo "  Create: psql postgres -c 'CREATE DATABASE springweb;'"
        ISSUES=$((ISSUES + 1))
    fi
    
    # Check microservicesdb database
    if psql -U postgres -lqt | cut -d \| -f 1 | grep -qw microservicesdb; then
        echo -e "${GREEN}✓ Database 'microservicesdb' exists${NC}"
    else
        echo -e "${YELLOW}⚠ Database 'microservicesdb' not found${NC}"
        echo "  Create: psql postgres -c 'CREATE DATABASE microservicesdb;'"
        ISSUES=$((ISSUES + 1))
    fi
fi

# Summary
echo ""
echo "========================================="
if [ $ISSUES -eq 0 ]; then
    echo -e "${GREEN}All prerequisites met! Ready to build and run.${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Build all: ./build-all.sh"
    echo "  2. Start all: ./start-all.sh (or start manually)"
else
    echo -e "${YELLOW}Found $ISSUES issue(s) to fix${NC}"
    echo "Please resolve the issues above and run this script again."
fi
echo "========================================="

exit $ISSUES
