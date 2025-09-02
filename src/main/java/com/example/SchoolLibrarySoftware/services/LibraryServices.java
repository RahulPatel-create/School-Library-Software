package com.example.SchoolLibrarySoftware.services;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.repo.BookRepository;
import com.example.SchoolLibrarySoftware.repo.UserRepository;
import com.example.SchoolLibrarySoftware.repo.BorrowedBooksRepository;

import java.util.List;
import java.time.LocalDate;
import java.util.stream.Collectors;

@Service
public class LibraryServices {
	
    private static final Logger logger = LoggerFactory.getLogger(LibraryServices.class);
	
    private final BookRepository bookRepository;
    private final UserRepository userRepository;
    private final BorrowedBooksRepository borrowedBooksRepository;
    private final PasswordEncoder passwordEncoder;

    public LibraryServices(BookRepository bookRepository, UserRepository userRepository, 
                        BorrowedBooksRepository borrowedBooksRepository,
                        PasswordEncoder passwordEncoder) {
        this.bookRepository = bookRepository;
        this.userRepository = userRepository;
        this.borrowedBooksRepository = borrowedBooksRepository;
        this.passwordEncoder = passwordEncoder;
    }
    
    // Repository getters for direct access when needed
    public BookRepository getBookRepository() {
        return bookRepository;
    }
    
    public UserRepository getUserRepository() {
        return userRepository;
    }
    
    public BorrowedBooksRepository getBorrowedBooksRepository() {
        return borrowedBooksRepository;
    }
	
    // Book Management Methods
    public List<Book> getAllBooks() {
        return bookRepository.findAll();
    }
 
    public Book saveBook(Book book) {
        return bookRepository.save(book);
    }
 
    public Book getBookById(int id) {
        return bookRepository.findById(id).orElse(null);
    }
	
    public void deleteBook(int id) {
        bookRepository.deleteById(id);
    }
	
