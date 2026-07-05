package com.iep.microservicesproject.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/inter-service")
public class InterServiceController {

    @Autowired
    private RestTemplate restTemplate;

    @GetMapping("/call-springweb")
    public Map<String, Object> callSpringwebService() {
        Map<String, Object> response = new HashMap<>();
        
        try {
            // Call springweb-service using service name
            String url = "http://SPRINGWEB-SERVICE/getTest";
            Object springwebResponse = restTemplate.getForObject(url, Object.class);
            
            response.put("success", true);
            response.put("message", "Successfully called springweb-service");
            response.put("springwebResponse", springwebResponse);
        } catch (Exception e) {
            response.put("success", false);
            response.put("error", e.getMessage());
        }
        
        return response;
    }
}
