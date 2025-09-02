package com.example.SchoolLibrarySoftware.repo;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import com.example.SchoolLibrarySoftware.entity.Book;

/**
 * Repository for Book entity
 * Provides methods to interact with book data in the database
 */
@Repository
public interface BookRepository extends JpaRepository<Book, Integer> {
    
    /**
     * Find books by status
     * @param status The status to search for (available, borrowed)
     * @return List of books with the specified status
     */
    List<Book> findByStatus(String status);
    
    /**
     * Find books by author
     * @param author The author name to search for
     * @return List of books by the specified author
     */
    List<Book> findByAuthorContainingIgnoreCase(String author);
    
    /**
     * Find books by name
     * @param name The book name to search for
     * @return List of books with names containing the search string
     */
    List<Book> findByNameContainingIgnoreCase(String name);
    
    /**
     * Find books by price range
     * @param minPrice The minimum price
     * @param maxPrice The maximum price
     * @return List of books within the specified price range
     */
    List<Book> findByPriceBetween(double minPrice, double maxPrice);
    
    /**
     * Count books by status
     * @param status The status to count
     * @return Number of books with the specified status
     */
    long countByStatus(String status);
    
    /**
     * Custom query to find books that have been borrowed for more than specified days
     * @param days The minimum number of days
     * @return List of books borrowed for more than the specified days
     */
    @Query("SELECT b FROM Book b WHERE b.status = ?2 AND b.borrowedForDays > ?1")
    List<Book> findBorrowedBooksOverDays(int days, String status);
}