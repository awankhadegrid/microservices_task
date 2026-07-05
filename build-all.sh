#!/bin/bash

echo "========================================="
echo "Building All Microservices"
echo "========================================="

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

build_service() {
    local service_dir=$1
    local service_name=$2
    
    echo ""
    echo -e "${YELLOW}Building $service_name...${NC}"
    cd $service_dir
    
    if mvn clean install -DskipTests > ../logs/build-$service_name.log 2>&1; then
        echo -e "${GREEN}✓ $service_name built successfully${NC}"
        cd ..
        return 0
    else
        echo -e "${RED}✗ $service_name build failed${NC}"
        echo "Check logs/build-$service_name.log for details"
        cd ..
        return 1
    fi
}

# Create logs directory
mkdir -p logs

# Track failures
FAILED=0

# Build each service
build_service "eureka-server" "Eureka Server" || FAILED=$((FAILED + 1))
build_service "api-gateway" "API Gateway" || FAILED=$((FAILED + 1))
build_service "microservicesproject" "Microservices Project" || FAILED=$((FAILED + 1))
build_service "springweb" "Springweb Service" || FAILED=$((FAILED + 1))

echo ""
echo "========================================="
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}All services built successfully!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Make sure PostgreSQL is running"
    echo "2. Create database: CREATE DATABASE microservicesdb;"
    echo "3. Start services: ./start-all.sh"
    echo "   OR start manually in 4 terminals:"
    echo "      cd eureka-server && mvn spring-boot:run"
    echo "      cd api-gateway && mvn spring-boot:run"
    echo "      cd microservicesproject && mvn spring-boot:run"
    echo "      cd springweb && mvn spring-boot:run"
else
    echo -e "${RED}$FAILED service(s) failed to build${NC}"
    echo "Check the log files in logs/ directory"
    exit 1
fi
echo "========================================="
