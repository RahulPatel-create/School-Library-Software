package com.example.SchoolLibrarySoftware.controller;

import javax.servlet.http.HttpSession;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.example.SchoolLibrarySoftware.services.LibraryServices;
import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;

/**
 * View Controller for handling JSP page rendering
 */
@Controller
public class ViewController {

    private static final Logger logger = LoggerFactory.getLogger(ViewController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public ViewController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }
    
    /**
     * Check if user is authenticated
     */
    private boolean isAuthenticated(HttpSession session) {
        return session.getAttribute("user") != null || session.getAttribute("userName") != null;
    }

    /**
     * Determine if current session user has STAFF role.
     */
    private boolean isStaff(HttpSession session) {
        Object userObj = session.getAttribute("user");
        if (userObj instanceof User) {
            String role = ((User) userObj).getRole();
            return User.ROLE_STAFF.equals(role) || User.ROLE_ADMIN.equals(role);
        }
        return false;
    }

    /**
     * Home page
     */
    @GetMapping("/")
    public String home(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        // Decide landing page based on role: students get simplified dashboard
        Object userObj = session.getAttribute("user");
        if (userObj instanceof User) {
            User u = (User) userObj;
            if (User.ROLE_STUDENT.equalsIgnoreCase(u.getRole())) {
                prepareStudentDashboard(model, u);
                return "student-home";
            }
        }
        model.addAttribute("message", "Welcome to School Library Management System");
        return "index"; // staff & admin dashboard
    }

    /**
     * Explicit dashboard route for staff/admin to avoid ambiguity and future rewrites.
     */
    @GetMapping("/dashboard")
    public String staffDashboard(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        if (!isStaff(session)) {
            return "redirect:/"; // student already routed on root
        }
        model.addAttribute("message", "Staff Dashboard");
        return "index";
    }

    /**
     * Prepare data model for student dashboard.
     */
    private void prepareStudentDashboard(Model model, User user) {
        try {
            List<Borrowed_Books> active = libraryServices.getCurrentlyBorrowedBooks().stream()
                .filter(bb -> bb.getUser() != null && bb.getUser().getId() == user.getId())
                .collect(Collectors.toList());
            LocalDate today = LocalDate.now();
            List<Map<String,Object>> currentBorrowings = new ArrayList<>();
            for (Borrowed_Books bb : active) {
                Map<String,Object> m = new HashMap<>();
                Book b = bb.getBook();
                m.put("bookTitle", b != null ? b.getName() : "(Unknown)");
                m.put("dueDate", bb.getDueDate());
                boolean overdue = bb.getDueDate() != null && bb.getDueDate().isBefore(today);
                boolean dueSoon = !overdue && bb.getDueDate() != null && ChronoUnit.DAYS.between(today, bb.getDueDate()) <= 3;
                m.put("overdue", overdue);
                m.put("dueSoon", dueSoon);
                if (overdue) {
                    long days = ChronoUnit.DAYS.between(bb.getDueDate(), today);
                    m.put("daysOverdue", days);
                }
                currentBorrowings.add(m);
            }
            model.addAttribute("currentBorrowings", currentBorrowings);
            // Simple suggestions: list first 5 available books not already borrowed by user
            List<String> borrowedNames = active.stream()
                .map(bb -> bb.getBook() != null ? bb.getBook().getName() : null)
                .filter(n -> n != null)
                .collect(Collectors.toList());
            List<Map<String,Object>> suggestions = libraryServices.getAllBooks().stream()
                .filter(b -> "available".equalsIgnoreCase(b.getStatus()))
                .filter(b -> !borrowedNames.contains(b.getName()))
                .limit(5)
                .map(b -> {
                    Map<String,Object> m = new HashMap<>();
                    m.put("title", b.getName());
                    m.put("author", b.getAuthor());
                    m.put("status", b.getStatus());
                    return m;
                }).collect(Collectors.toList());
            model.addAttribute("suggestedBooks", suggestions);
        } catch (Exception e) {
            logger.warn("Could not prepare student dashboard: {}", e.getMessage());
        }
    }

    /**
     * Users management page
     */
    @GetMapping("/users")
    public String usersPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
    if (!isStaff(session)) {
            return "redirect:/browse-books?denied=true";
        }
        
