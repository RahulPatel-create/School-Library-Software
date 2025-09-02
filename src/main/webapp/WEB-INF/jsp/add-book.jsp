<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Book - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-plus-circle"></i> Add New Book</h1>
            <p>Add a new book to your library collection</p>
        </div>

        <div class="form-container fade-in">
            <form id="addBookForm" enctype="multipart/form-data">
                <div class="form-group">
                    <label for="name"><i class="fas fa-heading"></i> Book Name</label>
                    <input type="text" id="name" name="name" class="form-control" required 
                           placeholder="Enter the book name">
                </div>

                <div class="form-group">
                    <label for="author"><i class="fas fa-user-edit"></i> Author</label>
                    <input type="text" id="author" name="author" class="form-control" required 
                           placeholder="Enter the author's name">
                </div>

                <div class="form-group">
                    <label for="price"><i class="fas fa-dollar-sign"></i> Price</label>
                    <input type="number" id="price" name="price" class="form-control" required 
                           min="0" step="0.01" placeholder="Enter book price">
                </div>

                <div class="form-group">
                    <label for="status"><i class="fas fa-info-circle"></i> Status</label>
                    <select id="status" name="status" class="form-control" required>
                        <option value="available">Available</option>
                        <option value="maintenance">Under Maintenance</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="borrowedForDays"><i class="fas fa-calendar"></i> Borrowed For Days</label>
                    <input type="number" id="borrowedForDays" name="borrowedForDays" class="form-control" 
                           min="0" value="0" placeholder="Default: 0 (for available books)">
                    <small style="color: #666;">Leave at 0 for available books</small>
                </div>

                <div class="form-group">
                    <label for="cover"><i class="fas fa-image"></i> Cover Image</label>
                    <input type="file" id="cover" name="cover" accept="image/*" class="form-control" />
                    <small style="color:#666;">Optional. JPG, PNG, WEBP.</small>
                </div>

                <div style="display: flex; gap: 1rem; justify-content: center; margin-top: 2rem;">
                    <button type="submit" class="btn">
                        <i class="fas fa-plus-circle"></i> Add Book
                    </button>
                    <a href="${pageContext.request.contextPath}/books" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Books
                    </a>
                </div>
            </form>
        </div>
    </div>

    <script>
        document.getElementById('addBookForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            const formEl = this;
            const formData = new FormData(formEl);
            // Fallback: if backend not updated yet to accept multipart, do JSON.
            try {
                const response = await fetch('/books/save-with-cover', {
                    method: 'POST',
                    body: formData
                });
                if (response.redirected) {
                    window.location.href = response.url;
                    return;
                }
                if (response.ok) {
                    alert('Book added successfully!');
                    formEl.reset();
                    window.location.href='${pageContext.request.contextPath}/books';
                } else {
                    const text = await response.text();
                    alert('Error adding book: ' + text);
                }
            } catch(err) {
                console.warn('Multipart upload failed, falling back to JSON', err);
                const jsonPayload = {
                    name: formData.get('name'),
                    author: formData.get('author'),
                    price: parseFloat(formData.get('price')) || null,
                    status: formData.get('status'),
                    borrowedForDays: parseInt(formData.get('borrowedForDays')) || 0
                };
                try {
                    const r2 = await fetch('/api/books', { method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify(jsonPayload)});
                    if (r2.ok) {
                        alert('Book added (no cover).');
                        formEl.reset();
                        window.location.href='${pageContext.request.contextPath}/books';
                    } else {
                        alert('Error adding book.');
                    }
                } catch(inner) {
                    alert('Book would be added. Data: ' + JSON.stringify(jsonPayload));
                }
            }
        });
    </script>
</body>
</html>