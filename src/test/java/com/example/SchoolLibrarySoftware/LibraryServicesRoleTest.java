package com.example.SchoolLibrarySoftware;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
class LibraryServicesRoleTest {

    @Autowired
    private LibraryServices libraryServices;

    @Test
    void saveAndRetrieveStudentAndStaff() {
        User student = new User("Stud One","stud1@example.com",User.ROLE_STUDENT,null,"CS", "pass123");
        User staff = new User("Staff One","staff1@example.com",User.ROLE_STAFF,"Library",null, "pass123");
        libraryServices.saveUser(student);
        libraryServices.saveUser(staff);

        User fetchedStudent = libraryServices.getUserByEmail("stud1@example.com");
        User fetchedStaff = libraryServices.getUserByEmail("staff1@example.com");

        assertNotNull(fetchedStudent);
        assertEquals(User.ROLE_STUDENT, fetchedStudent.getRole());
        assertNotNull(fetchedStaff);
        assertEquals(User.ROLE_STAFF, fetchedStaff.getRole());
    }
}
