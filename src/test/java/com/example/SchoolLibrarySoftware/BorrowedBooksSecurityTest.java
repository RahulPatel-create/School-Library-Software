package com.example.SchoolLibrarySoftware;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.entity.Book;
import com.example.SchoolLibrarySoftware.entity.Borrowed_Books;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDate;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class BorrowedBooksSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private LibraryServices libraryServices;

    private int student2BorrowId;

    @BeforeEach
    void initData(){
        // Ensure users
        User s1 = libraryServices.getUserByEmail("studA@example.com");
        if (s1 == null) {
            s1 = libraryServices.saveUser(new User("Stud A","studA@example.com",User.ROLE_STUDENT,null,"CS","pass123"));
        }
        User s2 = libraryServices.getUserByEmail("studB@example.com");
        if (s2 == null) {
            s2 = libraryServices.saveUser(new User("Stud B","studB@example.com",User.ROLE_STUDENT,null,"CS","pass123"));
        }
        User staff = libraryServices.getUserByEmail("staffSec@example.com");
        if (staff == null) {
            staff = libraryServices.saveUser(new User("Staff Sec","staffSec@example.com",User.ROLE_STAFF,"Library",null,"pass123"));
        }
        // Ensure books
    Book b1 = libraryServices.getAllBooks().stream().filter(b->"Sec Test Book 1".equals(b.getName())).findFirst().orElse(null);
    if (b1 == null) { b1 = libraryServices.saveBook(new Book("Sec Test Book 1","Auth",0.0, Book.STATUS_AVAILABLE,0)); }
    Book b2 = libraryServices.getAllBooks().stream().filter(b->"Sec Test Book 2".equals(b.getName())).findFirst().orElse(null);
    if (b2 == null) { b2 = libraryServices.saveBook(new Book("Sec Test Book 2","Auth",0.0, Book.STATUS_AVAILABLE,0)); }

        // Create borrow records if not present (simple heuristic: create anew each time for isolation)
        Borrowed_Books bb1 = new Borrowed_Books();
        bb1.setUser(s1); bb1.setBook(b1); bb1.setBorrowedDate(LocalDate.now()); bb1.setDueDate(LocalDate.now().plusDays(7)); bb1.setStatus(Borrowed_Books.STATUS_BORROWED);
        bb1.getBook().markAsBorrowed(7); libraryServices.saveBook(bb1.getBook());
    bb1 = libraryServices.saveBorrowedBook(bb1);

        Borrowed_Books bb2 = new Borrowed_Books();
        bb2.setUser(s2); bb2.setBook(b2); bb2.setBorrowedDate(LocalDate.now()); bb2.setDueDate(LocalDate.now().plusDays(7)); bb2.setStatus(Borrowed_Books.STATUS_BORROWED);
        bb2.getBook().markAsBorrowed(7); libraryServices.saveBook(bb2.getBook());
        bb2 = libraryServices.saveBorrowedBook(bb2);
        student2BorrowId = bb2.getId();
    }

    @Test
    @WithMockUser(username="studA@example.com", roles={"STUDENT"})
    void studentCannotAccessAnotherBorrowRecord() throws Exception {
        mockMvc.perform(get("/api/borrowed-books/" + student2BorrowId))
                .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(username="staffSec@example.com", roles={"STAFF"})
    void staffCanSeeAllBorrowings() throws Exception {
        mockMvc.perform(get("/api/borrowed-books"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").exists())
                .andExpect(jsonPath("$[1].id").exists());
    }
}
