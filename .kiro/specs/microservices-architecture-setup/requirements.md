# Requirements Document

## Introduction

This document defines the requirements for establishing a microservices architecture that connects two existing Spring Boot applications (microservicesproject and springweb) using Netflix Eureka Service Discovery and Spring Cloud Gateway for API routing. The architecture will enable service-to-service communication, centralized routing, and dynamic service registration while maintaining independent database configurations for each service.

## Glossary

- **Eureka_Server**: The Netflix Eureka service registry that maintains a list of all registered microservices and their locations
- **API_Gateway**: The Spring Cloud Gateway service that acts as a single entry point for all client requests and routes them to appropriate microservices
- **Microservices_Project_Service**: The existing Spring Boot 4.1.0 application (com.iep.microservicesproject) that will be configured as a Eureka client microservice
- **Springweb_Service**: The existing Spring Boot 3.5.3 application (com.spring.springweb) with Demand entity that will be configured as a Eureka client microservice
- **Service_Registry**: The centralized registry maintained by Eureka Server containing metadata of all registered services
- **Service_Discovery**: The mechanism by which services locate and communicate with each other using the Service Registry
- **Load_Balancer**: The component that distributes incoming requests across multiple instances of a service
- **Health_Check**: The periodic verification that a service instance is running and responsive

## Requirements

### Requirement 1: Eureka Server Setup

**User Story:** As a DevOps engineer, I want a centralized service registry, so that all microservices can register themselves and discover other services dynamically.

#### Acceptance Criteria

1. THE Eureka_Server SHALL run as a standalone Spring Boot application on port 8761
2. THE Eureka_Server SHALL maintain a Service_Registry of all registered microservice instances
3. WHEN a microservice sends a valid registration request, THE Eureka_Server SHALL confirm registration with HTTP status 204
4. WHEN a microservice sends an invalid registration request missing required fields, THE Eureka_Server SHALL reject the registration with HTTP status 400
5. WHEN a microservice attempts to register with a service name and instance ID that already exists, THE Eureka_Server SHALL update the existing registration instead of creating a duplicate
6. WHEN a registered service fails Health_Check 3 consecutive times, THE Eureka_Server SHALL deregister the service instance
7. WHEN accessing the dashboard at http://localhost:8761, THE Eureka_Server SHALL return HTTP status 200 with the dashboard page
8. WHEN querying the Service_Registry for a specific service name, THE Eureka_Server SHALL return all registered instances for that service name within 1 second

### Requirement 2: API Gateway Configuration

**User Story:** As a system architect, I want a single entry point for all client requests, so that routing logic is centralized and services are not directly exposed to clients.

#### Acceptance Criteria

