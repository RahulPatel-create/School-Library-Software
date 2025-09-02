package com.example.SchoolLibrarySoftware.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.dto.BookDto;
import com.example.SchoolLibrarySoftware.services.LibraryServices;

import java.util.List;
import java.util.stream.Collectors;

import javax.validation.Valid;

import javax.servlet.http.HttpSession;

/**
 * Controller for managing all book-related operations.
 * 
 * This controller handles:
 * 1. REST API endpoints for book CRUD operations (/api/books/*)
 * 2. Web view endpoints for book management (/books/*)
 * 3. Debug endpoints for troubleshooting (/debug/books)
 */
@Controller
public class BookController {

    private static final Logger logger = LoggerFactory.getLogger(BookController.class);
    private final LibraryServices libraryServices;
    private final com.example.SchoolLibrarySoftware.services.CoverImageService coverImageService;

    @Autowired
    public BookController(LibraryServices libraryServices, com.example.SchoolLibrarySoftware.services.CoverImageService coverImageService) {
        this.libraryServices = libraryServices;
        this.coverImageService = coverImageService;
    }

    //==========================================================================
    // REST API Endpoints (/api/books/*)
    //==========================================================================
    
    /**
     * Get all books in the library
     */
    @GetMapping("/api/books")
    @ResponseBody
    public ResponseEntity<List<BookDto>> getAllBooks() {
        logger.debug("REST request to get all books");
        return ResponseEntity.ok(libraryServices.getAllBooks().stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Get a specific book by ID
     */
    @GetMapping("/api/books/{id}")
    @ResponseBody
    public ResponseEntity<BookDto> getBookById(@PathVariable int id) {
        logger.debug("REST request to get book by id: {}", id);
        Book book = libraryServices.getBookById(id);
        return book != null ? ResponseEntity.ok(toDto(book)) : ResponseEntity.notFound().build();
    }
    
    /**
     * Get all available books
     */
    @GetMapping("/api/books/available")
    @ResponseBody
    public ResponseEntity<List<BookDto>> getAvailableBooks() {
        logger.debug("REST request to get all available books");
        List<Book> availableBooks = libraryServices.getAllBooks().stream()
            .filter(Book::isAvailable)
            .collect(Collectors.toList());
        return ResponseEntity.ok(availableBooks.stream().map(this::toDto).collect(Collectors.toList()));
    }
    
    /**
     * Get all borrowed books
     */
    @GetMapping("/api/books/borrowed")
    @ResponseBody
    public ResponseEntity<List<BookDto>> getBorrowedBooks() {
        logger.debug("REST request to get all borrowed books");
        List<Book> borrowedBooks = libraryServices.getAllBooks().stream()
            .filter(Book::isBorrowed)
            .collect(Collectors.toList());
        return ResponseEntity.ok(borrowedBooks.stream().map(this::toDto).collect(Collectors.toList()));
    }

    /**
     * Create a new book
     */
    @PostMapping("/api/books")
    @ResponseBody
    public ResponseEntity<BookDto> createBook(@Valid @RequestBody BookDto bookDto) {
        logger.debug("REST request to create book: {}", bookDto.getName());
        Book book = fromDto(bookDto);
        if (book.getStatus() == null || book.getStatus().isEmpty()) {
            book.setStatus(Book.STATUS_AVAILABLE);
        }
        if (book.getBorrowedForDays() < 0) {
            book.setBorrowedForDays(0);
        }
        Book savedBook = libraryServices.saveBook(book);
        return ResponseEntity.status(HttpStatus.CREATED).body(toDto(savedBook));
    }

    /**
     * Update an existing book
     */
    @PutMapping("/api/books/{id}")
    @ResponseBody
    public ResponseEntity<BookDto> updateBook(@PathVariable int id, @Valid @RequestBody BookDto bookDto) {
        logger.debug("REST request to update book: {}", id);
        Book existing = libraryServices.getBookById(id);
        if (existing == null) {
            return ResponseEntity.notFound().build();
        }
        Book updated = fromDto(bookDto);
        updated.setId(id);
        return ResponseEntity.ok(toDto(libraryServices.saveBook(updated)));
    }

    /**
     * Delete a book
     */
    @DeleteMapping("/api/books/{id}")
    @ResponseBody
    public ResponseEntity<Void> deleteBook(@PathVariable int id) {
        logger.debug("REST request to delete book: {}", id);
        
        if (libraryServices.getBookById(id) == null) {
            return ResponseEntity.notFound().build();
        }
        
        libraryServices.deleteBook(id);
        return ResponseEntity.noContent().build();
    }
    
    /**
     * Search books by author
     */
    @GetMapping("/api/books/search/author")
    @ResponseBody
    public ResponseEntity<List<BookDto>> searchBooksByAuthor(@RequestParam String query) {
        logger.debug("REST request to search books by author: {}", query);
        return ResponseEntity.ok(libraryServices.getBookRepository().findByAuthorContainingIgnoreCase(query)
                .stream().map(this::toDto).collect(Collectors.toList()));
    }
    
    /**
     * Search books by name
     */
    @GetMapping("/api/books/search/name")
    @ResponseBody
    public ResponseEntity<List<BookDto>> searchBooksByName(@RequestParam String query) {
        logger.debug("REST request to search books by name: {}", query);
        return ResponseEntity.ok(libraryServices.getBookRepository().findByNameContainingIgnoreCase(query)
                .stream().map(this::toDto).collect(Collectors.toList()));
    }

    //==========================================================================
    // Web View Endpoints (/books/*)
    //==========================================================================
    
    /**
     * Books management page
     */
    @GetMapping("/books")
    public String booksPage(HttpSession session, Model model) {
        // Check if user is authenticated
        if (session.getAttribute("user") == null && session.getAttribute("userName") == null) {
            return "redirect:/login";
        }
        
        model.addAttribute("books", libraryServices.getAllBooks());
        return "books";
    }

    /**
     * Add book page
     */
    @GetMapping("/books/add")
    public String addBookPage(Model model) {
        model.addAttribute("book", new Book());
        return "add-book";
    }
    
    /**
     * Edit book page
     */
    @GetMapping("/books/edit/{id}")
    public String editBookPage(@PathVariable int id, Model model) {
        Book book = libraryServices.getBookById(id);
        if (book == null) {
            return "redirect:/books";
        }
        model.addAttribute("book", book);
        return "edit-book";
    }
    
    /**
     * Handle book creation from form
     */
    @PostMapping("/books/save")
    public String saveBook(@ModelAttribute Book book) {
        // Set default values if not provided
        if (book.getStatus() == null || book.getStatus().isEmpty()) {
            book.setStatus(Book.STATUS_AVAILABLE);
        }
        
        libraryServices.saveBook(book);
        return "redirect:/books";
    }

    /**
     * Handle book creation with optional cover image (multipart form)
     */
    @PostMapping(value = "/books/save-with-cover")
    public String saveBookWithCover(@ModelAttribute Book book, @RequestParam(value = "cover", required = false) MultipartFile cover) {
        if (book.getStatus() == null || book.getStatus().isEmpty()) {
            book.setStatus(Book.STATUS_AVAILABLE);
        }
        try {
            if (cover != null) {
                logger.debug("Received cover file: name={}, size={} bytes, empty={}", cover.getOriginalFilename(), cover.getSize(), cover.isEmpty());
            } else {
                logger.debug("No cover file part received");
            }
            coverImageService.uploadAndAttach(book, cover);
            logger.debug("After upload: coverUrl={}, coverPublicId={}", book.getCoverUrl(), book.getCoverPublicId());
        } catch (Exception e) {
            logger.warn("Cover upload failed: {}", e.getMessage());
            libraryServices.saveBook(book); // fallback without cover
            logger.debug("Saved book without cover. Book id (may be 0 pre-persist)={}, name={}, status={}", book.getId(), book.getName(), book.getStatus());
        }
        return "redirect:/books";
    }

    /**
     * Update existing book with optional new cover image (multipart form from modal)
     */
    @PostMapping(value = "/books/update-with-cover")
    public String updateBookWithCover(@RequestParam("id") int id,
                                      @RequestParam("name") String name,
                                      @RequestParam("author") String author,
                                      @RequestParam("price") double price,
                                      @RequestParam("status") String status,
                                      @RequestParam(value = "borrowedForDays", required = false, defaultValue = "0") int borrowedForDays,
                                      @RequestParam(value = "cover", required = false) MultipartFile cover) {
        Book existing = libraryServices.getBookById(id);
        if (existing == null) {
            return "redirect:/books"; // silently fallback
        }
        existing.setName(name);
        existing.setAuthor(author);
        existing.setPrice(price);
        existing.setStatus(status);
        existing.setBorrowedForDays(borrowedForDays);
        try {
            coverImageService.uploadAndAttach(existing, cover);
        } catch (Exception e) {
            logger.warn("Cover upload (update) failed: {}", e.getMessage());
            libraryServices.saveBook(existing); // persist field changes anyway
        }
        return "redirect:/books";
    }

    /**
     * Remove cover image from a book (and delete from Cloudinary)
     */
    @PostMapping("/books/{id}/remove-cover")
    public String removeCover(@PathVariable int id) {
        Book existing = libraryServices.getBookById(id);
        if (existing != null) {
            try {
                coverImageService.deleteCoverIfPresent(existing);
            } catch (Exception e) {
                logger.warn("Failed deleting cover for book {}: {}", id, e.getMessage());
            }
            existing.setCoverUrl(null);
            existing.setCoverPublicId(null);
            libraryServices.saveBook(existing);
        }
        return "redirect:/books";
    }

    //=========================================================================
    // Mapping helpers
    //=========================================================================
    private BookDto toDto(Book b){
        BookDto dto = new BookDto(b.getId(), b.getName(), b.getAuthor(), b.getPrice(), b.getStatus(), b.getBorrowedForDays());
        dto.setCoverUrl(b.getCoverUrl());
        dto.setCoverPublicId(b.getCoverPublicId());
        return dto;
    }

    private Book fromDto(BookDto dto){
        Book b = new Book();
        b.setId(dto.getId());
        b.setName(dto.getName());
        b.setAuthor(dto.getAuthor());
        b.setPrice(dto.getPrice());
        b.setStatus(dto.getStatus());
    b.setBorrowedForDays(dto.getBorrowedForDays());
    b.setCoverUrl(dto.getCoverUrl());
    b.setCoverPublicId(dto.getCoverPublicId());
        return b;
    }

    //==========================================================================
    // Debug Endpoints (/debug/books)
    //==========================================================================
    
    /**
     * Display debug information about all books in HTML format
     */
    @GetMapping("/debug/books")
    @ResponseBody
    public String debugBooks() {
        List<Book> books = libraryServices.getAllBooks();
        
        StringBuilder result = new StringBuilder();
        result.append("<h1>Book Debug Information</h1>");
        result.append("<p>Total books found: ").append(books.size()).append("</p>");
        
        // Statistics
        long availableCount = books.stream().filter(Book::isAvailable).count();
        long borrowedCount = books.stream().filter(Book::isBorrowed).count();
        
        result.append("<div style='margin-bottom: 20px;'>");
        result.append("<h2>Statistics</h2>");
        result.append("<p>Available books: ").append(availableCount).append("</p>");
        result.append("<p>Borrowed books: ").append(borrowedCount).append("</p>");
        result.append("</div>");
        
        // Book table
        result.append("<table border='1'>");
        result.append("<tr>")
              .append("<th>ID</th>")
              .append("<th>Name</th>")
              .append("<th>Author</th>")
              .append("<th>Price</th>")
              .append("<th>Status</th>")
              .append("<th>Borrowed For Days</th>")
              .append("<th>Available</th>")
              .append("</tr>");
        
        for (Book book : books) {
            result.append("<tr>")
                  .append("<td>").append(book.getId()).append("</td>")
                  .append("<td>").append(book.getName()).append("</td>")
                  .append("<td>").append(book.getAuthor()).append("</td>")
                  .append("<td>").append(book.getPrice()).append("</td>")
                  .append("<td>").append(book.getStatus()).append("</td>")
                  .append("<td>").append(book.getBorrowedForDays()).append("</td>")
                  .append("<td>").append(book.isAvailable() ? "Yes" : "No").append("</td>")
                  .append("</tr>");
        }
        
        result.append("</table>");
        return result.toString();
    }
}