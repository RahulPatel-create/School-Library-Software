package com.example.SchoolLibrarySoftware.controller;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.web.servlet.error.ErrorController;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestMapping;
import javax.servlet.http.HttpServletRequest;

/**
 * Custom error controller to override Whitelabel page and show user-friendly JSP.
 */
@Controller
public class ErrorControllerAdvice implements ErrorController {

    private static final Logger log = LoggerFactory.getLogger(ErrorControllerAdvice.class);

    @RequestMapping("/error")
    public String handleError(HttpServletRequest request, Model model) {
        Object status = request.getAttribute("javax.servlet.error.status_code");
        Object message = request.getAttribute("javax.servlet.error.message");
        Object exception = request.getAttribute("javax.servlet.error.exception");

        model.addAttribute("status", status);
        model.addAttribute("message", message);
        if (exception != null) {
            model.addAttribute("exception", exception.getClass().getSimpleName());
        }
        // Avoid dumping full stack trace in production; keep optional attribute if debug logging enabled.
        log.error("Error encountered: status={}, message={}, exception={}", status, message, exception);
        return "error"; // JSP name
    }
}