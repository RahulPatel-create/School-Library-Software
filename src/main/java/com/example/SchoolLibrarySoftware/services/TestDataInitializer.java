package com.example.SchoolLibrarySoftware.services;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.User;

/**
 * Creates initial test data when the application starts
 */
@Component
@org.springframework.context.annotation.Profile("dev")
public class TestDataInitializer implements CommandLineRunner {

    private static final Logger logger = LoggerFactory.getLogger(TestDataInitializer.class);
    private final LibraryServices libraryServices;

    public TestDataInitializer(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    @Override
    public void run(String... args) throws Exception {
        logger.info("Initializing test data...");
        createUsers();
        createBooks();
        logger.info("TestDataInitializer completed");
    }
    
    private void createUsers() {
        // Create staff user if it doesn't exist
        if (libraryServices.getUserByEmail("staff@example.com") == null) {
            User staff = new User(
                "Staff Member", 
                "staff@example.com", 
                User.ROLE_STAFF, 
                "Library", 
                null, 
                "staff123"
            );
            libraryServices.saveUser(staff);
            logger.info("Staff user created");
        } else {
            logger.info("Staff user already exists, skipping creation");
        }

        // Create admin user if it doesn't exist
        if (libraryServices.getUserByEmail("admin@example.com") == null) {
            User admin = new User(
                "Administrator",
                "admin@example.com",
                User.ROLE_ADMIN,
                "Administration",
                null,
                "admin123"
            );
            libraryServices.saveUser(admin);
            logger.info("Admin user created");
        } else {
            logger.info("Admin user already exists, skipping creation");
        }
        // Create student user if it doesn't exist
        if (libraryServices.getUserByEmail("rahul@example.com") == null) {
            User student = new User(
                "Rahul Patel", 
                "rahul@example.com", 
                User.ROLE_STUDENT, 
                "CS", 
                "B.Tech", 
                "student123"
            );
            libraryServices.saveUser(student);
            logger.info("Student user created");
        } else {
            logger.info("Student user already exists, skipping creation");
        }

    // (Removed distinct librarian/admin users in simplified role model)
    }
    
    private void createBooks() {
        // Create some sample books if none exist
        if (libraryServices.getAllBooks().isEmpty()) {
            logger.info("Creating sample books...");
            
            // Create fiction books
            createBook("The Great Gatsby", "F. Scott Fitzgerald", 12.99);
            createBook("To Kill a Mockingbird", "Harper Lee", 10.99);
            createBook("1984", "George Orwell", 9.99);
            
            // Create non-fiction books
            createBook("A Brief History of Time", "Stephen Hawking", 15.99);
            createBook("Sapiens", "Yuval Noah Harari", 14.99);
            
            // Create textbooks
            createBook("Introduction to Algorithms", "Thomas H. Cormen", 79.99);
            createBook("Computer Networks", "Andrew S. Tanenbaum", 69.99);
            createBook("Database System Concepts", "Abraham Silberschatz", 59.99);
            
            logger.info("Sample books created successfully");
        } else {
            logger.info("Books already exist, skipping creation");
        }
    }
    
    private void createBook(String name, String author, double price) {
        Book book = new Book(name, author, price, Book.STATUS_AVAILABLE, 0);
        libraryServices.saveBook(book);
        logger.debug("Created book: {}", name);
    }
}