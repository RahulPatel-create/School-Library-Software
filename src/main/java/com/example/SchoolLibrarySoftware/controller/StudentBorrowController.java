package com.example.SchoolLibrarySoftware.controller;

import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.dto.BorrowedBookDto;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.PathVariable;

import java.time.LocalDate;

/**
 * Student (self) borrow endpoint separated so it is NOT under the /api/borrowed-books/** role restriction.
 * Path: POST /api/self/borrow?bookId=123&borrowDays=14
 */
@RestController
public class StudentBorrowController {

    private static final Logger logger = LoggerFactory.getLogger(StudentBorrowController.class);
    private final LibraryServices libraryServices;

    @Autowired
    public StudentBorrowController(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    private User resolve(Authentication auth){
        if(auth==null) return null; String email = auth.getName(); if(email==null) return null;
        try { return libraryServices.getUserByEmail(email); } catch (Exception e){ return null; }
    }

    private BorrowedBookDto toDto(Borrowed_Books b){
        if(b==null) return null;
        return new BorrowedBookDto(
                b.getId(),
                b.getUser()!=null? b.getUser().getId():0,
                b.getUser()!=null? b.getUser().getName():null,
                b.getBook()!=null? b.getBook().getId():0,
                b.getBook()!=null? b.getBook().getName():null,
                b.getBorrowedDate(),
                b.getDueDate(),
                b.getReturnDate(),
                b.getStatus(),
                b.isOverdue()
        );
    }

    @PostMapping("/api/self/borrow")
    public ResponseEntity<BorrowedBookDto> selfBorrow(@RequestParam int bookId,
                                                      @RequestParam(name="borrowDays", defaultValue="14") int borrowDays,
                                                      Authentication auth){
        User me = resolve(auth);
        if(me==null) return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        if(borrowDays < 1) borrowDays = 1; if(borrowDays>60) borrowDays = 60;
        try {
            Book book = libraryServices.getBookById(bookId);
            if(book==null) return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            if(!book.isAvailable()) return ResponseEntity.status(HttpStatus.CONFLICT).build();
            Borrowed_Books rec = new Borrowed_Books();
            rec.setUser(me);
            rec.setBook(book);
            rec.setBorrowedDate(LocalDate.now());
            rec.setDueDate(LocalDate.now().plusDays(borrowDays));
            rec.setStatus(Borrowed_Books.STATUS_BORROWED);
            book.markAsBorrowed(borrowDays);
            Borrowed_Books saved = libraryServices.saveBorrowedBook(rec);
            logger.info("Student {} borrowed book {}", me.getEmail(), book.getId());
            return ResponseEntity.status(HttpStatus.CREATED).body(toDto(saved));
        } catch (Exception e){
            logger.error("Self borrow failure: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    @PutMapping("/api/self/return/{id}")
    public ResponseEntity<BorrowedBookDto> selfReturn(@PathVariable int id, Authentication auth){
        User me = resolve(auth);
        if(me==null) return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        try {
            Borrowed_Books rec = libraryServices.getBorrowedBookById(id);
            if(rec==null) return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            if(rec.getUser()==null || rec.getUser().getId()!=me.getId()) return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
            if(!Borrowed_Books.STATUS_BORROWED.equals(rec.getStatus())) return ResponseEntity.status(HttpStatus.CONFLICT).build();
            rec.setReturnDate(LocalDate.now());
            rec.setStatus(Borrowed_Books.STATUS_RETURNED);
            if(rec.getBook()!=null){
                rec.getBook().markAsAvailable();
                libraryServices.saveBook(rec.getBook());
            }
            Borrowed_Books saved = libraryServices.saveBorrowedBook(rec);
            return ResponseEntity.ok(toDto(saved));
        } catch (Exception e){
            logger.error("Self return failure: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
}