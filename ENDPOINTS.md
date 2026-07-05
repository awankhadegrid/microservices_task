# API Endpoints Reference

## Service URLs

- **Eureka Dashboard:** http://localhost:8761
- **API Gateway:** http://localhost:8080
- **Microservices Project:** http://localhost:8081
- **Springweb Service:** http://localhost:8082

## Microservices Project Endpoints

### Through Gateway (Port 8080)
```bash
# Hello endpoint
curl http://localhost:8080/microservicesproject/api/hello

# Info endpoint
curl http://localhost:8080/microservicesproject/api/info

# Inter-service communication test
curl http://localhost:8080/microservicesproject/api/inter-service/call-springweb

# Health check
curl http://localhost:8080/microservicesproject/actuator/health
```

### Direct Access (Port 8081)
```bash
curl http://localhost:8081/api/hello
curl http://localhost:8081/api/info
curl http://localhost:8081/actuator/health
```

## Springweb Service Endpoints

### Through Gateway (Port 8080)
```bash
# Get test data
curl http://localhost:8080/springweb/api/test/getTest

# Post test data
curl -X POST http://localhost:8080/springweb/api/test/postTest \
  -H "Content-Type: application/json" \
  -d '{"demandName":"Test Demand","quantity":10}'

# Update test data
curl -X PUT http://localhost:8080/springweb/api/test/patchTest \
  -H "Content-Type: application/json" \
  -d '{"demandName":"Updated Demand","quantity":20}'

# Get paginated data
curl "http://localhost:8080/springweb/api/test/getPagination?page=0&size=5"

# Health check
curl http://localhost:8080/springweb/actuator/health
```

### Direct Access (Port 8082)
```bash
curl http://localhost:8082/api/test/getTest
curl -X POST http://localhost:8082/api/test/postTest \
  -H "Content-Type: application/json" \
  -d '{"demandName":"Test Demand","quantity":10}'
curl http://localhost:8082/actuator/health
```

## Gateway Endpoints

```bash
# Gateway health
curl http://localhost:8080/actuator/health

# List all routes
curl http://localhost:8080/actuator/gateway/routes | jq '.'
```

## Eureka Endpoints

```bash
# Eureka health
curl http://localhost:8761/actuator/health

# List all registered apps (XML)
curl http://localhost:8761/eureka/apps

# List all registered apps (JSON)
curl -H "Accept: application/json" http://localhost:8761/eureka/apps
```

## Testing Workflow

### 1. Verify All Services Are Running
```bash
curl http://localhost:8761/actuator/health  # Eureka
curl http://localhost:8080/actuator/health  # Gateway
curl http://localhost:8081/actuator/health  # Microservices Project
curl http://localhost:8082/actuator/health  # Springweb
```

### 2. Check Service Registration
Open: http://localhost:8761

Should see:
- API-GATEWAY
- MICROSERVICES-PROJECT
- SPRINGWEB-SERVICE

### 3. Test Gateway Routing
```bash
# Test microservices-project through gateway
curl http://localhost:8080/microservicesproject/api/hello

# Test springweb through gateway
curl http://localhost:8080/springweb/api/test/getTest
```

### 4. Test Inter-Service Communication
```bash
# Microservices-project calls springweb-service
curl http://localhost:8080/microservicesproject/api/inter-service/call-springweb
```

## Common Issues

### 503 Service Unavailable
**Cause:** Service not registered with Eureka
**Solution:**
1. Check Eureka dashboard (http://localhost:8761)
2. Restart the service
3. Wait 30 seconds for registration

### 404 Not Found
**Cause:** Incorrect path
**Solution:** 
- Microservices Project: Use `/api/*` paths
- Springweb: Use `/api/test/*` paths

### Connection Refused
**Cause:** Service not running
**Solution:** Start the service

## Notes

- **Path Stripping:** Gateway removes the first path segment
  - Request: `/springweb/api/test/getTest`
  - Forwarded to service: `/api/test/getTest`

- **Service Names:** Use uppercase in gateway routes (lb://SPRINGWEB-SERVICE)

- **Registration Time:** Services take 30-60 seconds to register with Eureka

- **Load Balancing:** Automatically enabled when multiple instances exist
