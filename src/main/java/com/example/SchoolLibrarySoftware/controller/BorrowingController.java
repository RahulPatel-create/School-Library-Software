package com.example.SchoolLibrarySoftware.controller;

import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import com.example.SchoolLibrarySoftware.dto.BorrowedBookDto;
import com.example.SchoolLibrarySoftware.dto.BorrowedBookUpdateRequest;
import com.example.SchoolLibrarySoftware.dto.ReturnRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
// Removed unused MVC view imports after separating REST and web responsibilities
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.stream.Collectors;

/**
 * REST controller exposing CRUD / workflow operations for borrowed book records.
 *
 * Responsibilities:
 *  - List, filter and fetch borrowed book records
 *  - Create (borrow) records and perform state transitions (return, update, delete)
 *  - Keep book availability flags in sync with borrowing status
 *
 * View (JSP) endpoints have been moved to {@link BorrowingWebController} to keep
 * REST concerns separated from server-side rendering logic.
 */
@RestController
@RequestMapping("/api/borrowed-books")
public class BorrowingController {

    private static final Logger logger = LoggerFactory.getLogger(BorrowingController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public BorrowingController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    // --- Mapping helper ----------------------------------------------------
    private BorrowedBookDto toDto(Borrowed_Books b){
        if(b==null) return null;
        return new BorrowedBookDto(
            b.getId(),
            b.getUser()!=null ? b.getUser().getId() : 0,
            b.getUser()!=null ? b.getUser().getName() : null,
            b.getBook()!=null ? b.getBook().getId() : 0,
            b.getBook()!=null ? b.getBook().getName() : null,
            b.getBorrowedDate(),
            b.getDueDate(),
            b.getReturnDate(),
            b.getStatus(),
            b.isOverdue()
        );
    }

    // --- Internal helpers --------------------------------------------------


    private void applyIncomingUpdates(Borrowed_Books existing, BorrowedBookUpdateRequest incoming){
        if (incoming.getUserId()!=null) {
            User user = libraryServices.getUserById(incoming.getUserId());
            if (user != null) existing.setUser(user);
        }
        if (incoming.getBookId()!=null) {
            Book newBook = libraryServices.getBookById(incoming.getBookId());
            if (newBook != null) {
                Book oldBook = existing.getBook();
                if (oldBook != null && oldBook.getId() != newBook.getId()) {
                    oldBook.markAsAvailable();
                    libraryServices.saveBook(oldBook);
                }
                existing.setBook(newBook);
            }
        }
        if (incoming.getBorrowedDate()!=null) existing.setBorrowedDate(incoming.getBorrowedDate());
        if (incoming.getDueDate()!=null) existing.setDueDate(incoming.getDueDate());
        if (incoming.getReturnDate()!=null) existing.setReturnDate(incoming.getReturnDate());
    }

    private void applyStatusTransitionIfNeeded(Borrowed_Books existing, String newStatus){
        if (newStatus == null || newStatus.equals(existing.getStatus())) return;

        switch (newStatus) {
            case Borrowed_Books.STATUS_RETURNED:
                if (existing.getReturnDate() == null) existing.setReturnDate(LocalDate.now());
                if (existing.getBook() != null) {
                    existing.getBook().markAsAvailable();
                    libraryServices.saveBook(existing.getBook());
                }
                break;
            case Borrowed_Books.STATUS_BORROWED:
                existing.setReturnDate(null);
                if (existing.getBook() != null) {
                    int days = 0;
                    if (existing.getBorrowedDate() != null && existing.getDueDate() != null) {
                        days = (int) ChronoUnit.DAYS.between(existing.getBorrowedDate(), existing.getDueDate());
                    }
                    existing.getBook().markAsBorrowed(days);
                    libraryServices.saveBook(existing.getBook());
                }
                break;
            default:
                // For other statuses (e.g., OVERDUE) we just set it below
        }
        existing.setStatus(newStatus);
    }
    //==========================================================================
    // REST API Endpoints (/api/borrowed-books/*)
    //==========================================================================

    /**
     * Get all borrowed books records
     */
    @GetMapping
    public ResponseEntity<List<BorrowedBookDto>> getAllBorrowedBooks(Authentication auth) {
        logger.debug("REST request to get all borrowed books (auth scoped)");
        List<Borrowed_Books> source;
        if (hasStaffAuthority(auth)) {
            source = libraryServices.getAllBorrowedBooks();
        } else {
            // Student: limit to own records
            User u = resolveCurrentUser(auth);
            if (u == null) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
            source = libraryServices.getBorrowedBooksByUser(u.getId());
        }
        return ResponseEntity.ok(source.stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Get all currently borrowed books (not returned)
     */
    @GetMapping("/active")
    public ResponseEntity<List<BorrowedBookDto>> getActiveBorrowedBooks(Authentication auth) {
        logger.debug("REST request to get active borrowed books (auth scoped)");
        List<Borrowed_Books> base = hasStaffAuthority(auth)
            ? libraryServices.getAllBorrowedBooks()
            : libraryServices.getBorrowedBooksByCurrentUserOrEmpty(resolveCurrentUser(auth));
        List<BorrowedBookDto> activeBooks = base.stream()
            .filter(Borrowed_Books::isActive)
            .map(this::toDto)
            .collect(Collectors.toList());
        return ResponseEntity.ok(activeBooks);
    }

    /**
     * Explicit endpoint for the authenticated student's own borrowed records.
     * Staff/Admin can also call it; they'll receive only their own records (likely empty).
     */
    @GetMapping("/mine")
    public ResponseEntity<List<BorrowedBookDto>> getMyBorrowed(Authentication auth) {
        if(auth == null || auth.getName()==null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        User me = resolveCurrentUser(auth);
        if(me == null) {
            return ResponseEntity.ok(java.util.Collections.emptyList());
        }
        List<Borrowed_Books> mine = libraryServices.getBorrowedBooksByUser(me.getId());
        return ResponseEntity.ok(mine.stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Get overdue borrowed books
     */
    @GetMapping("/overdue")
    public ResponseEntity<List<BorrowedBookDto>> getOverdueBooks(Authentication auth) {
        logger.debug("REST request to get overdue books (auth scoped)");
        List<Borrowed_Books> base = hasStaffAuthority(auth)
            ? libraryServices.getAllBorrowedBooks()
            : libraryServices.getBorrowedBooksByCurrentUserOrEmpty(resolveCurrentUser(auth));
        List<BorrowedBookDto> overdueBooks = base.stream()
            .filter(Borrowed_Books::isOverdue)
            .map(this::toDto)
            .collect(Collectors.toList());
        return ResponseEntity.ok(overdueBooks);
    }

    /**
     * Get a specific borrowed book record by ID
     */
    @GetMapping("/{id}")
    public ResponseEntity<BorrowedBookDto> getBorrowedBookById(@PathVariable int id, Authentication auth) {
        logger.debug("REST request to get borrowed book: {} (auth scoped)", id);
        Borrowed_Books borrowedBook = libraryServices.getBorrowedBookById(id);
        if (borrowedBook == null) return ResponseEntity.notFound().build();
        if (!hasStaffAuthority(auth)) {
            User current = resolveCurrentUser(auth);
            if (current == null || borrowedBook.getUser() == null || borrowedBook.getUser().getId() != current.getId()) {
                return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
            }
        }
        return ResponseEntity.ok(toDto(borrowedBook));
    }

    /**
     * Create a new borrowed book record
     */
    @PostMapping
    public ResponseEntity<BorrowedBookDto> createBorrowedBook(@RequestBody Borrowed_Books borrowedBook, Authentication auth) {
        if (!hasStaffAuthority(auth)) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        logger.debug("REST request to create borrowed book record");
        // Defaults
        if (borrowedBook.getStatus() == null) borrowedBook.setStatus(Borrowed_Books.STATUS_BORROWED);
        if (borrowedBook.getBorrowedDate() == null) borrowedBook.setBorrowedDate(LocalDate.now());

        Book book = borrowedBook.getBook();
        if (book != null) {
            int days = 0;
            if (borrowedBook.getDueDate() != null) {
                days = (int) ChronoUnit.DAYS.between(borrowedBook.getBorrowedDate(), borrowedBook.getDueDate());
            }
            book.markAsBorrowed(days);
        }
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(toDto(libraryServices.saveBorrowedBook(borrowedBook)));
    }

    /**
     * Borrow a book for a user
     */
    @PostMapping("/borrow")
    public ResponseEntity<BorrowedBookDto> borrowBook(
            @RequestParam int userId,
            @RequestParam int bookId,
            @RequestParam int borrowDays,
            Authentication auth) {
        if (!hasStaffAuthority(auth)) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        
        logger.debug("REST request to borrow book: {} for user: {} for {} days", 
                bookId, userId, borrowDays);
        
        try {
            // Get the user and book
            User user = libraryServices.getUserById(userId);
            Book book = libraryServices.getBookById(bookId);
            
            // Validate user and book exist
            if (user == null || book == null) {
                logger.warn("Cannot borrow: User or book not found");
                return ResponseEntity.notFound().build();
            }
            
            // Check if book is available
            if (!book.isAvailable()) {
                logger.warn("Cannot borrow: Book is not available");
                return ResponseEntity.badRequest().build();
            }
            
            // Create borrowed book record
            Borrowed_Books borrowedBook = new Borrowed_Books();
            borrowedBook.setUser(user);
            borrowedBook.setBook(book);
            borrowedBook.setBorrowedDate(LocalDate.now());
            borrowedBook.setDueDate(LocalDate.now().plusDays(borrowDays));
            borrowedBook.setStatus(Borrowed_Books.STATUS_BORROWED);
            
            // Update book status
            book.markAsBorrowed(borrowDays);
            
            Borrowed_Books saved = libraryServices.saveBorrowedBook(borrowedBook);
            logger.info("Book borrowed successfully: {}", saved.getId());
            
            return ResponseEntity.status(HttpStatus.CREATED).body(toDto(saved));
        } catch (Exception e) {
            logger.error("Error borrowing book: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * Return a borrowed book
     */
    @PutMapping("/return/{id}")
    public ResponseEntity<BorrowedBookDto> returnBook(@PathVariable int id, @RequestBody(required=false) ReturnRequest payload, Authentication auth) {
        if (!hasStaffAuthority(auth)) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        logger.debug("REST request to return borrowed book: {}", id);
        Borrowed_Books borrowedBook = libraryServices.getBorrowedBookById(id);
        if (borrowedBook == null) {
            return ResponseEntity.notFound().build();
        }
        LocalDate returnDate = (payload!=null && payload.getReturnDate()!=null) ? payload.getReturnDate() : LocalDate.now();
        borrowedBook.setReturnDate(returnDate);
        borrowedBook.setStatus(Borrowed_Books.STATUS_RETURNED);
        Book book = borrowedBook.getBook();
        if (book != null) {
            book.markAsAvailable();
            libraryServices.saveBook(book);
        }
        Borrowed_Books saved = libraryServices.saveBorrowedBook(borrowedBook);
        return ResponseEntity.ok(toDto(saved));
    }

    /**
     * Delete a borrowed book record
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteBorrowedBook(@PathVariable int id, Authentication auth) {
        if (!hasStaffAuthority(auth)) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        logger.debug("REST request to delete borrowed book: {}", id);
        
        if (libraryServices.getBorrowedBookById(id) == null) {
            return ResponseEntity.notFound().build();
        }
        
        libraryServices.deleteBorrowedBook(id);
        return ResponseEntity.noContent().build();
    }
    
    /**
     * Update a borrowed book record
     */
    @PutMapping("/{id}")
    public ResponseEntity<BorrowedBookDto> updateBorrowedBook(@PathVariable int id, @RequestBody BorrowedBookUpdateRequest incoming, Authentication auth) {
        if (!hasStaffAuthority(auth)) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        logger.debug("REST request to update borrowed book: {}", id);
        Borrowed_Books existing = libraryServices.getBorrowedBookById(id);
        if (existing == null) return ResponseEntity.notFound().build();

        applyIncomingUpdates(existing, incoming);
        applyStatusTransitionIfNeeded(existing, incoming.getStatus());

        // Auto mark overdue if still borrowed and due date passed
        if (Borrowed_Books.STATUS_BORROWED.equals(existing.getStatus()) &&
            existing.getDueDate() != null && existing.getDueDate().isBefore(LocalDate.now())) {
            existing.setStatus(Borrowed_Books.STATUS_OVERDUE);
        }
        return ResponseEntity.ok(toDto(libraryServices.saveBorrowedBook(existing)));
    }
    // --- Authorization helper --------------------------------------------
    private boolean hasStaffAuthority(Authentication auth) {
        if (auth == null) return false;
        for (GrantedAuthority ga : auth.getAuthorities()) {
            String a = ga.getAuthority();
            if (a != null && (a.equals("ROLE_STAFF") || a.equals("ROLE_ADMIN"))) return true;
        }
        return false;
    }
    
    private User resolveCurrentUser(Authentication auth) {
        if (auth == null) return null;
        String email = auth.getName();
        if (email == null) return null;
        try { return libraryServices.getUserByEmail(email); } catch (Exception e) { return null; }
    }
    
}