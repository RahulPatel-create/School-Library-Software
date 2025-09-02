package com.example.SchoolLibrarySoftware.controller;

import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.stream.Collectors;

@Controller
public class BorrowingWebController {
    private static final Logger logger = LoggerFactory.getLogger(BorrowingWebController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public BorrowingWebController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    @GetMapping("/borrowed-books")
    public String borrowedBooksPage(HttpSession session, Model model) {
        if (session.getAttribute("user") == null && session.getAttribute("userName") == null) {
            return "redirect:/login";
        }
        User current = (User) session.getAttribute("user");
        List<Borrowed_Books> borrowedBooks;
        boolean isStaff = false;
        if (current != null) {
            String role = current.getRole();
            isStaff = User.ROLE_STAFF.equalsIgnoreCase(role) || User.ROLE_ADMIN.equalsIgnoreCase(role);
        }
        if (current != null && !isStaff) {
            // Student: only their own records
            borrowedBooks = libraryServices.getAllBorrowedBooks().stream()
                    .filter(bb -> bb.getUser() != null && bb.getUser().getId() == current.getId())
                    .collect(Collectors.toList());
        } else {
            // Staff/Admin: all records
            borrowedBooks = libraryServices.getAllBorrowedBooks();
        }
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM/dd/yyyy");
        borrowedBooks.forEach(record -> record.formatDates(formatter));
        model.addAttribute("borrowedBooks", borrowedBooks);
        model.addAttribute("activeBooks", borrowedBooks.stream().filter(Borrowed_Books::isActive).collect(Collectors.toList()));
        model.addAttribute("overdueBooks", borrowedBooks.stream().filter(Borrowed_Books::isOverdue).collect(Collectors.toList()));
        // Only supply full auxiliary lists to staff/admin; students don't need them
        if (isStaff) {
            model.addAttribute("books", libraryServices.getAllBooks());
            model.addAttribute("users", libraryServices.getAllUsers());
        }
        model.addAttribute("isStaffView", isStaff);
        return "borrowed-books";
    }

    @GetMapping("/borrow/new")
    public String borrowBookPage(HttpSession session, Model model) {
        if (!isStaff(session)) return "redirect:/borrowed-books?forbidden=true";
        model.addAttribute("books", libraryServices.getAllBooks().stream().filter(Book::isAvailable).collect(Collectors.toList()));
        model.addAttribute("users", libraryServices.getAllUsers());
        return "borrow-book";
    }

    @GetMapping("/borrow/return")
    public String returnBookPage(HttpSession session, Model model) {
        if (!isStaff(session)) return "redirect:/borrowed-books?forbidden=true";
        model.addAttribute("borrowedBooks", libraryServices.getAllBorrowedBooks().stream().filter(Borrowed_Books::isActive).collect(Collectors.toList()));
        return "return-book";
    }

    @PostMapping("/borrow/process")
    public String processBorrowBook(HttpSession session, @RequestParam int userId, @RequestParam int bookId, @RequestParam int borrowDays) {
        if (!isStaff(session)) return "redirect:/borrowed-books?forbidden=true";
        logger.info("Processing borrow request: Book {} for User {} for {} days", bookId, userId, borrowDays);
        try {
            User user = libraryServices.getUserById(userId);
            Book book = libraryServices.getBookById(bookId);
            if (user != null && book != null && book.isAvailable()) {
                libraryServices.borrowBook(userId, bookId, borrowDays);
                return "redirect:/borrow/manage?success=true";
            } else {
                return "redirect:/borrow/new?error=true";
            }
        } catch (Exception e) {
            logger.error("Error in borrow process: {}", e.getMessage());
            return "redirect:/borrow/new?error=true";
        }
    }

    @PostMapping("/borrow/return/process")
    public String processReturnBook(HttpSession session, @RequestParam int borrowedBookId) {
        if (!isStaff(session)) return "redirect:/borrowed-books?forbidden=true";
        logger.info("Processing return request for borrowed book: {}", borrowedBookId);
        try {
            Borrowed_Books result = libraryServices.getBorrowedBookById(borrowedBookId);
            if (result != null && result.getBook() != null) {
                result.getBook().markAsAvailable();
                libraryServices.saveBook(result.getBook());
                libraryServices.returnBook(borrowedBookId);
                return "redirect:/borrow/manage?returnSuccess=true";
            } else {
                return "redirect:/borrow/return?error=true";
            }
        } catch (Exception e) {
            logger.error("Error in return process: {}", e.getMessage());
            return "redirect:/borrow/return?error=true";
        }
    }
    // --- helper -----------------------------------------------------------
    private boolean isStaff(HttpSession session) {
        Object uObj = session.getAttribute("user");
        if (uObj instanceof User) {
            User u = (User) uObj;
            String role = u.getRole();
            return User.ROLE_STAFF.equalsIgnoreCase(role) || User.ROLE_ADMIN.equalsIgnoreCase(role);
        }
        return false;
    }
}