1. THE API_Gateway SHALL run as a Spring Boot application on port 8080
2. THE API_Gateway SHALL register itself with the Eureka_Server as a client
3. WHEN a request is received for path /microservicesproject/**, THE API_Gateway SHALL route it to Microservices_Project_Service within 30 seconds
4. WHEN a request is received for path /springweb/**, THE API_Gateway SHALL route it to Springweb_Service within 30 seconds
5. WHEN a target service does not respond within 5 seconds, THE API_Gateway SHALL return HTTP status 504 with an error message indicating gateway timeout
6. WHEN a request path does not match any configured route, THE API_Gateway SHALL return HTTP status 404 with an error message indicating route not found
7. IF the Service_Registry is unavailable, THEN THE API_Gateway SHALL return HTTP status 503 with an error message indicating service discovery failure

### Requirement 3: Microservices Project Service Registration

**User Story:** As a developer, I want the microservicesproject application to register with Eureka, so that it can be discovered by other services and the API Gateway.

#### Acceptance Criteria

1. WHEN Microservices_Project_Service starts, THE Microservices_Project_Service SHALL complete registration with Eureka_Server within 30 seconds
2. THE Microservices_Project_Service SHALL use the value "microservices-project" for the eureka.instance.appname configuration property
3. THE Microservices_Project_Service SHALL run on port 8081
4. THE Microservices_Project_Service SHALL send heartbeat signals to Eureka_Server every 30 seconds
5. IF Microservices_Project_Service fails to register with Eureka_Server within 30 seconds, THEN THE Microservices_Project_Service SHALL log an error message and retry registration every 10 seconds for up to 3 minutes
6. THE Microservices_Project_Service SHALL include Spring Cloud Netflix Eureka Client dependency
7. WHEN accessing /actuator/health, THE Microservices_Project_Service SHALL return HTTP status 200 with JSON containing status UP if all health indicators pass
8. WHEN accessing /actuator/health and the database connection has failed, THE Microservices_Project_Service SHALL return HTTP status 503 with JSON containing status DOWN
9. THE Microservices_Project_Service SHALL define database connection failure as inability to execute a test query against the configured PostgreSQL database within 5 seconds

### Requirement 4: Springweb Service Registration

**User Story:** As a developer, I want the springweb application to register with Eureka, so that its Demand API can be accessed through the API Gateway and by other services.

#### Acceptance Criteria

1. WHEN Springweb_Service starts, THE Springweb_Service SHALL complete registration with Eureka_Server within 30 seconds
2. THE Springweb_Service SHALL use the value "springweb-service" for the eureka.instance.appname configuration property
3. THE Springweb_Service SHALL run on port 8082
4. THE Springweb_Service SHALL send heartbeat signals to Eureka_Server every 30 seconds
5. IF Springweb_Service fails to register with Eureka_Server within 30 seconds, THEN THE Springweb_Service SHALL log an error message and retry registration every 10 seconds for up to 3 minutes
6. THE Springweb_Service SHALL include Spring Cloud Netflix Eureka Client dependency
7. THE Springweb_Service SHALL maintain its existing PostgreSQL database configuration for the springweb database
8. THE Springweb_Service SHALL expose all existing Demand CRUD endpoints (/demands/*)
9. WHEN accessing /actuator/health, THE Springweb_Service SHALL return HTTP status 200 with JSON containing status UP if all health indicators pass
10. WHEN accessing /actuator/health and the database connection has failed, THE Springweb_Service SHALL return HTTP status 503 with JSON containing status DOWN
11. THE Springweb_Service SHALL define database connection failure as inability to execute a test query against the configured PostgreSQL database within 5 seconds

### Requirement 5: Inter-Service Communication

**User Story:** As a developer, I want services to communicate with each other using service names, so that I don't need to hardcode IP addresses or ports.

#### Acceptance Criteria

1. WHEN a service needs to call another service, THE calling service SHALL use the service name registered in Service_Registry as the spring.application.name property
2. WHEN a calling service uses a service name, THE calling service SHALL resolve the service name to a complete HTTP or HTTPS URL including protocol, host, and port using Service_Discovery
3. THE calling service SHALL include Spring Cloud LoadBalancer dependency for client-side load balancing
4. WHEN making inter-service HTTP calls, THE calling service SHALL use RestTemplate or WebClient configured with load balancing
5. WHEN a target service has 2 or more registered instances, THE Load_Balancer SHALL select one available instance for each request
6. IF the target service name is not registered in Service_Registry, THEN THE calling service SHALL receive an error indicating service name not found
7. IF all registered instances of the target service are unreachable, THEN THE calling service SHALL receive a connection error within 5 seconds

### Requirement 6: Database Configuration

**User Story:** As a database administrator, I want each service to manage its own database connection, so that services remain independent and can scale separately.

#### Acceptance Criteria

1. THE Microservices_Project_Service SHALL configure PostgreSQL connection with database name, username, and password that are distinct from Springweb_Service
2. THE Springweb_Service SHALL maintain its existing PostgreSQL connection to the springweb database
3. THE Eureka_Server SHALL NOT require database configuration
4. THE API_Gateway SHALL NOT require database configuration
5. WHEN a service with database configuration starts, THE service SHALL attempt to validate its database connection within 30 seconds
6. WHEN database connection validation succeeds, THE service SHALL register with Eureka_Server with health status UP
7. IF database connection validation fails, THEN THE service SHALL register with Eureka_Server with health status DOWN and log an error message
8. IF database configuration contains invalid connection parameters, THEN THE service SHALL fail to start and log an error message specifying the invalid parameter
9. THE database configuration SHALL be externalized in application.properties or application.yml files

### Requirement 7: Service Startup and Dependency Order

**User Story:** As a DevOps engineer, I want services to start in the correct order, so that dependent services can successfully register and discover each other.

#### Acceptance Criteria

1. WHEN Eureka_Server starts, THE Eureka_Server SHALL bind to port 8761 within 10 seconds
2. WHEN a client service starts and Eureka_Server is not reachable, THE client service SHALL retry registration every 10 seconds for up to 18 attempts
3. WHEN a client service successfully connects to Eureka_Server, THE client service SHALL log a message indicating successful registration
4. IF a client service fails to connect to Eureka_Server after 18 retry attempts, THEN THE client service SHALL log an error message and continue operating without service registration
5. WHILE Eureka_Server is not reachable, THE client service SHALL buffer registration requests locally
6. WHEN Eureka_Server becomes reachable after being unreachable, THE client service SHALL send buffered registration requests within 10 seconds

### Requirement 8: Configuration Management

**User Story:** As a developer, I want centralized configuration for service discovery and routing, so that I can easily modify settings without changing code.

#### Acceptance Criteria

1. THE Eureka_Server SHALL read configuration from application.properties file located in src/main/resources including server.port and eureka.client.register-with-eureka properties
2. THE API_Gateway SHALL read configuration from application.yml file located in src/main/resources including spring.cloud.gateway.routes and eureka.client.service-url.defaultZone properties
3. THE Microservices_Project_Service SHALL read configuration from application.properties file located in src/main/resources including eureka.client.service-url.defaultZone and spring.datasource properties
4. THE Springweb_Service SHALL read configuration from application.properties file located in src/main/resources including eureka.client.service-url.defaultZone and spring.datasource properties
5. IF a required configuration file is missing, THEN THE service SHALL fail to start and log an error message indicating the missing file path
6. IF a required configuration property is missing from the configuration file, THEN THE service SHALL fail to start and log an error message indicating the missing property name
7. IF a configuration property contains an invalid value, THEN THE service SHALL fail to start and log an error message indicating the property name and invalid value
8. THE Eureka_Server SHALL use Spring Boot version 3.0.0 or higher
9. THE API_Gateway SHALL use Spring Boot version 3.0.0 or higher and Spring Cloud version 2022.0.0 or higher
10. THE Microservices_Project_Service SHALL use Spring Cloud version 2022.0.0 or higher
11. THE Springweb_Service SHALL use Spring Cloud version 2022.0.0 or higher
12. WHEN a configuration property value is changed in a configuration file, THE change SHALL take effect only after the service is restarted

### Requirement 9: Monitoring and Health Checks

**User Story:** As a DevOps engineer, I want to monitor the health of all services, so that I can detect and respond to failures quickly.

#### Acceptance Criteria

1. THE Eureka_Server SHALL display all registered services and their status in the web dashboard
2. THE API_Gateway SHALL expose actuator endpoints at /actuator/health and /actuator/gateway/routes
3. THE Microservices_Project_Service SHALL expose Spring Boot Actuator endpoint at /actuator/health
4. THE Springweb_Service SHALL expose Spring Boot Actuator endpoint at /actuator/health
5. WHEN accessing /actuator/health on any service and all health indicators pass, THE service SHALL return HTTP status 200 with JSON containing status UP within 5 seconds
6. WHEN accessing /actuator/health on any service and one or more health indicators fail, THE service SHALL return HTTP status 503 with JSON containing status DOWN within 5 seconds
7. WHEN a registered service fails to send a heartbeat for 90 seconds, THE Eureka_Server SHALL mark the service instance as DOWN in the dashboard
8. WHEN accessing the Eureka dashboard and zero services are registered, THE Eureka_Server SHALL display an empty service list
9. THE Eureka dashboard SHALL show instance count, status, and last heartbeat timestamp in ISO 8601 format for each registered service

### Requirement 10: API Gateway Route Configuration

**User Story:** As a developer, I want to access microservices through consistent URL patterns, so that clients have a uniform interface regardless of service locations.

#### Acceptance Criteria

1. THE API_Gateway SHALL strip the first path segment after the port from incoming request URLs before forwarding to target services
2. WHEN a request is made to http://localhost:8080/springweb/demands, THE API_Gateway SHALL forward to http://SPRINGWEB-SERVICE/demands within 5 seconds
3. WHEN a request is made to http://localhost:8080/microservicesproject/**, THE API_Gateway SHALL forward to http://MICROSERVICES-PROJECT/** within 5 seconds, where ** represents zero or more path segments
4. THE API_Gateway SHALL preserve request methods (GET, POST, PUT, DELETE, PATCH, HEAD, OPTIONS) when forwarding
5. THE API_Gateway SHALL preserve all request headers and body content when forwarding requests up to 10 MB in size
6. THE API_Gateway SHALL preserve HTTP status codes from target service responses when returning to clients
7. IF a target service does not respond within 5 seconds, THEN THE API_Gateway SHALL return HTTP status 504 with an error message indicating gateway timeout
8. IF a target service is unreachable, THEN THE API_Gateway SHALL return HTTP status 502 with an error message indicating service unavailability
9. IF a request path does not match any configured route, THEN THE API_Gateway SHALL return HTTP status 404 with an error message indicating route not found

