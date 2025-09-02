package com.example.SchoolLibrarySoftware.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.convert.converter.Converter;
import org.springframework.format.FormatterRegistry;
import org.springframework.web.filter.HiddenHttpMethodFilter;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Web configuration for custom type converters
 */
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addFormatters(FormatterRegistry registry) {
        // Add custom converters
        registry.addConverter(new StringToBooleanConverter());
        registry.addConverter(new IntegerToBooleanConverter());
    }
    
    // Add support for PUT, DELETE methods
    @Bean
    public HiddenHttpMethodFilter hiddenHttpMethodFilter() {
        return new HiddenHttpMethodFilter();
    }
    
    // Enable CORS for all endpoints
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                .allowedOrigins("*")
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                .allowedHeaders("*");
    }
    
    /**
     * Converter to handle Integer to Boolean conversion
     * This fixes the "Cannot convert [1] of type [class java.lang.Integer] to [class java.lang.Boolean]" error
     */
    private static class IntegerToBooleanConverter implements Converter<Integer, Boolean> {
        @Override
        public Boolean convert(Integer source) {
            return source != null && source == 1;
        }
    }
    
    /**
     * Converter to handle String to Boolean conversion for various string representations
     */
    private static class StringToBooleanConverter implements Converter<String, Boolean> {
        @Override
        public Boolean convert(String source) {
            return source != null && (
                source.equalsIgnoreCase("true") || 
                source.equals("1") || 
                source.equalsIgnoreCase("yes") || 
                source.equalsIgnoreCase("on")
            );
        }
    }
}