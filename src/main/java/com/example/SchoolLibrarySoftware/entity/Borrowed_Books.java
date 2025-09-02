package com.example.SchoolLibrarySoftware.entity;

import javax.persistence.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@Entity
@Table(name = "borrowed_books_tb")
public class Borrowed_Books {
    // Constants for status values to avoid string literals
    public static final String STATUS_BORROWED = "BORROWED";
    public static final String STATUS_RETURNED = "RETURNED";
    public static final String STATUS_OVERDUE = "OVERDUE";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY) // AUTO_INCREMENT in MySQL
    private int id;

    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)   // foreign key
    private User user;

    @ManyToOne
    @JoinColumn(name = "book_id", nullable = false)   // foreign key
    private Book book;

    private LocalDate borrowedDate;
    private LocalDate dueDate;
    private LocalDate returnDate;

    @Column(nullable = false)
    private String status; // Uses constants defined above
    
    @Transient
    private String borrowedDateStr;
    
    @Transient
    private String dueDateStr;
    
    @Transient
    private String returnDateStr;

    // Constructors
    public Borrowed_Books() {}

    public Borrowed_Books(LocalDate borrowedDate, LocalDate dueDate, String status, User user, Book book) {
        this.borrowedDate = borrowedDate;
        this.dueDate = dueDate;
        this.status = status;
        this.user = user;
        this.book = book;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public Book getBook() { return book; }
    public void setBook(Book book) { this.book = book; }

    public LocalDate getBorrowedDate() { return borrowedDate; }
    public void setBorrowedDate(LocalDate borrowedDate) { this.borrowedDate = borrowedDate; }

    public LocalDate getDueDate() { return dueDate; }
    public void setDueDate(LocalDate dueDate) { this.dueDate = dueDate; }

    public LocalDate getReturnDate() { return returnDate; }
    public void setReturnDate(LocalDate returnDate) { this.returnDate = returnDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    // New getter/setters for formatted date strings
    public String getBorrowedDateStr() { return borrowedDateStr; }
    public void setBorrowedDateStr(String borrowedDateStr) { this.borrowedDateStr = borrowedDateStr; }
    
    public String getDueDateStr() { return dueDateStr; }
    public void setDueDateStr(String dueDateStr) { this.dueDateStr = dueDateStr; }
    
    public String getReturnDateStr() { return returnDateStr; }
    public void setReturnDateStr(String returnDateStr) { this.returnDateStr = returnDateStr; }
    
    // Helper method to format dates for display
    public void formatDates(DateTimeFormatter formatter) {
        if (borrowedDate != null) {
            this.borrowedDateStr = borrowedDate.format(formatter);
        }
        if (dueDate != null) {
            this.dueDateStr = dueDate.format(formatter);
        }
        if (returnDate != null) {
            this.returnDateStr = returnDate.format(formatter);
        }
    }
    
    // Helper methods
    public boolean isReturned() {
        return STATUS_RETURNED.equals(status);
    }
    
    public boolean isActive() {
        return STATUS_BORROWED.equals(status);
    }
    
    public boolean isOverdue() {
        return STATUS_OVERDUE.equals(status) || 
               (isActive() && dueDate != null && dueDate.isBefore(LocalDate.now()));
    }
}