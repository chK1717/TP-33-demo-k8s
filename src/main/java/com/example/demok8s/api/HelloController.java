package com.example.demok8s.api;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@RestController
public class HelloController {

    @Value("${APP_MESSAGE:Hello from Spring Boot on Kubernetes}")
    private String appMessage;

    @Value("${server.port:8080}")
    private String serverPort;

    @GetMapping("/api/hello")
    public Map<String, Object> hello() {
        Map<String, Object> response = new HashMap<>();
        response.put("message", appMessage);
        response.put("status", "OK");
        response.put("timestamp", LocalDateTime.now().toString());
        response.put("port", serverPort);
        response.put("podName", System.getenv().getOrDefault("HOSTNAME", "unknown"));
        return response;
    }

    @GetMapping("/api/info")
    public Map<String, String> info() {
        Map<String, String> info = new HashMap<>();
        info.put("application", "demo-k8s");
        info.put("version", "1.0.0");
        info.put("environment", System.getenv().getOrDefault("ENVIRONMENT", "development"));
        return info;
    }
}