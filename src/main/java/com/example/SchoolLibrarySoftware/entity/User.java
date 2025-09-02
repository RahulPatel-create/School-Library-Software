package com.example.SchoolLibrarySoftware.entity;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;
import javax.validation.constraints.Email;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;

@Entity
@Table(name="user_tb")
public class User {
    // Supported roles per current DB schema
    public static final String ROLE_STUDENT = "STUDENT";
    public static final String ROLE_STAFF = "STAFF"; // Consolidated staff role
    public static final String ROLE_ADMIN = "ADMIN"; // Elevated administrative role
	
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
	
    @Column(nullable = false)
    @NotBlank(message = "Name is required")
    private String name;
	
    @Column(nullable = false, unique = true)
    @NotBlank(message = "Email is required")
    @Email(message = "Invalid email format")
    private String email;
	
    @Column(nullable = false)
    @NotBlank(message = "Role is required")
    private String role;
	
    private String department;
	
    private String course;
	
    @Column(name = "password", length = 255, nullable = false)
    @NotBlank(message = "Password is required")
    @Size(min = 6, message = "Password must be at least 6 characters")
    private String password;

    // Flag to indicate if the user is blocked from logging in (students/staff only)
    @Column(name = "blocked", nullable = false)
    private boolean blocked = false;
	
    // Constructors
    public User(String name, String email, String role, String department, String course, String password) {
        this.name = name;
        this.email = email;
        this.role = role;
        this.department = department;
        this.course = course;
        this.password = password;
    }
	
    public User() {
    }
	
    // Getters and Setters
    public int getId() {
        return id;
    }
	
    public void setId(int id) {
        this.id = id;
    }
	
    public String getName() {
        return name;
    }
	
    public void setName(String name) {
        this.name = name;
    }
	
    public String getEmail() {
        return email;
    }
	
    public void setEmail(String email) {
        this.email = email;
    }
	
    public String getRole() {
        return role;
    }
	
    public void setRole(String role) {
        this.role = role;
    }
	
    public String getDepartment() {
        return department;
    }
	
    public void setDepartment(String department) {
        this.department = department;
    }
	
    public String getCourse() {
        return course;
    }
	
    public void setCourse(String course) {
        this.course = course;
    }
	
    public String getPassword() {
        return password;
    }
	
    public void setPassword(String password) {
        this.password = password;
    }

    public boolean isBlocked() {
        return blocked;
    }

    public void setBlocked(boolean blocked) {
        this.blocked = blocked;
    }
    
    // Helper methods
    @com.fasterxml.jackson.annotation.JsonIgnore
    public boolean isStudent() { return ROLE_STUDENT.equals(role); }
    @com.fasterxml.jackson.annotation.JsonIgnore
    public boolean isStaff() { return ROLE_STAFF.equals(role); }
}