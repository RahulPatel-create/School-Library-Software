package com.example.SchoolLibrarySoftware.repo;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.example.SchoolLibrarySoftware.entity.User;

/**
 * Repository for User entity
 * Provides methods to interact with user data in the database
 */
@Repository
public interface UserRepository extends JpaRepository<User, Integer> {
    
    /**
     * Find a user by email (case-sensitive)
     * @param email The email to search for
     * @return The user with the specified email or null if not found
     */
    User findByEmail(String email);
    
    /**
     * Find a user by email (case-insensitive)
     * @param email The email to search for
     * @return The user with the specified email (case-insensitive) or empty Optional if not found
     */
    Optional<User> findByEmailIgnoreCase(String email);
    
    /**
     * Find users by role
     * @param role The role to search for
     * @return List of users with the specified role
     */
    List<User> findByRole(String role);
    
    /**
     * Find users by name containing the specified string (case-insensitive)
     * @param name The name to search for
     * @return List of users with names containing the search string
     */
    List<User> findByNameContainingIgnoreCase(String name);
    
    /**
     * Find users by department
     * @param department The department to search for
     * @return List of users in the specified department
     */
    List<User> findByDepartment(String department);
    
    /**
     * Find users by course
     * @param course The course to search for
     * @return List of users taking the specified course
     */
    List<User> findByCourse(String course);
    
    /**
     * Check if a user with the specified email exists
     * @param email The email to check
     * @return true if a user with the email exists, false otherwise
     */
    boolean existsByEmail(String email);
    
    /**
     * Count users by role
     * @param role The role to count
     * @return Number of users with the specified role
     */
    long countByRole(String role);
}