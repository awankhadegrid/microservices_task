#!/bin/bash

echo "========================================="
echo "Testing Microservices Architecture"
echo "========================================="

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

test_endpoint() {
    local url=$1
    local description=$2
    
    echo ""
    echo "Testing: $description"
    echo "URL: $url"
    
    response=$(curl -s -o /dev/null -w "%{http_code}" $url)
    
    if [ $response -eq 200 ]; then
        echo -e "${GREEN}✓ SUCCESS${NC} (HTTP $response)"
        curl -s $url | jq '.' 2>/dev/null || curl -s $url
    else
        echo -e "${RED}✗ FAILED${NC} (HTTP $response)"
    fi
}

echo ""
echo "1. CHECKING EUREKA DASHBOARD"
echo "========================================="
test_endpoint "http://localhost:8761/actuator/health" "Eureka Server Health"

echo ""
echo ""
echo "2. CHECKING API GATEWAY"
echo "========================================="
test_endpoint "http://localhost:8080/actuator/health" "API Gateway Health"

echo ""
echo ""
echo "3. CHECKING MICROSERVICES PROJECT"
echo "========================================="
test_endpoint "http://localhost:8081/actuator/health" "Microservices Project Health"
test_endpoint "http://localhost:8081/api/hello" "Microservices Project API (Direct)"
test_endpoint "http://localhost:8080/microservicesproject/api/hello" "Microservices Project API (via Gateway)"

echo ""
echo ""
echo "4. CHECKING SPRINGWEB SERVICE"
echo "========================================="
test_endpoint "http://localhost:8082/actuator/health" "Springweb Service Health"
test_endpoint "http://localhost:8082/getTest" "Springweb Service API (Direct)"
test_endpoint "http://localhost:8080/springweb/getTest" "Springweb Service API (via Gateway)"

echo ""
echo ""
echo "5. CHECKING INTER-SERVICE COMMUNICATION"
echo "========================================="
test_endpoint "http://localhost:8080/microservicesproject/api/inter-service/call-springweb" "Inter-Service Call"

echo ""
echo ""
echo "6. CHECKING SERVICE REGISTRY"
echo "========================================="
echo "Open http://localhost:8761 in your browser to see all registered services"
echo ""
echo "Expected services:"
echo "  - API-GATEWAY"
echo "  - MICROSERVICES-PROJECT"
echo "  - SPRINGWEB-SERVICE"

echo ""
echo "========================================="
echo "Testing Complete!"
echo "========================================="
