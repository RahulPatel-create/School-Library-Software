package com.example.SchoolLibrarySoftware.controller;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import java.util.Collections;

/**
 * Controller for handling authentication related operations
 */
@Controller
public class AuthController {

    private static final Logger logger = LoggerFactory.getLogger(AuthController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public AuthController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    /**
     * Show the login page
     */
    @GetMapping("/login")
    public String showLoginPage() {
        return "login";
    }

    /**
     * Process login request
     */
    @PostMapping("/login")
    public String processLogin(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            @RequestParam("role") String role,
            HttpSession session,
            RedirectAttributes redirectAttributes) {
        
        logger.info("Login attempt - Email: {}, Role: {}", email, role);
        
        // Validate role input
        if (!isValidRole(role)) {
            logger.error("Invalid role provided: {}", role);
            redirectAttributes.addFlashAttribute("errorMessage", "Invalid role");
            return "redirect:/login?error=true";
        }
        
        // Authenticate user with email, password, and role
        User user = libraryServices.authenticateUser(email, password, role);
        
        if (user != null) {
            // Login successful, set user in session
            logger.info("Login successful for user: {}", email);
            session.setAttribute("user", user);
            session.setAttribute("userName", user.getName());
            session.setAttribute("userRole", user.getRole());
        session.setAttribute("userId", user.getId());

        // Establish Spring Security authentication so antMatchers recognize the user
        SimpleGrantedAuthority authority = new SimpleGrantedAuthority("ROLE_" + user.getRole());
        UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
            user.getEmail(), null, Collections.singletonList(authority));
        SecurityContextHolder.getContext().setAuthentication(auth);

            return "redirect:/";
        } else {
            // Login failed
            logger.error("Login failed for user: {}", email);
            redirectAttributes.addFlashAttribute("errorMessage", "Invalid email, password, or role");
            return "redirect:/login?error=true";
        }
    }

    /**
     * Logout the current user
     */
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        logger.info("User logged out: {}", session.getAttribute("userName"));
    session.invalidate();
    org.springframework.security.core.context.SecurityContextHolder.clearContext();
        return "redirect:/login";
    }
    
    /**
     * Helper method to check if a role is valid
     */
    private boolean isValidRole(String role) {
        return User.ROLE_STUDENT.equals(role) || User.ROLE_STAFF.equals(role) || User.ROLE_ADMIN.equals(role);
    }
}