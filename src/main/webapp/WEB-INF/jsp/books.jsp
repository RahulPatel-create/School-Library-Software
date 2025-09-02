<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Management - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

    <!-- Inline badge styles so status is visible even if site CSS doesn't define these -->
    <style>
        .badge { padding: .25rem .5rem; border-radius:.25rem; font-size:.85rem; display:inline-block; }
        .badge-available { background:#198754; color:#fff; }
        .badge-borrowed  { background:#0d6efd;   color:#fff; }
        .badge-maintenance { background:#ffc107; color:#212529; }
        .badge-unknown { background:#6c757d; color:#fff; }
        .table { width:100%; border-collapse: collapse; }
        .table th, .table td { padding:.6rem; border:1px solid #e9ecef; vertical-align: middle; }
        .table thead { background:#f8f9fa; }
        .btn { cursor:pointer; }
    </style>
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-book-open"></i> Book Management</h1>
            <p>Manage your library's book collection</p>
        </div>

        <!-- Search and Add Book -->
        <div class="search-container" style="margin-bottom:1rem;">
            <input type="text" id="searchBooks" class="search-input" placeholder="Search books by title, author, or ISBN..." style="padding:.5rem; width:70%;">
            <button class="search-btn" onclick="filterBooks(document.getElementById('searchBooks').value)"><i class="fas fa-search"></i></button>
        </div>

        <div style="display:flex; justify-content:space-between; align-items:center; margin: 2rem 0;">
            <h2>All Books</h2>
            <c:if test="${sessionScope.userRole == 'STAFF'}">
                <a href="${pageContext.request.contextPath}/add-book" class="btn">
                    <i class="fas fa-plus"></i> Add New Book
                </a>
            </c:if>
        </div>

        <!-- Books Table -->
        <div class="table-container">
            <table class="table" id="booksTable">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Cover</th>
                        <th>Name</th>
                        <th>Author</th>
                        <th>Price</th>
                        <th>Status</th>
                        <th>Borrowed For Days</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="booksTableBody">
                    <c:choose>
                        <c:when test="${empty books}">
                            <tr>
                                <td colspan="7" style="text-align:center;">No books available</td>
                            </tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach items="${books}" var="book">
                                <!-- Normalize status class and label safely using fn -->
                                <c:set var="statusClass" value="${not empty book.status ? fn:toLowerCase(book.status) : 'unknown'}" />
                                <c:set var="statusLabel" value="${not empty book.status ? fn:toUpperCase(book.status) : 'UNKNOWN'}" />

                                <tr>
                                    <td>${book.id}</td>
                                    <td>
                                        <c:if test="${not empty book.coverUrl}">
                                            <img src="${book.coverUrl}" alt="cover" style="height:50px; width:auto;" />
                                        </c:if>
                                        <c:if test="${empty book.coverUrl}">
                                            <span style="font-size:.75rem;color:#666;">No Image</span>
                                        </c:if>
                                    </td>
                                    <td>${book.name}</td>
                                    <td>${book.author}</td>
                                    <td>${book.price} $</td>
                                    <td><span class="badge badge-${statusClass}">${statusLabel}</span></td>
                                    <td>${book.borrowedForDays}</td>
                                    <td>
                                        <c:if test="${sessionScope.userRole == 'STAFF'}">
                                            <button class="btn" style="padding: 5px 10px; margin-right: 5px;" onclick="editBook('${book.id}')">
                                                <i class="fas fa-edit"></i>
                                            </button>
                                            <button class="btn btn-secondary" style="padding: 5px 10px;" onclick="deleteBook('${book.id}')">
                                                <i class="fas fa-trash"></i>
                                            </button>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Edit Book Modal (Hidden by default) -->
    <div id="editBookModal" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.8); z-index:2000; align-items:center; justify-content:center;">
        <div class="form-container" style="max-width:500px; width:90%; background:#fff; padding:1rem; border-radius:.5rem;">
            <h3><i class="fas fa-edit"></i> Edit Book</h3>
            <form id="editBookForm" enctype="multipart/form-data" method="post" action="${pageContext.request.contextPath}/books/update-with-cover">
                <input type="hidden" id="editBookId" name="id">
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editName">Name</label>
                    <input type="text" id="editName" name="name" class="form-control" required style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editAuthor">Author</label>
                    <input type="text" id="editAuthor" name="author" class="form-control" required style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editPrice">Price</label>
                    <input type="number" id="editPrice" name="price" class="form-control" required min="0" step="0.01" style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editStatus">Status</label>
                    <select id="editStatus" name="status" class="form-control" required style="width:100%; padding:.5rem;">
                        <option value="available">Available</option>
                        <option value="borrowed">Borrowed</option>
                        <option value="maintenance">Under Maintenance</option>
                    </select>
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editBorrowedForDays">Borrowed For Days</label>
                    <input type="number" id="editBorrowedForDays" name="borrowedForDays" class="form-control" min="0" value="0" style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editCover">Cover Image (leave empty to keep current)</label>
                    <input type="file" id="editCover" name="cover" accept="image/*" style="width:100%; padding:.4rem;">
                    <div id="currentCoverWrapper" style="margin-top:.5rem; display:none;">
                        <img id="currentCoverImg" src="" alt="current cover" style="max-height:80px; border:1px solid #ddd; padding:2px; background:#fff;" />
                        <button type="button" class="btn btn-secondary" style="margin-left:.5rem;" onclick="removeCover(this)">Remove Cover</button>
                    </div>
                </div>
                <div style="display:flex; gap:1rem; justify-content:flex-end;">
                    <button type="submit" class="btn">Update Book</button>
                    <button type="button" class="btn btn-secondary" onclick="closeEditModal()">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Keep your client-side JS (unchanged except status parsing remains compatible) -->
    <script>
    (function() {
        // --- State & config ---
        let allBooks = [];

        // Build endpoint using server-side contextPath
        const apiEndpoint = '${pageContext.request.contextPath}/api/books';

        // DOM getters
        const booksTableBody = () => document.getElementById('booksTableBody');

        // --- Helpers ---
        function escapeHtml(value) {
            return String(value)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        function statusBadgeHtml(status) {
            const s = (status || '').toString().toLowerCase();
            return '<span class="badge badge-' + s + '">' + (s ? s.toUpperCase() : 'UNKNOWN') + '</span>';
        }

        // --- Render table ---
        function displayBooks(books) {
            const tbody = booksTableBody();
            tbody.innerHTML = '';
            if (!books || books.length === 0) {
                tbody.innerHTML = '<tr><td colspan="8" style="text-align:center;">No books available</td></tr>';
                return;
            }

            books.forEach(book => {
                const idPresent = book.id !== undefined && book.id !== null;
                const idText = idPresent ? escapeHtml(book.id) : '-';
                
                const tr = document.createElement('tr');

                let actionsHtml = '-';
                if (idPresent) {
                    actionsHtml =
                        '<button class="btn" style="padding:5px 10px; margin-right:5px;" onclick="editBookSafe(' + encodeURIComponent(book.id) + ')">' +
                            '<i class="fas fa-edit"></i>' +
                        '</button>' +
                        '<button class="btn btn-secondary" style="padding:5px 10px;" onclick="deleteBookSafe(' + encodeURIComponent(book.id) + ')">' +
                            '<i class="fas fa-trash"></i>' +
                        '</button>';
                }

                tr.innerHTML =
                    '<td>' + idText + '</td>' +
                    '<td>' + (book.coverUrl ? '<img src="' + escapeHtml(book.coverUrl) + '" style="height:50px;width:auto;" />' : '<span style="font-size:.75rem;color:#666;">No Image</span>') + '</td>' +
                    '<td>' + escapeHtml(book.name || '-') + '</td>' +
                    '<td>' + escapeHtml(book.author || '-') + '</td>' +
                    '<td>' + escapeHtml(book.price || '0') + ' $</td>' +
                    '<td>' + statusBadgeHtml(book.status) + '</td>' +
                    '<td>' + escapeHtml(book.borrowedForDays || '0') + '</td>' +
                    '<td>' + actionsHtml + '</td>';

                tbody.appendChild(tr);
            });
        }

        // --- Filtering ---
        window.filterBooks = function(searchTerm) {
            const term = (searchTerm || '').toLowerCase().trim();
            if (!term) { displayBooks(allBooks); return; }
            const filtered = allBooks.filter(b =>
                (b.name || '').toLowerCase().includes(term) ||
                (b.author || '').toLowerCase().includes(term) ||
                (b.status || '').toLowerCase().includes(term) ||
                String(b.id || '').includes(term)
            );
            displayBooks(filtered);
        };

        // --- Modal & edit logic ---
        function showEditModal() {
            const modal = document.getElementById('editBookModal');
            if (modal) modal.style.display = 'flex';
        }
        
        function closeEditModal() {
            const modal = document.getElementById('editBookModal');
            if (modal) modal.style.display = 'none';
            const form = document.getElementById('editBookForm');
            if (form) form.reset();
        }
        window.closeEditModal = closeEditModal;

        window.editBookSafe = function(bookId) {
            const id = Number(decodeURIComponent(bookId));
            if (!Number.isNaN(id)) editBook(id);
        };
        
        window.deleteBookSafe = function(bookId) {
            const id = Number(decodeURIComponent(bookId));
            if (!Number.isNaN(id)) deleteBook(id);
        };

    function editBook(bookId) {
            const book = allBooks.find(b => Number(b.id) === Number(bookId));
            if (!book) return;
            
            document.getElementById('editBookId').value = book.id;
            document.getElementById('editName').value = book.name || '';
            document.getElementById('editAuthor').value = book.author || '';
            document.getElementById('editPrice').value = book.price || 0;
            
            const statusSelect = document.getElementById('editStatus');
            if (statusSelect) {
                const available = Array.from(statusSelect.options).some(opt => 
                    opt.value.toLowerCase() === (book.status || '').toLowerCase());
                if (available) {
                    for (const opt of statusSelect.options) {
                        if (opt.value.toLowerCase() === (book.status || '').toLowerCase()) {
                            statusSelect.value = opt.value;
                            break;
                        }
                    }
                } else {
                    statusSelect.value = book.status || 'available';
                }
            }
            
            document.getElementById('editBorrowedForDays').value = book.borrowedForDays || 0;
            // cover state
            const coverWrap = document.getElementById('currentCoverWrapper');
            const coverImg = document.getElementById('currentCoverImg');
            if (book.coverUrl) {
                coverImg.src = book.coverUrl;
                coverWrap.style.display = 'flex';
                coverWrap.dataset.bookId = book.id;
            } else {
                coverWrap.style.display = 'none';
                coverImg.src = '';
                delete coverWrap.dataset.bookId;
            }
            showEditModal();
        }

        // --- Update ---
        async function handleEditFormSubmit(e) {
            e.preventDefault();
            const form = e.target;
            const id = document.getElementById('editBookId').value;
            const formData = new FormData(form);
            formData.set('id', id);
            try {
                const res = await fetch(form.action, { method: 'POST', body: formData });
                if (res.redirected) { window.location.href = res.url; return; }
                if (res.ok) {
                    await loadBooks();
                    closeEditModal();
                    alert('Book updated successfully!');
                } else {
                    const txt = await res.text();
                    alert('Error updating book (status ' + res.status + '): ' + txt.substring(0,200));
                }
            } catch(err) {
                alert('Failed to update book (offline/demo).');
            }
        }

        window.removeCover = async function(btn) {
            const wrap = document.getElementById('currentCoverWrapper');
            if (!wrap || !wrap.dataset.bookId) return;
            const id = wrap.dataset.bookId;
            if (!confirm('Remove cover image?')) return;
            try {
                const res = await fetch('${pageContext.request.contextPath}/books/' + encodeURIComponent(id) + '/remove-cover', { method: 'POST' });
                if (res.ok || res.redirected) {
                    wrap.style.display='none';
                    await loadBooks();
                } else {
                    alert('Failed to remove cover');
                }
            } catch(err) { alert('Error removing cover'); }
        }

        // --- Delete ---
        async function deleteBook(bookId) {
            if (!confirm('Are you sure you want to delete this book?')) return;
            try {
                const res = await fetch(apiEndpoint + '/' + encodeURIComponent(bookId), { method: 'DELETE' });
                if (res.ok) {
                    await loadBooks();
                    alert('Book deleted successfully!');
                } else {
                    const text = await res.text();
                    console.error('Delete failed', res.status, text);
                    alert('Error deleting book');
                }
            } catch (err) {
                console.warn('Backend not reachable, applying local delete for demo', err);
                allBooks = allBooks.filter(b => Number(b.id) !== Number(bookId));
                displayBooks(allBooks);
                alert('Book would be deleted when backend is connected');
            }
        }

        // --- Load books ---
        async function loadBooks() {
            try {
                const res = await fetch(apiEndpoint);
                if (res.ok) {
                    let data = await res.json();
                    if (!Array.isArray(data)) data = [data];
                    allBooks = data.map(b => ({
                        id: b.id,
                        name: b.name,
                        author: b.author,
                        price: b.price,
                        status: b.status,
                        borrowedForDays: b.borrowedForDays,
                        coverUrl: b.coverUrl
                    }));
                    displayBooks(allBooks);
                    return;
                }
            } catch (err) {
                console.warn('Failed to fetch /api/books:', err);
            }

            // Extract server-rendered rows as fallback
            const rows = document.querySelectorAll('#booksTableBody tr');
            allBooks = [];
            rows.forEach(row => {
                try {
                    if (row.cells.length >= 6) {
                        const statusElement = row.cells[4].querySelector('.badge');
                        const status = statusElement ? statusElement.textContent.toLowerCase() : 'unknown';
                        const coverCell = row.cells[1];
                        const img = coverCell ? coverCell.querySelector('img') : null;
                        let coverUrl = img ? img.getAttribute('src') : null;
                        allBooks.push({
                            id: row.cells[0].textContent.trim(),
                            coverUrl: coverUrl,
                            name: row.cells[2].textContent.trim(),
                            author: row.cells[3].textContent.trim(),
                            price: row.cells[4].textContent.replace(' $', '').trim(),
                            status: status,
                            borrowedForDays: row.cells[6].textContent.trim()
                        });
                    }
                } catch (e) {
                    console.warn('Error parsing book row:', e);
                }
            });

            if (allBooks.length === 0) {
                allBooks = [
                    {id:1, name:"Introduction to Java Programming", author:"John Smith", price:29.99, status:"available", borrowedForDays:0},
                    {id:2, name:"Database Management Systems", author:"Maria Garcia", price:45.50, status:"borrowed", borrowedForDays:7},
                    {id:3, name:"Clean Code", author:"Robert Martin", price:35.00, status:"available", borrowedForDays:0},
                    {id:4, name:"Data Structures and Algorithms", author:"Michael Johnson", price:39.99, status:"maintenance", borrowedForDays:0}
                ];
            }

            displayBooks(allBooks);
        }

        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            const editForm = document.getElementById('editBookForm');
            if (editForm) editForm.addEventListener('submit', handleEditFormSubmit);

            const editModal = document.getElementById('editBookModal');
            if (editModal) {
                editModal.addEventListener('click', function(e) {
                    if (e.target === this) closeEditModal();
                });
            }

            const searchInput = document.getElementById('searchBooks');
            if (searchInput) {
                searchInput.addEventListener('keyup', function() {
                    filterBooks(this.value);
                });
            }

            loadBooks();
        });
    })();
    </script>
</body>
</html>
