package com.example.SchoolLibrarySoftware.dto;

import java.time.LocalDate;

public class ReturnRequest {
    private LocalDate returnDate;
    public LocalDate getReturnDate() { return returnDate; }
    public void setReturnDate(LocalDate returnDate) { this.returnDate = returnDate; }
}
