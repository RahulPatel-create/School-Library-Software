package com.example.SchoolLibrarySoftware.controller;

import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.bind.annotation.RequestMethod;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Map;

@RestController
public class BookReturnApiController {
    private static final Logger logger = LoggerFactory.getLogger(BookReturnApiController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public BookReturnApiController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    // Expose a dedicated endpoint for returning books - allowing both PUT and POST for compatibility
    @CrossOrigin
    @RequestMapping(path = "/api/book-returns/{id}", method = {RequestMethod.PUT, RequestMethod.POST})
    public ResponseEntity<?> returnBook(@PathVariable int id, @RequestBody Map<String, String> payload) {
        logger.info("REST API: Processing return request for borrowed book ID: {} with method: {}", 
                id, 
                RequestContextHolder.currentRequestAttributes().getAttribute("org.springframework.web.servlet.HandlerMapping.bestMatchingPattern", RequestAttributes.SCOPE_REQUEST));
        
        logger.info("Received payload: {}", payload);
        
        try {
            Borrowed_Books borrowedBook = libraryServices.getBorrowedBookById(id);
            if (borrowedBook == null) {
                logger.warn("Cannot return: Borrowed book record not found for ID: {}", id);
                return ResponseEntity.notFound().build();
            }

            // Parse return date if provided, otherwise use today
            LocalDate returnDate = LocalDate.now();
            if (payload != null && payload.containsKey("returnDate") && payload.get("returnDate") != null) {
                try {
                    returnDate = LocalDate.parse(payload.get("returnDate"));
                } catch (DateTimeParseException e) {
                    logger.warn("Invalid return date format: {}", payload.get("returnDate"));
                }
            }

            // Update borrowed record
            borrowedBook.setReturnDate(returnDate);
            borrowedBook.setStatus(Borrowed_Books.STATUS_RETURNED);
            
            // Update book status
            Book book = borrowedBook.getBook();
            if (book != null) {
                logger.info("Before marking available: Book ID={}, current status={}", book.getId(), book.getStatus());
                book.markAsAvailable();
                logger.info("After marking available: Book ID={}, new status={}", book.getId(), book.getStatus());
                
                // Save book explicitly first
                libraryServices.saveBook(book);
                logger.info("Book status saved: Book ID={}, status={}", book.getId(), book.getStatus());
            }
            
            // Save borrowed book record
            Borrowed_Books saved = libraryServices.saveBorrowedBook(borrowedBook);
            logger.info("Book return successful: Borrowed book ID={}, returned on {}, book status={}",
                    saved.getId(), returnDate, book != null ? book.getStatus() : "N/A");
            
            return ResponseEntity.ok().body(saved);
        } catch (Exception e) {
            logger.error("Error processing book return: {}", e.getMessage(), e);
            return ResponseEntity.badRequest().body("Error processing return: " + e.getMessage());
        }
    }
}