    // User Management Methods
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }
	
    public User saveUser(User user) {
        // Hash the password before saving using BCrypt only
        if (user.getPassword() != null && !user.getPassword().isEmpty()) {
            user.setPassword(passwordEncoder.encode(user.getPassword()));
        }
        return userRepository.save(user);
    }
	
    /**
     * Save a user with control over password hashing
     * 
     * @param user The user to save
     * @param isPasswordChanged Flag indicating if the password needs hashing (true) or is already hashed (false)
     * @return The saved user entity
     */
    public User saveUser(User user, boolean isPasswordChanged) {
        // Only hash the password if it was changed
        if (isPasswordChanged && user.getPassword() != null && !user.getPassword().isEmpty()) {
            logger.info("Hashing new password for user ID: {}", user.getId());
            user.setPassword(passwordEncoder.encode(user.getPassword()));
        } else {
            logger.info("Keeping existing password hash for user ID: {}", user.getId());
            // Password is already hashed or empty, keep as is
        }
        return userRepository.save(user);
    }
	
    public User getUserById(int id) {
        return userRepository.findById(id).orElse(null);
    }
	
    public User getUserByEmail(String email) {
        return userRepository.findByEmail(email);
    }
	
    public void deleteUser(int id) {
        userRepository.deleteById(id);
    }
	
    // Additional User Methods by Role
    public List<User> getUsersByRole(String role) {
        return userRepository.findAll().stream()
            .filter(user -> role.equalsIgnoreCase(user.getRole()))
            .collect(Collectors.toList());
    }
	
    public List<User> getStudents() {
        return getUsersByRole(User.ROLE_STUDENT);
    }
	
    // Staff includes any non-student privileged users in simplified schema
    public List<User> getStaff() { return getUsersByRole(User.ROLE_STAFF); }
	
    // Borrowed Books Management Methods
    public List<Borrowed_Books> getAllBorrowedBooks() {
        return borrowedBooksRepository.findAll();
    }
	
    public Borrowed_Books saveBorrowedBook(Borrowed_Books borrowedBook) {
        // Save the borrowed book record
        Borrowed_Books savedBorrowedBook = borrowedBooksRepository.save(borrowedBook);
        // Also save the book entity if present (to persist status changes)
        if (borrowedBook.getBook() != null) {
            bookRepository.save(borrowedBook.getBook());
        }
        return savedBorrowedBook;
    }

    // Placeholder for future Cloudinary integration
    public Book attachCover(Book book, String coverUrl, String publicId) {
        book.setCoverUrl(coverUrl);
        book.setCoverPublicId(publicId);
        return saveBook(book);
    }
	
    public Borrowed_Books getBorrowedBookById(int id) {
        return borrowedBooksRepository.findById(id).orElse(null);
    }
	
    public void deleteBorrowedBook(int id) {
        borrowedBooksRepository.deleteById(id);
    }
	
    // Borrow a book (creates new borrowed record)
    public Borrowed_Books borrowBook(int userId, int bookId, int borrowDays) {
        User user = getUserById(userId);
        Book book = getBookById(bookId);
		
        if (user != null && book != null && book.isAvailable()) {
            // Update book status to borrowed
            book.markAsBorrowed(borrowDays);
            saveBook(book);
			
            // Create borrowed record
            Borrowed_Books borrowedBook = new Borrowed_Books();
            borrowedBook.setUser(user);
            borrowedBook.setBook(book);
            borrowedBook.setBorrowedDate(LocalDate.now());
            borrowedBook.setDueDate(LocalDate.now().plusDays(borrowDays));
            borrowedBook.setStatus(Borrowed_Books.STATUS_BORROWED);
			
            return saveBorrowedBook(borrowedBook);
        }
        return null; // Book not available or user/book not found
    }
	
    // Return a book (updates borrowed record and book status)
    public Borrowed_Books returnBook(int borrowedBookId) {
        Borrowed_Books borrowedBook = getBorrowedBookById(borrowedBookId);
		
        if (borrowedBook != null && borrowedBook.isActive()) {
            // Update borrowed record
            borrowedBook.setReturnDate(LocalDate.now());
            borrowedBook.setStatus(Borrowed_Books.STATUS_RETURNED);
			
            // Update book status to available
            Book book = borrowedBook.getBook();
            book.markAsAvailable();
            saveBook(book);
			
            return saveBorrowedBook(borrowedBook);
        }
        return null; // Already returned or not found
    }
	
    // Get borrowed books by user
    public List<Borrowed_Books> getBorrowedBooksByUser(int userId) {
        return borrowedBooksRepository.findAll().stream()
            .filter(bb -> bb.getUser().getId() == userId)
            .collect(Collectors.toList());
    }

    // Safe variant for optional user (returns empty list if user null)
    public List<Borrowed_Books> getBorrowedBooksByCurrentUserOrEmpty(User user) {
        if (user == null) return java.util.Collections.emptyList();
        return getBorrowedBooksByUser(user.getId());
    }
	
    // Get currently borrowed books (not returned)
    public List<Borrowed_Books> getCurrentlyBorrowedBooks() {
        return borrowedBooksRepository.findAll().stream()
            .filter(Borrowed_Books::isActive)
            .collect(Collectors.toList());
    }
	
    // Get overdue books
    public List<Borrowed_Books> getOverdueBooks() {
        return borrowedBooksRepository.findAll().stream()
            .filter(Borrowed_Books::isOverdue)
            .collect(Collectors.toList());
    }
	
    // Get books returned
    public List<Borrowed_Books> getReturnedBooks() {
        return borrowedBooksRepository.findAll().stream()
            .filter(Borrowed_Books::isReturned)
            .collect(Collectors.toList());
    }
	
    // Update overdue status for books past due date
    public void updateOverdueStatus() {
        LocalDate today = LocalDate.now();
        List<Borrowed_Books> borrowedBooks = getCurrentlyBorrowedBooks();
		
        for (Borrowed_Books bb : borrowedBooks) {
            if (bb.getDueDate().isBefore(today)) {
                bb.setStatus(Borrowed_Books.STATUS_OVERDUE);
                saveBorrowedBook(bb);
            }
        }
    }

    // Authentication Method for Login
    public User authenticateUser(String email, String password, String role) {
        logger.info("Authentication attempt - Email: {}, Role: {}", email, role);
		
        User user = userRepository.findByEmail(email);
		
        if (user == null) {
            // No user found with this email
            logger.error("Authentication failed: No user found with email {}", email);
            return null;
        }

        // Blocked check (students & staff). Admins can't be blocked currently.
        if (user.isBlocked()) {
            logger.warn("Authentication blocked for user {} (id={})", email, user.getId());
            return null; // treat as failed auth
        }
		
        // Log the stored user information for debugging
        logger.info("User found: ID={}, Name={}, Role={}, PasswordLength={}", 
				user.getId(), user.getName(), user.getRole(), 
				(user.getPassword() != null ? user.getPassword().length() : "null"));
		
        if (!role.equalsIgnoreCase(user.getRole())) {
            // Role doesn't match
            logger.error("Authentication failed: Role mismatch for user {}. Expected: {}, Actual: {}", 
					email, role, user.getRole());
            return null;
        }
		
        // Verify password using ONLY BCrypt
        boolean passwordMatches = false;
        try {
            logger.debug("Attempting password verification with BCrypt encoder");
            passwordMatches = passwordEncoder.matches(password, user.getPassword());
            logger.info("BCrypt password verification result: {}", passwordMatches);
        } catch (Exception e) {
            logger.error("Password verification exception: {}", e.getMessage(), e);
        }
		
        if (passwordMatches) {
            logger.info("Authentication successful for user {}", email);
            return user;
        } else {
            logger.error("Authentication failed: Password mismatch for user {}", email);
            logger.debug("Password characteristics - Length: {}, First char: {}", 
					password.length(),
					!password.isEmpty() ? password.charAt(0) : "empty");
            return null;
        }
    }
}