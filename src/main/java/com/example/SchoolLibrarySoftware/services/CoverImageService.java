package com.example.SchoolLibrarySoftware.services;

import java.io.IOException;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import com.example.SchoolLibrarySoftware.entity.Book;

@Service
public class CoverImageService {
    private static final Logger log = LoggerFactory.getLogger(CoverImageService.class);
    private final Cloudinary cloudinary;
    private final LibraryServices libraryServices;

    public CoverImageService(Cloudinary cloudinary, LibraryServices libraryServices) {
        this.cloudinary = cloudinary;
        this.libraryServices = libraryServices;
    }

    public Book uploadAndAttach(Book book, MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) {
            log.debug("uploadAndAttach: file null or empty; saving book without image");
            return libraryServices.saveBook(book);
        }
        // Cloud name check to avoid runtime error when credentials absent
    String cloudNameVal = cloudinary.config.cloudName;
    if (cloudNameVal == null || cloudNameVal.trim().isEmpty()) {
            log.warn("Skipping Cloudinary upload: cloud_name not configured");
            return libraryServices.saveBook(book);
        }
        Map<?,?> result = cloudinary.uploader().upload(file.getBytes(), ObjectUtils.emptyMap());
        log.debug("Cloudinary upload result keys: {}", result.keySet());
        Object url = result.get("secure_url");
        Object publicId = result.get("public_id");
        if (url != null) book.setCoverUrl(url.toString());
        if (publicId != null) book.setCoverPublicId(publicId.toString());
        log.info("Uploaded cover image for book '{}': {}", book.getName(), publicId);
        log.debug("Book about to save with coverUrl={}, coverPublicId={}", book.getCoverUrl(), book.getCoverPublicId());
        return libraryServices.saveBook(book);
    }

    public void deleteCoverIfPresent(Book book) {
        if (book == null) return;
        if (book.getCoverPublicId() == null || book.getCoverPublicId().isEmpty()) return;
        try {
            cloudinary.uploader().destroy(book.getCoverPublicId(), ObjectUtils.emptyMap());
            log.info("Deleted cover image {} for book {}", book.getCoverPublicId(), book.getId());
        } catch (Exception e) {
            log.warn("Failed to delete cover image {}: {}", book.getCoverPublicId(), e.getMessage());
        }
    }
}