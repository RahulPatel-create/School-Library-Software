package com.example.SchoolLibrarySoftware.error;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.dao.EmptyResultDataAccessException;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

// Duplicate legacy handler retained for reference only. Not registered as @ControllerAdvice to avoid bean conflict.
class LegacyGlobalExceptionHandlerReference {

    private Map<String,Object> base(HttpStatus status){
        Map<String,Object> m = new HashMap<>();
        m.put("timestamp", Instant.now().toString());
        m.put("status", status.value());
        m.put("error", status.getReasonPhrase());
        return m;
    }

    // No active handler methods.
}
