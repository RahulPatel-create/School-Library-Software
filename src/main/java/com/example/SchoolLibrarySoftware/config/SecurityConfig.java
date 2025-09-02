package com.example.SchoolLibrarySoftware.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configuration.WebSecurityConfigurerAdapter;
import org.springframework.security.web.util.matcher.AntPathRequestMatcher;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.AuthenticationEntryPoint;

@Configuration
@EnableWebSecurity
public class SecurityConfig extends WebSecurityConfigurerAdapter {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
    
    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http
            .csrf().disable()
            .authorizeRequests()
                // Public endpoints (including our custom login controllers)
                .antMatchers("/login", "/register", "/css/**", "/js/**", "/images/**").permitAll()
                // General authenticated pages
                .antMatchers("/", "/browse-books", "/find-book", "/borrowed-books", "/borrow-book").authenticated()
                // User & report management (admin or staff)
                .antMatchers("/users", "/add-user", "/reports").hasAnyRole("ADMIN","STAFF")
                // Admin utilities strictly admin
                .antMatchers("/admin/utils/**").hasRole("ADMIN")
                // User API management
                .antMatchers("/api/users", "/api/users/*").hasAnyRole("ADMIN","STAFF")
                .antMatchers("/api/users/**/block", "/api/users/**/unblock").hasRole("ADMIN")
                // Self profile endpoints
                .antMatchers("/api/profile/**").authenticated()
                // Books management (admin/staff) & borrowed book admin endpoints
                .antMatchers("/add-book", "/books/**", "/api/books/**", "/api/borrowed-books/**").hasAnyRole("ADMIN","STAFF")
                // Student self-borrow endpoint (any authenticated user)
                .antMatchers("/api/self/borrow").authenticated()
                .antMatchers("/api/self/return/**").authenticated()
                // Anything else
                .anyRequest().authenticated()
            .and()
            // Disable Spring Security's default form login since we handle auth manually in controllers
            .formLogin().disable()
            .logout()
                .logoutRequestMatcher(new AntPathRequestMatcher("/logout"))
                .logoutSuccessUrl("/login?logout=true")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
            .and()
            .exceptionHandling()
                // Redirect unauthenticated access attempts to our custom login page
                .authenticationEntryPoint(authenticationEntryPoint());
    }

    @Bean
    public AuthenticationEntryPoint authenticationEntryPoint() {
        return (request, response, authException) -> response.sendRedirect(request.getContextPath() + "/login");
    }
}