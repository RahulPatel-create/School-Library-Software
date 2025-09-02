package com.example.SchoolLibrarySoftware.repo;

import java.time.LocalDate;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.entity.Book;

/**
 * Repository for Borrowed_Books entity
 * Provides methods to interact with borrowed books data in the database
 */
@Repository
public interface BorrowedBooksRepository extends JpaRepository<Borrowed_Books, Integer> {
    
    /**
     * Find borrowed books by status
     * @param status The status to search for (BORROWED, RETURNED, OVERDUE)
     * @return List of borrowed books with the specified status
     */
    List<Borrowed_Books> findByStatus(String status);
    
    /**
     * Find borrowed books by user
     * @param user The user who borrowed the books
     * @return List of books borrowed by the specified user
     */
    List<Borrowed_Books> findByUser(User user);
    
    /**
     * Find borrowed books by book
     * @param book The book that was borrowed
     * @return List of borrow records for the specified book
     */
    List<Borrowed_Books> findByBook(Book book);
    
    /**
     * Find borrowed books by due date before a specific date
     * @param date The date to compare against
     * @return List of borrowed books due before the specified date
     */
    List<Borrowed_Books> findByDueDateBefore(LocalDate date);
    
    /**
     * Find borrowed books by borrowed date range
     * @param startDate The start date of the range
     * @param endDate The end date of the range
     * @return List of books borrowed within the specified date range
     */
    List<Borrowed_Books> findByBorrowedDateBetween(LocalDate startDate, LocalDate endDate);
    
    /**
     * Find overdue books (books where due date has passed and status is still BORROWED)
     * @param currentDate The current date to compare against
     * @return List of overdue borrowed books
     */
    @Query("SELECT bb FROM Borrowed_Books bb WHERE bb.dueDate < ?1 AND bb.status = 'BORROWED'")
    List<Borrowed_Books> findOverdueBooks(LocalDate currentDate);
    
    /**
     * Find books that were returned late
     * @return List of books that were returned after their due date
     */
    @Query("SELECT bb FROM Borrowed_Books bb WHERE bb.returnDate > bb.dueDate AND bb.status = 'RETURNED'")
    List<Borrowed_Books> findBooksReturnedLate();
    
    /**
     * Count borrowed books by status
     * @param status The status to count
     * @return Number of borrowed books with the specified status
     */
    long countByStatus(String status);
}