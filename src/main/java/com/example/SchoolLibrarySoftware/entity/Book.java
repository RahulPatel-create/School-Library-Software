package com.example.SchoolLibrarySoftware.entity;

import javax.persistence.*;
import javax.validation.constraints.Min;
import javax.validation.constraints.NotBlank;

@Entity
@Table(name = "book_tb")
public class Book {
    // Constants for status values to avoid string literals
    public static final String STATUS_AVAILABLE = "available";
    public static final String STATUS_BORROWED = "borrowed";
	
    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    private int id;
    
    @Column(nullable = false)
    @NotBlank(message = "Book name is required")
    private String name;
    
    private String author;
    
    @Min(value = 0, message = "Price must be >= 0")
    private double price;
    
    @Column(nullable = false)
    @NotBlank(message = "Status is required")
    private String status; // Uses constants defined above
    
    @Min(value = 0, message = "Borrowed days must be >= 0")
    private int borrowedForDays;

    // Optional Cloudinary hosted cover image
    @Column(name = "image")
    private String coverUrl; // mapped to legacy / desired 'image' column

    @Column(name = "cover_public_id")
    private String coverPublicId;

    // Constructors
    public Book(String name, String author, double price, String status, int borrowedForDays) {
        this.name = name;
        this.author = author;
        this.price = price;
        this.status = status;
        this.borrowedForDays = borrowedForDays;
    }
    
    public Book() {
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
    
    public String getAuthor() {
        return author;
    }
    
    public void setAuthor(String author) {
        this.author = author;
    }
    
    public double getPrice() {
        return price;
    }
    
    public void setPrice(double price) {
        this.price = price;
    }
    
    public String getStatus() {
        return status;
    }
    
    public void setStatus(String status) {
        this.status = status;
    }
    
    public int getBorrowedForDays() {
        return borrowedForDays;
    }
    
    public void setBorrowedForDays(int borrowedForDays) {
        this.borrowedForDays = borrowedForDays;
    }

    public String getCoverUrl() { return coverUrl; }
    public void setCoverUrl(String coverUrl) { this.coverUrl = coverUrl; }
    public String getCoverPublicId() { return coverPublicId; }
    public void setCoverPublicId(String coverPublicId) { this.coverPublicId = coverPublicId; }
    
    // Helper methods
    public boolean isAvailable() {
        return STATUS_AVAILABLE.equals(status);
    }
    
    public boolean isBorrowed() {
        return STATUS_BORROWED.equals(status);
    }
    
    public void markAsAvailable() {
        this.status = STATUS_AVAILABLE;
        this.borrowedForDays = 0;
    }
    
    public void markAsBorrowed(int days) {
        this.status = STATUS_BORROWED;
        this.borrowedForDays = days;
    }
}