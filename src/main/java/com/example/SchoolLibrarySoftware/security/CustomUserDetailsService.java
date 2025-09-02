package com.example.SchoolLibrarySoftware.security;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.example.SchoolLibrarySoftware.entity.User;
import com.example.SchoolLibrarySoftware.services.LibraryServices;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final LibraryServices libraryServices;

    @Autowired
    public CustomUserDetailsService(LibraryServices libraryServices) {
        this.libraryServices = libraryServices;
    }

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        User user = libraryServices.getUserByEmail(email);
        if (user == null) {
            throw new UsernameNotFoundException("User not found: " + email);
        }
        return new CustomUserDetails(user);
    }
}
