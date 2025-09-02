package com.example.SchoolLibrarySoftware.controller;

import javax.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Value;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.example.SchoolLibrarySoftware.entity.User;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import java.util.Collections;

/**
 * Legacy static admin login (in-memory, not persisted). Intended ONLY as an emergency
 * fallback when no database ADMIN account exists yet. Consider disabling or removing
 * this controller in production for security hardening.
 *
 * Hardcoded credentials (change via code deployment): adminUser / Static@123
 */
@Controller
public class AdminLoginController {

    private static final Logger log = LoggerFactory.getLogger(AdminLoginController.class);
    // Support multiple static admins via parallel arrays (index aligned)
    private static final String[] STATIC_ADMIN_USERNAMES = { "adminUser" };
    private static final String[] STATIC_ADMIN_PASSWORDS = { "Static@123" }; // Plain since no persistence

    // Configurable (application.properties or --static.admin.block-if-db-admin=true)
    @Value("${static.admin.block-if-db-admin:false}")
    private boolean blockIfDbAdminExists;

    @GetMapping("/admin-login")
    public String adminLoginPage() {
        return "admin-login";
    }

    @PostMapping("/admin-login")
    public String doAdminLogin(@RequestParam String username,
                               @RequestParam String password,
                               HttpSession session,
                               Model model) {
    if (blockIfDbAdminExists) {
            try {
                com.example.SchoolLibrarySoftware.repo.UserRepository repo =
                    org.springframework.web.context.support.WebApplicationContextUtils
                        .getRequiredWebApplicationContext(session.getServletContext())
                        .getBean(com.example.SchoolLibrarySoftware.repo.UserRepository.class);
                boolean hasDbAdmin = repo.findByRole("ADMIN").stream().findAny().isPresent();
                if (hasDbAdmin) {
            log.warn("Static admin login denied because DB admin exists (set static.admin.block-if-db-admin=false to allow)");
                    model.addAttribute("error", true);
                    return "admin-login";
                }
            } catch (Exception e) {
                log.debug("DB admin existence check failed (allowing static admin fallback). Cause: {}", e.getMessage());
            }
        }
        // Basic safety: ensure arrays stay aligned
        if (STATIC_ADMIN_USERNAMES.length != STATIC_ADMIN_PASSWORDS.length) {
            log.error("Static admin arrays length mismatch: usernames={}, passwords={}", STATIC_ADMIN_USERNAMES.length, STATIC_ADMIN_PASSWORDS.length);
            model.addAttribute("error", true);
            return "admin-login";
        }

        int matchIndex = -1;
        for (int i = 0; i < STATIC_ADMIN_USERNAMES.length; i++) {
            if (STATIC_ADMIN_USERNAMES[i].equals(username)) {
                matchIndex = i;
                break;
            }
        }

        if (matchIndex >= 0 && STATIC_ADMIN_PASSWORDS[matchIndex].equals(password)) {
            // Create lightweight User object (not persisted)
            User u = new User();
            u.setName("Static Admin");
            u.setEmail(STATIC_ADMIN_USERNAMES[matchIndex] + "@static-admin.local");
            u.setRole(User.ROLE_ADMIN);
            u.setPassword("(static)");
            session.setAttribute("user", u);
            session.setAttribute("userName", u.getName());
            session.setAttribute("userRole", u.getRole());
        session.setAttribute("userId", -1); // sentinel id

        // Register authentication with Spring Security
        SimpleGrantedAuthority authority = new SimpleGrantedAuthority("ROLE_" + u.getRole());
        UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
            u.getEmail(), null, Collections.singletonList(authority));
        SecurityContextHolder.getContext().setAuthentication(auth);

        log.info("Static admin logged in");
            return "redirect:/";
        }
        model.addAttribute("error", true);
        return "admin-login";
    }
}
