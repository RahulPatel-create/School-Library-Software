package com.example.SchoolLibrarySoftware.dto;

import javax.validation.constraints.Min;
import javax.validation.constraints.NotBlank;

public class BookDto {
    private int id;
    @NotBlank(message = "Name is required")
    private String name;
    @NotBlank(message = "Author is required")
    private String author;
    @Min(value = 0, message = "Price must be non-negative")
    private double price;
    private String status;
    @Min(value = 0, message = "Borrowed days must be non-negative")
    private int borrowedForDays;
    private String coverUrl;
    private String coverPublicId;

    public BookDto() {}

    public BookDto(int id, String name, String author, double price, String status, int borrowedForDays) {
        this.id = id;
        this.name = name;
        this.author = author;
        this.price = price;
        this.status = status;
        this.borrowedForDays = borrowedForDays;
    }

    public String getCoverUrl() { return coverUrl; }
    public void setCoverUrl(String coverUrl) { this.coverUrl = coverUrl; }
    public String getCoverPublicId() { return coverPublicId; }
    public void setCoverPublicId(String coverPublicId) { this.coverPublicId = coverPublicId; }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public int getBorrowedForDays() { return borrowedForDays; }
    public void setBorrowedForDays(int borrowedForDays) { this.borrowedForDays = borrowedForDays; }
}
