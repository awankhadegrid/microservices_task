#!/bin/bash

echo "========================================="
echo "Stopping All Microservices"
echo "========================================="

# Kill processes running on specific ports
echo "Stopping services..."

# Stop Eureka Server (8761)
lsof -ti:8761 | xargs kill -9 2>/dev/null && echo "✓ Stopped Eureka Server (8761)" || echo "✗ Eureka Server not running"

# Stop API Gateway (8080)
lsof -ti:8080 | xargs kill -9 2>/dev/null && echo "✓ Stopped API Gateway (8080)" || echo "✗ API Gateway not running"

# Stop Microservices Project (8081)
lsof -ti:8081 | xargs kill -9 2>/dev/null && echo "✓ Stopped Microservices Project (8081)" || echo "✗ Microservices Project not running"

# Stop Springweb Service (8082)
lsof -ti:8082 | xargs kill -9 2>/dev/null && echo "✓ Stopped Springweb Service (8082)" || echo "✗ Springweb Service not running"

echo ""
echo "All services stopped!"