        model.addAttribute("users", libraryServices.getAllUsers());
        return "users";
    }

    /**
     * Add user page
     */
    @GetMapping("/add-user")
    public String addUserPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
    if (!isStaff(session)) {
            return "redirect:/browse-books?denied=true";
        }
        
        model.addAttribute("user", new User());
        return "add-user";
    }

    /**
     * Add book page
     */
    @GetMapping("/add-book")
    public String addBookPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
    if (!isStaff(session)) {
            return "redirect:/browse-books?denied=true";
        }
        
        model.addAttribute("book", new Book());
        return "add-book";
    }

    /**
     * Borrow book page
     */
    @GetMapping("/borrow-book")
    public String borrowBookPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        if (!isStaff(session)) {
            return "redirect:/find-book"; // students redirected to read-only find page
        }
        
        model.addAttribute("books", libraryServices.getAllBooks());
        model.addAttribute("users", libraryServices.getAllUsers());
        return "borrow-book";
    }

    /**
     * Student-friendly read-only book finder (available books only)
     */
    @GetMapping("/find-book")
    public String findBookPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        // Show only available books to simplify
        model.addAttribute("books", libraryServices.getAllBooks().stream().filter(Book::isAvailable).collect(java.util.stream.Collectors.toList()));
        return "find-book";
    }

    // Removed legacy borrowedBooksPageOld method (replaced by BorrowingWebController#borrowedBooksPage)

    // Removed obsolete /return-book page (handled via borrowed books management UI)

    /**
     * Reports page
     */
    @GetMapping("/reports")
    public String reportsPage(HttpSession session, Model model) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
    if (!isStaff(session)) {
            return "redirect:/browse-books?denied=true";
        }
        
        try {
            // Add basic counts
            model.addAttribute("totalBooks", libraryServices.getAllBooks().size());
            model.addAttribute("totalUsers", libraryServices.getAllUsers().size());
            
            // Add full collections for detailed reporting
            model.addAttribute("books", libraryServices.getAllBooks());
            model.addAttribute("users", libraryServices.getAllUsers());
            model.addAttribute("borrowedBooks", libraryServices.getAllBorrowedBooks());
            
            // Add specific collections for specialized reports
            model.addAttribute("activeBorrowings", libraryServices.getCurrentlyBorrowedBooks());
            model.addAttribute("overdueBooks", libraryServices.getOverdueBooks());
            model.addAttribute("returnedBooks", libraryServices.getReturnedBooks());
            
            // Generate popular books report (top 5 most borrowed books)
            List<Book> allBooks = libraryServices.getAllBooks();
            List<Borrowed_Books> allBorrowings = libraryServices.getAllBorrowedBooks();
            
            // Create a map to count borrowings per book
            Map<Integer, Integer> bookBorrowCounts = new HashMap<>();
            Map<Integer, Book> bookMap = new HashMap<>();
            
            // Build the book map for quick lookup
            for (Book book : allBooks) {
                bookMap.put(book.getId(), book);
                bookBorrowCounts.put(book.getId(), 0); // Initialize with zero
            }
            
            // Count the borrowings for each book
            for (Borrowed_Books borrowing : allBorrowings) {
                Book book = borrowing.getBook();
                if (book != null) {
                    int bookId = book.getId();
                    bookBorrowCounts.put(bookId, bookBorrowCounts.getOrDefault(bookId, 0) + 1);
                }
            }
            
            // Create a list of books with borrow counts
            List<Map<String, Object>> popularBooks = new ArrayList<>();
            bookBorrowCounts.forEach((bookId, count) -> {
                if (count > 0 && bookMap.containsKey(bookId)) {
                    Book book = bookMap.get(bookId);
                    Map<String, Object> bookData = new HashMap<>();
                    bookData.put("id", book.getId());
                    bookData.put("title", book.getName());
                    bookData.put("author", book.getAuthor());
                    bookData.put("borrowCount", count);
                    popularBooks.add(bookData);
                }
            });
            
            // Sort by borrow count (descending) and limit to top 5
            popularBooks.sort((a, b) -> Integer.compare((Integer)b.get("borrowCount"), (Integer)a.get("borrowCount")));
            List<Map<String, Object>> topBooks = popularBooks.stream().limit(5).collect(Collectors.toList());
            model.addAttribute("popularBooks", topBooks);
            
            // Generate active users report (users who borrow the most)
            Map<Integer, Integer> userBorrowCounts = new HashMap<>();
            Map<Integer, User> userMap = new HashMap<>();
            
            // Build user map for lookup
            for (User user : libraryServices.getAllUsers()) {
                userMap.put(user.getId(), user);
                userBorrowCounts.put(user.getId(), 0);
            }
            
            // Count borrowings per user
            for (Borrowed_Books borrowing : allBorrowings) {
                User user = borrowing.getUser();
                if (user != null) {
                    int userId = user.getId();
                    userBorrowCounts.put(userId, userBorrowCounts.getOrDefault(userId, 0) + 1);
                }
            }
            
            // Create list of active users
            List<Map<String, Object>> activeUsers = new ArrayList<>();
            userBorrowCounts.forEach((userId, count) -> {
                if (count > 0 && userMap.containsKey(userId)) {
                    User user = userMap.get(userId);
                    Map<String, Object> userData = new HashMap<>();
                    userData.put("id", user.getId());
                    userData.put("name", user.getName());
                    userData.put("role", user.getRole());
                    userData.put("borrowCount", count);
                    activeUsers.add(userData);
                }
            });
            
            // Sort by borrow count (descending) and limit to top 5
            activeUsers.sort((a, b) -> Integer.compare((Integer)b.get("borrowCount"), (Integer)a.get("borrowCount")));
            List<Map<String, Object>> topUsers = activeUsers.stream().limit(5).collect(Collectors.toList());
            model.addAttribute("activeUsers", topUsers);
            
            // Format overdue books for easier display
            List<Map<String, Object>> formattedOverdueBooks = new ArrayList<>();
            LocalDate today = LocalDate.now();
            
            for (Borrowed_Books overdue : libraryServices.getOverdueBooks()) {
                Map<String, Object> overdueData = new HashMap<>();
                
                Book book = overdue.getBook();
                User user = overdue.getUser();
                LocalDate dueDate = overdue.getDueDate();
                
                if (book != null && user != null && dueDate != null) {
                    overdueData.put("book", book);
                    overdueData.put("user", user);
                    overdueData.put("dueDate", dueDate);
                    
                    // Calculate days overdue
                    long daysOverdue = ChronoUnit.DAYS.between(dueDate, today);
                    overdueData.put("daysOverdue", daysOverdue);
                    
                    formattedOverdueBooks.add(overdueData);
                }
            }
            
            // Sort by days overdue (descending)
            formattedOverdueBooks.sort((a, b) -> Long.compare((Long)b.get("daysOverdue"), (Long)a.get("daysOverdue")));
            model.addAttribute("formattedOverdueBooks", formattedOverdueBooks);
            
            // Generate category distribution - group books by their categories
            // Note: This would require a Category field in Book entity
            // For this example, we'll create pseudo-categories based on book names
            Map<String, Map<String, Integer>> categories = new HashMap<>();
            
            for (Book book : allBooks) {
                // Generate a simple category from the first word of the book name
                String bookName = book.getName();
                String category = "Uncategorized";
                
                if (bookName != null && !bookName.isEmpty()) {
                    if (bookName.toLowerCase().contains("programming") || 
                        bookName.toLowerCase().contains("code") ||
                        bookName.toLowerCase().contains("java")) {
                        category = "Programming";
                    } else if (bookName.toLowerCase().contains("science") ||
                               bookName.toLowerCase().contains("physics") ||
                               bookName.toLowerCase().contains("chemistry")) {
                        category = "Science";
                    } else if (bookName.toLowerCase().contains("math") ||
                               bookName.toLowerCase().contains("calculus") ||
                               bookName.toLowerCase().contains("algebra")) {
                        category = "Mathematics";
                    } else if (bookName.toLowerCase().contains("history") ||
                               bookName.toLowerCase().contains("world") ||
                               bookName.toLowerCase().contains("ancient")) {
                        category = "History";
                    } else if (bookName.toLowerCase().contains("novel") ||
                               bookName.toLowerCase().contains("fiction") ||
                               bookName.toLowerCase().contains("story")) {
                        category = "Fiction";
                    }
                }
                
                // Initialize or update category counts
                if (!categories.containsKey(category)) {
                    categories.put(category, new HashMap<>());
                    categories.get(category).put("totalBooks", 0);
                    categories.get(category).put("availableBooks", 0);
                    categories.get(category).put("borrowedBooks", 0);
                }
                
                // Update counts
                Map<String, Integer> categoryCounts = categories.get(category);
                categoryCounts.put("totalBooks", categoryCounts.get("totalBooks") + 1);
                
                if ("available".equalsIgnoreCase(book.getStatus())) {
                    categoryCounts.put("availableBooks", categoryCounts.get("availableBooks") + 1);
                } else if ("borrowed".equalsIgnoreCase(book.getStatus())) {
                    categoryCounts.put("borrowedBooks", categoryCounts.get("borrowedBooks") + 1);
                }
            }
            
            // Format categories for the view
            List<Map<String, Object>> categoryList = new ArrayList<>();
            categories.forEach((categoryName, counts) -> {
                Map<String, Object> categoryData = new HashMap<>();
                categoryData.put("name", categoryName);
                categoryData.put("totalBooks", counts.get("totalBooks"));
                categoryData.put("availableBooks", counts.get("availableBooks"));
                categoryData.put("borrowedBooks", counts.get("borrowedBooks"));
                categoryList.add(categoryData);
            });
            
            // Sort by total books (descending)
            categoryList.sort((a, b) -> Integer.compare((Integer)b.get("totalBooks"), (Integer)a.get("totalBooks")));
            model.addAttribute("categories", categoryList);
            
            logger.info("Reports data prepared successfully");
        } catch (Exception e) {
            logger.error("Error preparing reports data: {}", e.getMessage(), e);
        }
        
        return "reports";
    }

    /**
     * Handle user creation
     */
    @PostMapping("/add-user")
    public String addUser(@RequestParam String name, 
                         @RequestParam String email,
                         @RequestParam String role,
                         @RequestParam String department,
                         @RequestParam String course,
                         Model model) {
        logger.info("Adding new user: {}, role: {}", email, role);
        User user = new User(name, email, role, department, course, "defaultPassword");
        libraryServices.saveUser(user);
        return "redirect:/users";
    }

    /**
     * Read-only browse page available to all authenticated users.
     * If access was denied to an admin-only page, a flag is shown.
     */
    @GetMapping("/browse-books")
    public String browseBooks(HttpSession session, Model model, @RequestParam(value = "denied", required = false) String denied) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        model.addAttribute("books", libraryServices.getAllBooks());
        if (denied != null) {
            model.addAttribute("accessDenied", true);
        }
        return "browse-books";
    }

    /**
     * Handle book creation
     */
    @PostMapping("/add-book")
    public String addBook(@RequestParam String name,
                         @RequestParam String author,
                         @RequestParam int price,
                         @RequestParam String status,
                         @RequestParam int borrowedForDays,
                         Model model) {
        logger.info("Adding new book: {}, author: {}", name, author);
        
        // Set default status if not provided
        if (status == null || status.isEmpty()) {
            status = Book.STATUS_AVAILABLE;
        }
        
        Book book = new Book(name, author, price, status, borrowedForDays);
        libraryServices.saveBook(book);
        return "redirect:/books";
    }

    /**
     * Registration page
     */
    @GetMapping("/register")
    public String showRegistrationPage() {
        return "registration";
    }

    /**
     * Profile page (front-end consuming /api/profile endpoints)
     */
    @GetMapping("/profile")
    public String profilePage(HttpSession session) {
        if (!isAuthenticated(session)) {
            return "redirect:/login";
        }
        return "profile";
    }
    
    /**
     * Process user registration
     */
    @PostMapping("/register")
    public String processRegistration(
            @RequestParam String name,
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam String confirmPassword,
            @RequestParam String role,
            @RequestParam(required = false) String department,
            @RequestParam(required = false) String course) {
        
        logger.info("Registration attempt for email: {}, role: {}", email, role);
        
        // Check if email already exists
        User existingUser = libraryServices.getUserByEmail(email);
        if (existingUser != null) {
            logger.warn("Registration failed: Email already exists: {}", email);
            return "redirect:/register?error=Email+already+exists";
        }
        
        // Validate passwords match
        if (!password.equals(confirmPassword)) {
            logger.warn("Registration failed: Passwords don't match for email: {}", email);
            return "redirect:/register?error=Passwords+do+not+match";
        }
        
        // Handle role-specific fields
        if (User.ROLE_STUDENT.equals(role)) {
            department = ""; // Set empty string instead of null for students
        } else if (User.ROLE_STAFF.equals(role)) {
            course = ""; // Staff have department only
        }
        
        // Create new user with plain password (will be hashed in the service layer)
        User user = new User(name, email, role, department, course, password);
        
        // Save the user - password will be hashed with BCrypt in the service layer
        try {
            libraryServices.saveUser(user);
            logger.info("Registration successful for user: {}", email);
            return "redirect:/login?registered=true";
        } catch (Exception e) {
            logger.error("Registration failed for user {}: {}", email, e.getMessage());
            return "redirect:/register?error=Registration+failed:+" + e.getMessage();
        }
    }
}
