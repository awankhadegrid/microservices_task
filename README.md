# Microservices Architecture Setup

This project implements a microservices architecture with Netflix Eureka Service Discovery and Spring Cloud Gateway.

## Architecture Components

1. **Eureka Server** (Port 8761) - Service Registry
2. **API Gateway** (Port 8080) - Routing Gateway
3. **Microservices Project** (Port 8081) - Business Service
4. **Springweb Service** (Port 8082) - Demand Management Service

## Prerequisites

- Java 17
- Maven 3.6+
- PostgreSQL 12+

## Database Setup

Create two PostgreSQL databases:

```sql
-- For microservices-project
CREATE DATABASE microservicesdb;

-- For springweb-service (already exists)
-- Database: springweb
```

## Starting the Services

**IMPORTANT: Start services in this order:**

### 1. Start Eureka Server (FIRST)

```bash
cd eureka-server
mvn clean install
mvn spring-boot:run
```

Access Eureka Dashboard: http://localhost:8761

### 2. Start API Gateway (SECOND)

```bash
cd api-gateway
mvn clean install
mvn spring-boot:run
```

### 3. Start Microservices Project (THIRD)

```bash
cd microservicesproject
mvn clean install
mvn spring-boot:run
```

### 4. Start Springweb Service (FOURTH)

```bash
cd springweb
mvn clean install
mvn spring-boot:run
```

## Testing the Architecture

### Test Service Discovery

1. Open Eureka Dashboard: http://localhost:8761
2. Verify all services are registered:
   - API-GATEWAY
   - MICROSERVICES-PROJECT
   - SPRINGWEB-SERVICE

### Test API Gateway Routing

**Access microservices-project through gateway:**
```bash
curl http://localhost:8080/microservicesproject/api/hello
curl http://localhost:8080/microservicesproject/api/info
```

**Access springweb-service through gateway:**
```bash
curl http://localhost:8080/springweb/getTest
curl http://localhost:8080/springweb/postTest
```

### Test Direct Service Access

**Microservices Project:**
```bash
curl http://localhost:8081/api/hello
curl http://localhost:8081/api/info
```

**Springweb Service:**
```bash
curl http://localhost:8082/getTest
```

### Test Inter-Service Communication

```bash
curl http://localhost:8080/microservicesproject/api/inter-service/call-springweb
```

This demonstrates microservices-project calling springweb-service using service discovery.

### Test Health Endpoints

```bash
# Eureka Server
curl http://localhost:8761/actuator/health

# API Gateway
curl http://localhost:8080/actuator/health
curl http://localhost:8080/actuator/gateway/routes

# Microservices Project
curl http://localhost:8081/actuator/health

# Springweb Service
curl http://localhost:8082/actuator/health
```

## Service Configuration

### Eureka Server
- **Port:** 8761
- **Dashboard:** http://localhost:8761
- **Config:** eureka-server/src/main/resources/application.properties

### API Gateway
- **Port:** 8080
- **Routes:**
  - `/microservicesproject/**` → microservices-project service
  - `/springweb/**` → springweb-service
- **Config:** api-gateway/src/main/resources/application.yml

### Microservices Project
- **Port:** 8081
- **Service Name:** microservices-project
- **Database:** microservicesdb
- **Config:** microservicesproject/src/main/resources/application.properties

### Springweb Service
- **Port:** 8082
- **Service Name:** springweb-service
- **Database:** springweb
- **Config:** springweb/src/main/resources/application.properties

## Key Features

✅ **Service Discovery** - All services register with Eureka automatically
✅ **Load Balancing** - Client-side load balancing using Spring Cloud LoadBalancer
✅ **API Gateway** - Centralized routing with path stripping
✅ **Health Monitoring** - Actuator endpoints for all services
✅ **Inter-Service Communication** - Services can call each other using service names
✅ **Database Independence** - Each service has its own database
✅ **Fallback Mechanism** - Circuit breaker with fallback endpoints

## Troubleshooting

**Services not registering with Eureka:**
- Ensure Eureka Server is running first
- Check eureka.client.service-url.defaultZone property
- Wait 30 seconds for registration to complete

**Gateway routing not working:**
- Verify services are UP in Eureka Dashboard
- Check service names match in application.yml
- Ensure all services are running

**Database connection errors:**
- Verify PostgreSQL is running
- Check database credentials in application.properties
- Ensure databases exist

## API Endpoints Summary

| Service | Direct URL | Gateway URL |
|---------|-----------|-------------|
| Microservices Project | http://localhost:8081/api/hello | http://localhost:8080/microservicesproject/api/hello |
| Microservices Project | http://localhost:8081/api/info | http://localhost:8080/microservicesproject/api/info |
| Springweb Service | http://localhost:8082/getTest | http://localhost:8080/springweb/getTest |
| Springweb Service | http://localhost:8082/postTest | http://localhost:8080/springweb/postTest |

## Next Steps

- Add more REST endpoints to each service
- Implement database entities and repositories
- Add authentication and authorization
- Configure distributed tracing
- Add centralized configuration with Spring Cloud Config
# microservices_task
