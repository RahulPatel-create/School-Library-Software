package com.example.SchoolLibrarySoftware.controller;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.dto.UserDto;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.annotation.Autowired;

import javax.servlet.http.HttpSession;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

/**
 * Self-service profile endpoints: students can edit only their own basic fields.
 */
@RestController
@RequestMapping("/api/profile")
public class ProfileController {

    private final LibraryServices libraryServices;

    @Autowired
    public ProfileController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    private User currentUser(HttpSession session){
        // Prefer existing session-cached domain user if present
        Object u = session.getAttribute("user");
        if(u instanceof User) {
            return (User) u;
        }
        // Fall back to security context principal (works for tests using @WithMockUser)
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if(auth != null && auth.isAuthenticated() && auth.getName() != null && !"anonymousUser".equals(auth.getName())) {
            return libraryServices.getUserByEmail(auth.getName());
        }
        return null;
    }

    @GetMapping
    public ResponseEntity<?> me(HttpSession session){
        User u = currentUser(session);
        if(u == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Unauthorized");
        }
        return ResponseEntity.ok(toDto(u));
    }

    public static class ProfileUpdateRequest {
        public String name;
        public String password; // optional new password
    }

    public static class PasswordChangeRequest {
        public String currentPassword;
        public String newPassword;
        public String confirmPassword;
    }

    @PutMapping
    public ResponseEntity<?> update(HttpSession session, @RequestBody ProfileUpdateRequest req){
        User u = currentUser(session);
        if(u == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Unauthorized");
        }
        // Only allow students to update themselves; staff/admin should use full user management
        if(!User.ROLE_STUDENT.equals(u.getRole())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body("Use admin/staff endpoints");
        }
        boolean dirty = false;
        if(req.name != null) {
            String trimmed = req.name.trim();
            if(!trimmed.isEmpty() && !trimmed.equals(u.getName())) {
                u.setName(trimmed);
                dirty = true;
            }
        }
        boolean passwordChanged = false;
        if(req.password != null) {
            String trimmedPw = req.password.trim();
            if(!trimmedPw.isEmpty()) {
                u.setPassword(trimmedPw);
                passwordChanged = true;
                dirty = true;
            }
        }
        if(dirty) {
            libraryServices.saveUser(u, passwordChanged);
        }
        return ResponseEntity.ok(toDto(u));
    }

    /**
     * Explicit password change endpoint requiring current password verification.
     * Students only (self-service). Staff/Admin should use administrative flows.
     */
    @PostMapping("/change-password")
    public ResponseEntity<?> changePassword(HttpSession session, @RequestBody PasswordChangeRequest req){
        User u = currentUser(session);
        if(u == null) return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Unauthorized");
        if(!User.ROLE_STUDENT.equals(u.getRole())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body("Use admin/staff endpoints");
        }
        if(req == null || req.currentPassword == null || req.newPassword == null || req.confirmPassword == null) {
            return ResponseEntity.badRequest().body("All password fields are required");
        }
        if(req.newPassword.length() < 6) {
            return ResponseEntity.badRequest().body("New password must be at least 6 characters");
        }
        if(!req.newPassword.equals(req.confirmPassword)) {
            return ResponseEntity.badRequest().body("Password confirmation does not match");
        }
        // Verify current password using the encoder via authenticate
        User verified = libraryServices.authenticateUser(u.getEmail(), req.currentPassword, u.getRole());
        if(verified == null) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body("Current password incorrect");
        }
        u.setPassword(req.newPassword);
        libraryServices.saveUser(u, true);
        return ResponseEntity.ok("Password changed successfully");
    }

    private UserDto toDto(User u) {
        return new UserDto(u.getId(), u.getName(), u.getEmail(), u.getRole(), u.getDepartment(), u.getCourse(), u.isBlocked());
    }
}
