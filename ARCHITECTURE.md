# Microservices Architecture Overview

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                            CLIENT                                    │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             │ HTTP Requests
                             ▼
                    ┌─────────────────┐
                    │   API Gateway   │
                    │   Port: 8080    │
                    │   Routes:       │
                    │   /microservices│
                    │   project/**    │
                    │   /springweb/** │
                    └────────┬────────┘
                             │
                             │ Service Discovery
                             ▼
                    ┌─────────────────┐
                    │  Eureka Server  │
                    │   Port: 8761    │
                    │  (Service       │
                    │   Registry)     │
                    └────────┬────────┘
                             │
                             │ Register & Discover
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│ Microservices │   │   Springweb   │   │  API Gateway  │
│    Project    │   │    Service    │   │   (Client)    │
│  Port: 8081   │   │  Port: 8082   │   │               │
│               │   │               │   │               │
│  Business     │◄──│  Demand CRUD  │   │               │
│  Logic        │   │  APIs         │   │               │
└───────┬───────┘   └───────┬───────┘   └───────────────┘
        │                   │
        │                   │
        ▼                   ▼
┌───────────────┐   ┌───────────────┐
│  PostgreSQL   │   │  PostgreSQL   │
│ microservices │   │   springweb   │
│      db       │   │      db       │
└───────────────┘   └───────────────┘
```

## Component Details

### 1. Eureka Server (Service Registry)
- **Port:** 8761
- **Purpose:** Maintains registry of all microservices
- **Technology:** Netflix Eureka Server
- **Features:**
  - Service registration
  - Service discovery
  - Health checking
  - Dashboard UI at http://localhost:8761

### 2. API Gateway
- **Port:** 8080
- **Purpose:** Single entry point for all client requests
- **Technology:** Spring Cloud Gateway
- **Features:**
  - Dynamic routing based on service registry
  - Load balancing across service instances
  - Path-based routing with prefix stripping
  - Circuit breaker with fallback
  - Request/Response filtering
  
**Route Configuration:**
```yaml
/microservicesproject/** → MICROSERVICES-PROJECT service
/springweb/**          → SPRINGWEB-SERVICE service
```

### 3. Microservices Project Service
- **Port:** 8081
- **Service Name:** microservices-project
- **Database:** microservicesdb (PostgreSQL)
- **Purpose:** Business logic service
- **Technology:** Spring Boot 4.1.0
- **Features:**
  - Registers with Eureka
  - Exposes REST APIs
  - Inter-service communication capability
  - Health monitoring

**Endpoints:**
- `GET /api/hello` - Hello endpoint
- `GET /api/info` - Service information
- `GET /api/inter-service/call-springweb` - Calls springweb service
- `GET /actuator/health` - Health check

### 4. Springweb Service
- **Port:** 8082
- **Service Name:** springweb-service
- **Database:** springweb (PostgreSQL)
- **Purpose:** Demand management service
- **Technology:** Spring Boot 3.5.3
- **Features:**
  - Registers with Eureka
  - Exposes Demand CRUD APIs
  - Database integration with JPA
  - Health monitoring

**Endpoints:**
- `GET /getTest` - Test endpoint
- `POST /postTest` - Post test endpoint
- `PUT /patchTest` - Update endpoint
- `GET /getPagination` - Pagination endpoint
- `GET /actuator/health` - Health check

## Communication Flow

### 1. Client to Service (via Gateway)
```
Client → API Gateway → Service Discovery → Target Service → Response
```

Example:
```bash
curl http://localhost:8080/springweb/getTest
```

Flow:
1. Request hits API Gateway (port 8080)
2. Gateway strips `/springweb` prefix
3. Gateway queries Eureka for SPRINGWEB-SERVICE location
4. Gateway forwards request to http://springweb-service/getTest
5. Load balancer selects an instance (if multiple)
6. Response returned through gateway to client

### 2. Inter-Service Communication
```
Service A → Service Discovery → Service B → Response
```

Example:
```bash
curl http://localhost:8080/microservicesproject/api/inter-service/call-springweb
```

Flow:
1. Microservices Project uses RestTemplate with @LoadBalanced
2. Calls `http://SPRINGWEB-SERVICE/getTest`
3. Service discovery resolves SPRINGWEB-SERVICE to actual IP:PORT
4. Request sent to Springweb Service
5. Response returned to Microservices Project
6. Aggregated response sent to client

## Service Discovery Process

### Registration
```
1. Service starts up
2. Service reads eureka.client.service-url.defaultZone
3. Service sends registration request to Eureka Server
4. Eureka Server adds service to registry
5. Service sends heartbeat every 30 seconds
```

### Discovery
```
1. Client/Gateway needs to call a service
2. Client queries Eureka with service name
3. Eureka returns list of available instances
4. Load balancer selects an instance
5. Request sent to selected instance
```

### Health Monitoring
```
1. Eureka Server expects heartbeat every 30 seconds
2. If no heartbeat received for 90 seconds:
   - Service marked as DOWN
   - Service removed from available instances
3. When service recovers:
   - Sends heartbeat
   - Marked as UP
   - Added back to available instances
```

## Configuration Summary

| Service | Spring Boot | Spring Cloud | Port | Database |
|---------|-------------|--------------|------|----------|
| Eureka Server | 3.2.0 | 2023.0.0 | 8761 | None |
| API Gateway | 3.2.0 | 2023.0.0 | 8080 | None |
| Microservices Project | 4.1.0 | 2023.0.0 | 8081 | microservicesdb |
| Springweb Service | 3.5.3 | 2023.0.0 | 8082 | springweb |

## Key Features Implemented

✅ **Service Registry** - Centralized service discovery with Eureka
✅ **API Gateway** - Single entry point with intelligent routing
✅ **Load Balancing** - Client-side load balancing with Spring Cloud LoadBalancer
✅ **Health Monitoring** - Actuator endpoints on all services
✅ **Circuit Breaker** - Fallback mechanism for unavailable services
✅ **Path Rewriting** - Automatic path prefix stripping
✅ **Database Per Service** - Each service manages its own database
✅ **Inter-Service Communication** - Services can call each other by name
✅ **Dynamic Routing** - Routes automatically update when services register/deregister

## Scalability

This architecture supports horizontal scaling:

```
# Start additional instances of springweb-service
mvn spring-boot:run -Dserver.port=8083
mvn spring-boot:run -Dserver.port=8084

# Load balancer automatically distributes requests across all instances
```

All instances automatically register with Eureka, and the load balancer distributes requests.

## Fault Tolerance

- **Service Failure:** If a service instance fails, Eureka marks it as DOWN and removes it from routing
- **Gateway Failure:** Clients can fall back to direct service access (not recommended in production)
- **Eureka Failure:** Services continue running but cannot discover new instances
- **Database Failure:** Service reports DOWN status, gateway returns 503

## Security Considerations (Future Enhancements)

- Add Spring Security for authentication
- Implement JWT tokens for inter-service auth
- Configure HTTPS/TLS for all communications
- Add rate limiting at gateway level
- Implement API key validation
- Configure CORS policies
