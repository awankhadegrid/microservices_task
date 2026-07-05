# Troubleshooting Guide

## Common Errors and Solutions

### 1. Maven Build Errors

#### Error: "Failed to execute goal... Could not resolve dependencies"
**Solution:**
```bash
# Clear Maven cache and rebuild
rm -rf ~/.m2/repository/org/springframework
mvn clean install -U
```

#### Error: "Source option 17 is no longer supported"
**Solution:**
Check your Java version:
```bash
java -version  # Should be Java 17 or higher
```

If wrong version, set JAVA_HOME:
```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 17)
```

### 2. Database Connection Errors

#### Error: "Connection to localhost:5432 refused"
**Solution:**
```bash
# Check if PostgreSQL is running
brew services list | grep postgresql

# Start PostgreSQL
brew services start postgresql

# Or use pg_ctl
pg_ctl -D /usr/local/var/postgres start
```

#### Error: "database 'microservicesdb' does not exist"
**Solution:**
```sql
-- Connect to PostgreSQL
psql postgres

-- Create database
CREATE DATABASE microservicesdb;

-- Verify
\l
```

#### Error: "password authentication failed for user"
**Solution:**
Update application.properties with correct credentials:
```properties
spring.datasource.username=YOUR_USERNAME
spring.datasource.password=YOUR_PASSWORD
```

### 3. Port Already in Use

#### Error: "Port 8080 was already in use"
**Solution:**
```bash
# Find process using the port
lsof -ti:8080

# Kill the process
lsof -ti:8080 | xargs kill -9

# Or change port in application.properties
server.port=9080
```

### 4. Eureka Registration Issues

#### Error: "Services not showing in Eureka Dashboard"
**Checklist:**
1. Eureka Server is running on port 8761
2. Wait 30-60 seconds for registration
3. Check eureka.client.service-url.defaultZone in application.properties
4. Verify network connectivity: `curl http://localhost:8761/eureka/apps`

**Debug:**
```bash
# Check Eureka health
curl http://localhost:8761/actuator/health

# Check registered services
curl http://localhost:8761/eureka/apps
```

### 5. Gateway Routing Issues

#### Error: "503 Service Unavailable" from Gateway
**Causes:**
- Target service not registered with Eureka
- Service is DOWN
- Service name mismatch

**Solution:**
```bash
# 1. Check Eureka Dashboard (http://localhost:8761)
# 2. Verify service names match in application.yml
# 3. Check service health
curl http://localhost:8081/actuator/health
curl http://localhost:8082/actuator/health
```

#### Error: "404 Not Found" from Gateway
**Causes:**
- Incorrect route configuration
- Path prefix not stripped correctly

**Solution:**
Check api-gateway/src/main/resources/application.yml:
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: springweb-service
          uri: lb://SPRINGWEB-SERVICE  # Service name must match Eureka registration
          predicates:
            - Path=/springweb/**
          filters:
            - StripPrefix=1  # Removes /springweb from path
```

### 6. Compilation Errors

#### Error: "package org.springframework.cloud does not exist"
**Solution:**
Ensure dependencyManagement is present in pom.xml:
```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-dependencies</artifactId>
            <version>2023.0.0</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>
```

Then run:
```bash
mvn clean install
```

### 7. Application Won't Start

#### Error: "Unable to start embedded Tomcat"
**Check:**
```bash
# 1. Port availability
lsof -ti:8081
lsof -ti:8082

# 2. Database connection
psql -h localhost -p 5432 -U postgres -d microservicesdb

# 3. Application logs
tail -f logs/*.log
```

### 8. Inter-Service Communication Fails

#### Error: "No instances available for SPRINGWEB-SERVICE"
**Solution:**
1. Verify service is registered: Check Eureka Dashboard
2. Wait for service discovery cache to refresh (30 seconds)
3. Check RestTemplate has @LoadBalanced annotation:
```java
@Bean
@LoadBalanced
public RestTemplate restTemplate() {
    return new RestTemplate();
}
```

## Verification Commands

### Check All Services Are Running
```bash
# Eureka Server
curl -s http://localhost:8761/actuator/health | jq '.'

# API Gateway
curl -s http://localhost:8080/actuator/health | jq '.'

# Microservices Project
curl -s http://localhost:8081/actuator/health | jq '.'

# Springweb Service
curl -s http://localhost:8082/actuator/health | jq '.'
```

### Check Service Registration
```bash
# List all registered services
curl -s http://localhost:8761/eureka/apps | grep -i "<app>"
```

### Check Gateway Routes
```bash
# List all routes
curl -s http://localhost:8080/actuator/gateway/routes | jq '.'
```

## Step-by-Step Debugging

### 1. Start Fresh
```bash
# Stop all services
./stop-all.sh

# Clear all build artifacts
cd eureka-server && mvn clean
cd ../api-gateway && mvn clean
cd ../microservicesproject && mvn clean
cd ../springweb && mvn clean
cd ..
```

### 2. Build Each Service
```bash
# Build in order
cd eureka-server && mvn clean install -DskipTests
cd ../api-gateway && mvn clean install -DskipTests
cd ../microservicesproject && mvn clean install -DskipTests
cd ../springweb && mvn clean install -DskipTests
cd ..
```

### 3. Start Services One by One
```bash
# Terminal 1: Eureka (wait for "Started EurekaServerApplication")
cd eureka-server && mvn spring-boot:run

# Terminal 2: Gateway (wait 10 seconds after Eureka starts)
cd api-gateway && mvn spring-boot:run

# Terminal 3: Microservices Project
cd microservicesproject && mvn spring-boot:run

# Terminal 4: Springweb
cd springweb && mvn spring-boot:run
```

### 4. Verify Each Step
After each service starts:
```bash
# Check health
curl http://localhost:PORT/actuator/health

# Check Eureka registration (after step 2+)
curl http://localhost:8761/eureka/apps
```

## Still Having Issues?

### Collect Diagnostic Information
```bash
# Java version
java -version

# Maven version
mvn -version

# PostgreSQL status
brew services list | grep postgresql

# Check all ports
lsof -ti:8761,8080,8081,8082

# Check logs
tail -100 eureka-server/target/*.log
tail -100 api-gateway/target/*.log
tail -100 microservicesproject/target/*.log
tail -100 springweb/target/*.log
```

### Enable Debug Logging
Add to application.properties:
```properties
logging.level.org.springframework.cloud=DEBUG
logging.level.com.netflix.eureka=DEBUG
logging.level.com.netflix.discovery=DEBUG
```

## Contact Points

If you're still stuck, share:
1. Error message from terminal
2. Service that's failing (Eureka/Gateway/Service)
3. Output from: `curl http://localhost:8761/eureka/apps`
4. Java version: `java -version`
5. PostgreSQL status: `brew services list`
