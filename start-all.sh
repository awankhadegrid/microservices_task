#!/bin/bash

echo "========================================="
echo "Starting Microservices Architecture"
echo "========================================="

# Function to check if a service is running
check_service() {
    local port=$1
    local service_name=$2
    echo "Checking if $service_name is ready on port $port..."
    
    for i in {1..30}; do
        if curl -s http://localhost:$port/actuator/health > /dev/null 2>&1; then
            echo "✓ $service_name is UP"
            return 0
        fi
        sleep 2
    done
    
    echo "✗ $service_name failed to start"
    return 1
}

# Start Eureka Server
echo ""
echo "1. Starting Eureka Server (Port 8761)..."
cd eureka-server
mvn spring-boot:run > ../logs/eureka-server.log 2>&1 &
EUREKA_PID=$!
cd ..
sleep 10
check_service 8761 "Eureka Server"

# Start API Gateway
echo ""
echo "2. Starting API Gateway (Port 8080)..."
cd api-gateway
mvn spring-boot:run > ../logs/api-gateway.log 2>&1 &
GATEWAY_PID=$!
cd ..
sleep 10
check_service 8080 "API Gateway"

# Start Microservices Project
echo ""
echo "3. Starting Microservices Project (Port 8081)..."
cd microservicesproject
mvn spring-boot:run > ../logs/microservices-project.log 2>&1 &
PROJECT_PID=$!
cd ..
sleep 10
check_service 8081 "Microservices Project"

# Start Springweb Service
echo ""
echo "4. Starting Springweb Service (Port 8082)..."
cd springweb
mvn spring-boot:run > ../logs/springweb-service.log 2>&1 &
SPRINGWEB_PID=$!
cd ..
sleep 10
check_service 8082 "Springweb Service"

echo ""
echo "========================================="
echo "All services started successfully!"
echo "========================================="
echo ""
echo "Process IDs:"
echo "  Eureka Server: $EUREKA_PID"
echo "  API Gateway: $GATEWAY_PID"
echo "  Microservices Project: $PROJECT_PID"
echo "  Springweb Service: $SPRINGWEB_PID"
echo ""
echo "Access Points:"
echo "  Eureka Dashboard: http://localhost:8761"
echo "  API Gateway: http://localhost:8080"
echo "  Microservices Project: http://localhost:8081"
echo "  Springweb Service: http://localhost:8082"
echo ""
echo "To stop all services, run: ./stop-all.sh"
