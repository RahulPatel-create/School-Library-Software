package com.example.SchoolLibrarySoftware;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ProfileSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private LibraryServices libraryServices;

    @BeforeEach
    void setupUsers(){
        if(libraryServices.getUserByEmail("stud2@example.com") == null) {
            libraryServices.saveUser(new User("Stud Two","stud2@example.com",User.ROLE_STUDENT,null,"CS","pass123"));
        }
        if(libraryServices.getUserByEmail("staff2@example.com") == null) {
            libraryServices.saveUser(new User("Staff Two","staff2@example.com",User.ROLE_STAFF,"Library",null,"pass123"));
        }
    }

    @Test
    @WithMockUser(username="stud2@example.com", roles={"STUDENT"})
    void studentCanAccessOwnProfileButNotUsersApi() throws Exception {
        mockMvc.perform(get("/api/profile"))
                .andExpect(status().isOk());
        mockMvc.perform(put("/api/profile")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"name\":\"Updated Student\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Updated Student"));
        mockMvc.perform(get("/api/users"))
                .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(username="staff2@example.com", roles={"STAFF"})
    void staffCanAccessUsersApi() throws Exception {
        mockMvc.perform(get("/api/users"))
                .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(username="stud2@example.com", roles={"STUDENT"})
    void studentCanChangePasswordWithCorrectCurrent() throws Exception {
        // ensure baseline user has known password
        User u = libraryServices.getUserByEmail("stud2@example.com");
        if(u == null) {
            u = libraryServices.saveUser(new User("Stud Two","stud2@example.com",User.ROLE_STUDENT,null,"CS","pass123"));
        }
        mockMvc.perform(post("/api/profile/change-password")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"currentPassword\":\"pass123\",\"newPassword\":\"newPass789\",\"confirmPassword\":\"newPass789\"}"))
            .andExpect(status().isOk());
        // old password should fail, new should succeed
        org.junit.jupiter.api.Assertions.assertNull(libraryServices.authenticateUser("stud2@example.com","pass123","STUDENT"));
        org.junit.jupiter.api.Assertions.assertNotNull(libraryServices.authenticateUser("stud2@example.com","newPass789","STUDENT"));
    }

    @Test
    @WithMockUser(username="stud2@example.com", roles={"STUDENT"})
    void studentChangePasswordFailsWithWrongCurrent() throws Exception {
        User u = libraryServices.getUserByEmail("stud2@example.com");
        if(u == null) {
            u = libraryServices.saveUser(new User("Stud Two","stud2@example.com",User.ROLE_STUDENT,null,"CS","pass123"));
        }
        mockMvc.perform(post("/api/profile/change-password")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"currentPassword\":\"wrong\",\"newPassword\":\"newPass789\",\"confirmPassword\":\"newPass789\"}"))
            .andExpect(status().isForbidden());
    // We only assert forbidden; password remains unchanged implicitly.
    }
}
