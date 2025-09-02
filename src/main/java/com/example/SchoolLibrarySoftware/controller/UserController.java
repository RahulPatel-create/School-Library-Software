package com.example.SchoolLibrarySoftware.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.dto.UserDto;
import com.example.SchoolLibrarySoftware.services.LibraryServices;

import java.util.List;
import java.util.stream.Collectors;

import javax.validation.Valid;

/**
 * REST Controller for managing users
 */
@RestController
@RequestMapping("/api/users")
public class UserController {

    private final LibraryServices libraryServices;

    @Autowired
    public UserController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    /**
     * Get all users
     */
    @GetMapping
    public ResponseEntity<List<UserDto>> getAllUsers() {
        return ResponseEntity.ok(libraryServices.getAllUsers().stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Get a specific user by ID
     */
    @GetMapping("/{id}")
    public ResponseEntity<UserDto> getUserById(@PathVariable int id) {
        User user = libraryServices.getUserById(id);
        return user != null ? ResponseEntity.ok(toDto(user)) : ResponseEntity.notFound().build();
    }

    /**
     * Get users by role
     */
    @GetMapping("/role/{role}")
    public ResponseEntity<List<UserDto>> getUsersByRole(@PathVariable String role) {
        return ResponseEntity.ok(libraryServices.getUsersByRole(role).stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Create a new user
     */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ResponseEntity<UserDto> createUser(@Valid @RequestBody UserDto userDto) {
        User user = fromDto(userDto);
        // Validate role
        if (user.getRole() == null || user.getRole().isEmpty()) {
            user.setRole(User.ROLE_STUDENT); // Default role
        } else if (!isValidRole(user.getRole())) {
            user.setRole(User.ROLE_STUDENT); // Default to STUDENT if invalid role
        }
        
        // Ensure proper department/course based on role
        updateDepartmentAndCourseBasedOnRole(user);
        
        // Password hashing is handled by LibraryServices.saveUser()
    User savedUser = libraryServices.saveUser(user);
    return ResponseEntity.status(HttpStatus.CREATED).body(toDto(savedUser));
    }

    /**
     * Update an existing user
     */
    @PutMapping("/{id}")
    public ResponseEntity<UserDto> updateUser(@PathVariable int id, @Valid @RequestBody UserDto userDto) {
        User userDetails = fromDto(userDto);
        User user = libraryServices.getUserById(id);
        if (user == null) {
            return ResponseEntity.notFound().build();
        }
        
        // Validate role
        if (userDetails.getRole() != null && !isValidRole(userDetails.getRole())) {
            // Keep the original role if the new one is invalid
            userDetails.setRole(user.getRole());
        }
        
        // Ensure proper department/course based on role
        if (userDetails.getRole() != null) {
            updateDepartmentAndCourseBasedOnRole(userDetails);
        }
        
        // Password handling - critical for authentication
        boolean isPasswordChanged = true; // Default assume password was changed
        
        if (userDetails.getPassword() == null || userDetails.getPassword().isEmpty()) {
            // If password field is empty in the update request, keep the existing (already hashed) password
            userDetails.setPassword(user.getPassword());
            isPasswordChanged = false; // Mark password as unchanged - already hashed
        }
        
        userDetails.setId(id);
        
        // Pass information about whether password needs hashing to the service
    return ResponseEntity.ok(toDto(libraryServices.saveUser(userDetails, isPasswordChanged)));
    }

    /**
     * Delete a user
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable int id) {
        if (libraryServices.getUserById(id) == null) {
            return ResponseEntity.notFound().build();
        }
        
        libraryServices.deleteUser(id);
        return ResponseEntity.noContent().build();
    }
    
    /**
     * Helper method to check if a role is valid
     */
    private boolean isValidRole(String role) {
        return User.ROLE_STUDENT.equals(role) || User.ROLE_STAFF.equals(role) || User.ROLE_ADMIN.equals(role);
    }
    
    /**
     * Helper method to update department and course based on user role
     */
    private void updateDepartmentAndCourseBasedOnRole(User user) {
        if (User.ROLE_STAFF.equals(user.getRole()) || User.ROLE_ADMIN.equals(user.getRole())) {
            user.setCourse(null);
        } else if (User.ROLE_STUDENT.equals(user.getRole())) {
            user.setDepartment(null);
        }
    }

    // Mapping helpers
    private UserDto toDto(User u){
        return new UserDto(u.getId(), u.getName(), u.getEmail(), u.getRole(), u.getDepartment(), u.getCourse(), u.isBlocked());
    }
    private User fromDto(UserDto dto){
        User u = new User();
        u.setId(dto.getId());
        u.setName(dto.getName());
        u.setEmail(dto.getEmail());
        u.setRole(dto.getRole());
        u.setDepartment(dto.getDepartment());
        u.setCourse(dto.getCourse());
        u.setBlocked(dto.isBlocked());
        return u;
    }

    /**
     * Block a user (prevent login). Does not delete the user.
     */
    @PostMapping("/{id}/block")
    public ResponseEntity<Void> blockUser(@PathVariable int id) {
        User user = libraryServices.getUserById(id);
        if (user == null) return ResponseEntity.notFound().build();
        if (User.ROLE_ADMIN.equals(user.getRole())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build(); // do not allow blocking admins
        }
        user.setBlocked(true);
        libraryServices.saveUser(user, false); // password unchanged
        return ResponseEntity.noContent().build();
    }

    /**
     * Unblock a user.
     */
    @PostMapping("/{id}/unblock")
    public ResponseEntity<Void> unblockUser(@PathVariable int id) {
        User user = libraryServices.getUserById(id);
        if (user == null) return ResponseEntity.notFound().build();
        user.setBlocked(false);
        libraryServices.saveUser(user, false);
        return ResponseEntity.noContent().build();
    }
}