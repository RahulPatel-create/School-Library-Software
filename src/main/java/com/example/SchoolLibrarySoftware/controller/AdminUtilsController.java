package com.example.SchoolLibrarySoftware.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.repo.UserRepository;
import com.example.SchoolLibrarySoftware.services.LibraryServices;

/**
 * Admin utility controller for managing user accounts.
 * NOTE: All endpoints should be protected by Spring Security config (ROLE_ADMIN).
 */
@Controller
@RequestMapping("/admin/utils")
public class AdminUtilsController {

    private static final Logger logger = LoggerFactory.getLogger(AdminUtilsController.class);
    private final LibraryServices libraryServices;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public AdminUtilsController(LibraryServices libraryServices, 
                                UserRepository userRepository,
                                PasswordEncoder passwordEncoder) {
        this.libraryServices = libraryServices;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    /**
     * Show the password reset page
     */
    @GetMapping("/reset-password")
    public String showResetPasswordPage(Model model) {
        model.addAttribute("users", libraryServices.getAllUsers());
        return "admin/reset-password";
    }

    /**
     * Process password reset
     */
    @PostMapping("/reset-password")
    public String resetPassword(@RequestParam String email, 
                                @RequestParam String newPassword,
                                Model model) {
        User user = libraryServices.getUserByEmail(email);
        
        if (user == null) {
            logger.warn("Password reset attempted for non-existent user: {}", email);
            model.addAttribute("error", "User not found with email: " + email);
            model.addAttribute("users", libraryServices.getAllUsers());
            return "admin/reset-password";
        }
        
        // Update password with BCrypt encoding
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
        
        logger.info("Password reset successfully for user: {}", email);
        model.addAttribute("success", "Password reset successfully for " + email);
        model.addAttribute("users", libraryServices.getAllUsers());
        return "admin/reset-password";
    }
    
    // Removed unsecured simple reset endpoints (security risk)
}