package com.example.SchoolLibrarySoftware.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import javax.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Configuration
public class CloudinaryConfig {

    private static final Logger log = LoggerFactory.getLogger(CloudinaryConfig.class);

    @Value("${cloudinary.cloud-name:}")
    private String cloudName;
    @Value("${cloudinary.api-key:}")
    private String apiKey;
    @Value("${cloudinary.api-secret:}")
    private String apiSecret;

    @Bean
    public Cloudinary cloudinary() {
        return new Cloudinary(ObjectUtils.asMap(
            "cloud_name", cloudName,
            "api_key", apiKey,
            "api_secret", apiSecret
        ));
    }

    @PostConstruct
    public void logConfig() {
        if (cloudName == null || cloudName.trim().isEmpty()) {
            log.warn("Cloudinary cloud_name not configured. Image upload will be skipped.");
        } else {
            log.info("Cloudinary configured with cloud_name='{}' api_key_present={} secret_present={}", cloudName, apiKey != null && !apiKey.isEmpty(), apiSecret != null && !apiSecret.isEmpty());
        }
    }
}