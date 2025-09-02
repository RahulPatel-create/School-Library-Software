package com.example.SchoolLibrarySoftware.config;

import javax.annotation.PostConstruct;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Configuration;
import org.springframework.beans.factory.annotation.Value;

import com.example.SchoolLibrarySoftware.services.LibraryServices;
import com.example.SchoolLibrarySoftware.entity.User;

/**
 * Ensures at least one ADMIN user exists in the database at startup.
 * Reads credentials from properties (or uses defaults) and creates the admin
 * if not already present. Password is hashed via LibraryServices.saveUser().
 */
@Configuration
public class AdminBootstrap {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final LibraryServices libraryServices;

    @Value("${app.bootstrap.admin.email:admin@example.com}")
    private String adminEmail;

    @Value("${app.bootstrap.admin.password:admin123}")
    private String adminPassword;

    @Value("${app.bootstrap.admin.name:Administrator}")
    private String adminName;

    public AdminBootstrap(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    @PostConstruct
    public void ensureAdmin() {
        User existing = libraryServices.getUserByEmail(adminEmail);
        if (existing != null) {
            if (!User.ROLE_ADMIN.equals(existing.getRole())) {
                existing.setRole(User.ROLE_ADMIN);
                libraryServices.saveUser(existing, false); // keep password hash
                log.info("Updated existing user {} to ADMIN role", adminEmail);
            } else {
                log.info("Admin user already present: {}", adminEmail);
            }
            return;
        }
        User admin = new User(adminName, adminEmail, User.ROLE_ADMIN, "Administration", null, adminPassword);
        libraryServices.saveUser(admin); // will hash password
        log.info("Created bootstrap admin user: {}", adminEmail);
    }
}
