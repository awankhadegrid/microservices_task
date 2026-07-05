# Quick Start Guide

## Step 1: Database Setup

Create the database for microservices-project:

```sql
CREATE DATABASE microservicesdb;
```

The springweb database already exists with your current configuration.

## Step 2: Build All Services

Open 4 separate terminal windows and run these commands:

### Terminal 1 - Eureka Server
```bash
cd /Users/awankhade/Desktop/microservices/eureka-server
mvn clean install
mvn spring-boot:run
```

Wait until you see: "Started EurekaServerApplication"

### Terminal 2 - API Gateway
```bash
cd /Users/awankhade/Desktop/microservices/api-gateway
mvn clean install
mvn spring-boot:run
```

Wait until you see: "Started ApiGatewayApplication"

### Terminal 3 - Microservices Project
```bash
cd /Users/awankhade/Desktop/microservices/microservicesproject
mvn clean install
mvn spring-boot:run
```

Wait until you see: "Started MicroservicesprojectApplication"

### Terminal 4 - Springweb Service
```bash
cd /Users/awankhade/Desktop/microservices/springweb
mvn clean install
mvn spring-boot:run
```

Wait until you see: "Started SpringwebApplication"

## Step 3: Verify Everything is Running

Open in your browser:
- **Eureka Dashboard:** http://localhost:8761

You should see 3 services registered:
1. API-GATEWAY
2. MICROSERVICES-PROJECT
3. SPRINGWEB-SERVICE

## Step 4: Test the Services

### Test through API Gateway:

```bash
# Test microservices-project
curl http://localhost:8080/microservicesproject/api/hello

# Test springweb-service
curl http://localhost:8080/springweb/getTest

# Test inter-service communication
curl http://localhost:8080/microservicesproject/api/inter-service/call-springweb
```

### Test direct access:

```bash
# Microservices Project
curl http://localhost:8081/api/hello

# Springweb Service
curl http://localhost:8082/getTest
```

## Troubleshooting

**If services fail to start:**
1. Check PostgreSQL is running
2. Verify database credentials in application.properties
3. Ensure ports 8080, 8081, 8082, 8761 are not in use
4. Wait 30 seconds after starting each service

**If services don't appear in Eureka:**
- Wait up to 30 seconds for registration
- Check the console logs for errors
- Verify eureka.client.service-url.defaultZone is http://localhost:8761/eureka/

## What You've Built

✅ **Eureka Server** - Service registry running on port 8761
✅ **API Gateway** - Routes requests to services on port 8080
✅ **Microservices Project** - Business service on port 8081
✅ **Springweb Service** - Demand management on port 8082
✅ **Service Discovery** - Services automatically register and discover each other
✅ **Load Balancing** - Built-in client-side load balancing
✅ **Health Monitoring** - All services expose /actuator/health endpoints
✅ **Inter-Service Communication** - Services can call each other by name

## Next Steps

1. Add more REST endpoints to your services
2. Create entities and repositories for database operations
3. Test the Demand CRUD operations through the gateway
4. Add more business logic to microservices-project
5. Implement authentication and authorization
