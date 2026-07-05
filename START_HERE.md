# 🚀 START HERE - Microservices Setup

## Fixed Issues ✅

I've corrected the following errors in your project:

1. ✅ **Fixed Spring Boot version** - Changed from 4.1.0 to 3.2.0 (valid version)
2. ✅ **Fixed Spring Boot version** - Changed springweb from 3.5.3 to 3.2.0
3. ✅ **Fixed dependencies** - Corrected test dependencies in microservicesproject
4. ✅ **Created all microservices** - Eureka Server, API Gateway, and configured both services

## Quick Start (3 Steps)

### Step 1: Check Prerequisites
```bash
cd /Users/awankhade/Desktop/microservices
chmod +x *.sh
./check-prerequisites.sh
```

This will verify:
- ✓ Java 17+ is installed
- ✓ Maven is installed
- ✓ PostgreSQL is running
- ✓ Required ports are free (8761, 8080, 8081, 8082)
- ✓ Databases exist

**If any issues found, fix them first!**

### Step 2: Build All Services
```bash
./build-all.sh
```

This compiles all 4 services:
- Eureka Server
- API Gateway
- Microservices Project
- Springweb Service

### Step 3: Start Services

**Option A: Manual (Recommended for first time)**

Open 4 terminal windows and run each command:

```bash
# Terminal 1 - Eureka Server
cd /Users/awankhade/Desktop/microservices/eureka-server
mvn spring-boot:run

# Wait until you see: "Started EurekaServerApplication"
```

```bash
# Terminal 2 - API Gateway (after Eureka starts)
cd /Users/awankhade/Desktop/microservices/api-gateway
mvn spring-boot:run

# Wait until you see: "Started ApiGatewayApplication"
```

```bash
# Terminal 3 - Microservices Project
cd /Users/awankhade/Desktop/microservices/microservicesproject
mvn spring-boot:run

# Wait until you see: "Started MicroservicesprojectApplication"
```

```bash
# Terminal 4 - Springweb Service
cd /Users/awankhade/Desktop/microservices/springweb
mvn spring-boot:run

# Wait until you see: "Started SpringwebApplication"
```

**Option B: Automatic (use after everything works once)**
```bash
./start-all.sh
```

## Verify Everything Works

### 1. Open Eureka Dashboard
```
http://localhost:8761
```

You should see 3 registered services:
- API-GATEWAY
- MICROSERVICES-PROJECT
- SPRINGWEB-SERVICE

### 2. Test Health Endpoints
```bash
curl http://localhost:8761/actuator/health  # Eureka
curl http://localhost:8080/actuator/health  # Gateway
curl http://localhost:8081/actuator/health  # Microservices Project
curl http://localhost:8082/actuator/health  # Springweb Service
```

All should return: `{"status":"UP"}`

### 3. Test Through Gateway
```bash
# Test microservices-project
curl http://localhost:8080/microservicesproject/api/hello

# Test springweb-service
curl http://localhost:8080/springweb/getTest
```

### 4. Run Full Test Suite
```bash
./test-services.sh
```

## If You Get Errors

### Common Error 1: Port Already in Use
```bash
# Find and kill processes on ports
lsof -ti:8761 | xargs kill -9  # Eureka
lsof -ti:8080 | xargs kill -9  # Gateway
lsof -ti:8081 | xargs kill -9  # Microservices Project
lsof -ti:8082 | xargs kill -9  # Springweb
```

Or use:
```bash
./stop-all.sh
```

### Common Error 2: Database Not Found
```bash
# Connect to PostgreSQL
psql postgres

# Create databases
CREATE DATABASE microservicesdb;
CREATE DATABASE springweb;  # If not exists

# Verify
\l

# Exit
\q
```

### Common Error 3: Build Fails
```bash
# Clear Maven cache
rm -rf ~/.m2/repository/org/springframework

# Rebuild
cd eureka-server && mvn clean install -U
cd ../api-gateway && mvn clean install -U
cd ../microservicesproject && mvn clean install -U
cd ../springweb && mvn clean install -U
```

### Common Error 4: Services Not Registering with Eureka
- Wait 30-60 seconds after starting services
- Check Eureka is running on port 8761
- Verify `eureka.client.service-url.defaultZone=http://localhost:8761/eureka/`

## What You Have Now

✅ **Eureka Server** (Port 8761) - Service registry with dashboard
✅ **API Gateway** (Port 8080) - Single entry point with routing
✅ **Microservices Project** (Port 8081) - Business service with database
✅ **Springweb Service** (Port 8082) - Demand management with database
✅ **Service Discovery** - Auto registration and discovery
✅ **Load Balancing** - Built-in client-side load balancing
✅ **Health Monitoring** - All services have health endpoints
✅ **Inter-Service Communication** - Services call each other by name

## Useful Files

- `QUICKSTART.md` - Detailed startup guide
- `README.md` - Complete documentation
- `ARCHITECTURE.md` - Architecture diagrams and explanation
- `TROUBLESHOOTING.md` - Solutions for common issues
- `check-prerequisites.sh` - Verify system requirements
- `build-all.sh` - Build all services
- `start-all.sh` - Start all services (after manual test)
- `stop-all.sh` - Stop all services
- `test-services.sh` - Test all endpoints

## API Endpoints Reference

### Through API Gateway (Port 8080)
```bash
# Microservices Project
GET http://localhost:8080/microservicesproject/api/hello
GET http://localhost:8080/microservicesproject/api/info
GET http://localhost:8080/microservicesproject/api/inter-service/call-springweb

# Springweb Service
GET http://localhost:8080/springweb/getTest
POST http://localhost:8080/springweb/postTest
PUT http://localhost:8080/springweb/patchTest
GET http://localhost:8080/springweb/getPagination
```

### Direct Access (for debugging)
```bash
# Microservices Project (Port 8081)
GET http://localhost:8081/api/hello
GET http://localhost:8081/api/info

# Springweb Service (Port 8082)
GET http://localhost:8082/getTest
POST http://localhost:8082/postTest
```

## Need Help?

1. Check `TROUBLESHOOTING.md` for detailed solutions
2. Run `./check-prerequisites.sh` to diagnose issues
3. Check logs in `logs/` directory
4. Enable debug logging (see TROUBLESHOOTING.md)

## Share Your Terminal Error

If you're still getting errors, please share:
1. Which service is failing? (Eureka/Gateway/Microservices/Springweb)
2. The exact error message from terminal
3. Output of: `./check-prerequisites.sh`
4. Output of: `java -version` and `mvn -version`
