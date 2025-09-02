<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Borrow Book - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-hand-holding"></i> Borrow Book</h1>
            <p>Process a new book borrowing transaction</p>
        </div>

        <div class="card-grid" style="grid-template-columns: 1fr 1fr; gap: 2rem;">
            <!-- User Selection -->
            <div class="card">
                <h3><i class="fas fa-user-search"></i> Select User</h3>
                <div class="search-container">
                    <input type="text" id="userSearch" class="search-input" placeholder="Search users by name or email...">
                    <button class="search-btn" onclick="searchUsers()"><i class="fas fa-search"></i></button>
                </div>
                <div id="userResults" class="table-container" style="max-height: 300px; overflow-y: auto;">
                    <!-- User search results will appear here -->
                </div>
                <div id="selectedUser" class="card" style="display: none; margin-top: 1rem; background: #e8f5e8;">
                    <h4><i class="fas fa-check-circle"></i> Selected User</h4>
                    <div id="selectedUserDetails"></div>
                </div>
            </div>

            <!-- Book Selection -->
            <div class="card">
                <h3><i class="fas fa-book-open"></i> Select Book</h3>
                <div class="search-container">
                    <input type="text" id="bookSearch" class="search-input" placeholder="Search books by title, author, or ISBN...">
                    <button class="search-btn" onclick="searchBooks()"><i class="fas fa-search"></i></button>
                </div>
                <div id="bookResults" class="table-container" style="max-height: 300px; overflow-y: auto;">
                    <!-- Book search results will appear here -->
                </div>
                <div id="selectedBook" class="card" style="display: none; margin-top: 1rem; background: #e8f5e8;">
                    <h4><i class="fas fa-check-circle"></i> Selected Book</h4>
                    <div id="selectedBookDetails"></div>
                </div>
            </div>
        </div>

        <!-- Borrowing Form -->
        <div class="form-container" id="borrowingForm" style="display: none;">
            <h3><i class="fas fa-calendar"></i> Borrowing Details</h3>
            <form id="borrowBookForm">
                <input type="hidden" id="selectedUserId">
                <input type="hidden" id="selectedBookId">
                
                <div class="form-group">
                    <label for="borrowDays"><i class="fas fa-clock"></i> Borrowing Period (Days)</label>
                    <select id="borrowDays" class="form-control" required>
                        <option value="7">1 Week (7 days)</option>
                        <option value="14" selected>2 Weeks (14 days)</option>
                        <option value="21">3 Weeks (21 days)</option>
                        <option value="30">1 Month (30 days)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label><i class="fas fa-info-circle"></i> Borrowing Summary</label>
                    <div class="card" style="background: #f8f9fa; padding: 1rem;">
                        <p><strong>User:</strong> <span id="summaryUser">-</span></p>
                        <p><strong>Book:</strong> <span id="summaryBook">-</span></p>
                        <p><strong>Borrow Date:</strong> <span id="summaryBorrowDate">-</span></p>
                        <p><strong>Due Date:</strong> <span id="summaryDueDate">-</span></p>
                    </div>
                </div>

                <div style="display: flex; gap: 1rem; justify-content: center;">
                    <button type="submit" class="btn">
                        <i class="fas fa-hand-holding"></i> Confirm Borrow
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="resetForm()">
                        <i class="fas fa-undo"></i> Reset
                    </button>
                </div>
            </form>
        </div>

        <div style="text-align: center; margin-top: 2rem;">
            <a href="${pageContext.request.contextPath}/borrowed-books" class="btn btn-secondary">
                <i class="fas fa-arrow-left"></i> Back to Borrowed Books
            </a>
        </div>
    </div>

    <script>
        let allUsers = [];
        let allBooks = [];
        let selectedUserId = null;
        let selectedBookId = null;

        document.addEventListener('DOMContentLoaded', function() {
            console.log('Page loaded, initializing...');
            loadUsers();
            loadBooks();
            
            document.getElementById('borrowDays').addEventListener('change', updateSummary);
        });

        async function loadUsers() {
            try {
                console.log('Loading users...');
                const response = await fetch('${pageContext.request.contextPath}/api/users');
                console.log('Users API response status:', response.status);
                if (response.ok) {
                    allUsers = await response.json();
                    console.log('Users loaded:', allUsers);
                } else {
                    if (response.status === 403) {
                        console.warn('Not authorized to list users (expected for non-staff).');
                        // Leave list empty; page will still allow selecting a book but needs a user ID.
                        showInfo('You are not authorized to list all users.');
                    } else {
                        console.error('Failed to load users. Status: ' + response.status);
                        showError('Failed to load users (status ' + response.status + ').');
                    }
                }
            } catch (error) {
                console.error('Error loading users:', error);
                showError('Error contacting server for users.');
            }
        }

        async function loadBooks() {
            try {
                console.log("Attempting to fetch books from API...");
                const apiUrl = '${pageContext.request.contextPath}/api/books';
                const response = await fetch(apiUrl);
                console.log("Books API status:", response.status);
                if (response.ok) {
                    const books = await response.json();
                    if (books && books.length > 0) {
                        allBooks = books.map(b => ({
                            id: b.id,
                            title: b.name || b.title || 'No Title',
                            author: b.author || 'Unknown Author',
                            status: b.status || 'available'
                        }));
                        const availableBooks = allBooks.filter(b => b.status === 'available');
                        displayBooks(availableBooks);
                    } else {
                        showInfo('No books available to borrow.');
                    }
                } else {
                    if (response.status === 403) {
                        showInfo('You are not authorized to view books list.');
                    } else {
                        showError('Failed to load books (status ' + response.status + ').');
                    }
                }
            } catch (e) {
                console.error('Error loading books', e);
                showError('Error contacting server for books.');
            }
        }

        function showInfo(msg){
            ensureAlertContainer();
            const c = document.getElementById('alertArea');
            c.innerHTML += '<div class="info" style="background:#e7f3fe;border:1px solid #b3d7ff;padding:.6rem .8rem;margin-bottom:.5rem;border-radius:4px;color:#084b8a;">'+msg+'</div>';
        }
        function showError(msg){
            ensureAlertContainer();
            const c = document.getElementById('alertArea');
            c.innerHTML += '<div class="error" style="background:#fdecea;border:1px solid #f5c2c7;padding:.6rem .8rem;margin-bottom:.5rem;border-radius:4px;color:#b02a37;">'+msg+'</div>';
        }
        function ensureAlertContainer(){
            if(!document.getElementById('alertArea')){
                const container = document.querySelector('.container');
                const div = document.createElement('div');
                div.id='alertArea';
                container.insertBefore(div, container.firstChild.nextSibling);
            }
        }

        function searchUsers() {
            const searchTerm = document.getElementById('userSearch').value.toLowerCase();
            const filtered = allUsers.filter(function(user) {
                return user.name.toLowerCase().includes(searchTerm) ||
                       user.email.toLowerCase().includes(searchTerm);
            });
            displayUsers(filtered);
        }

        function displayUsers(users) {
            console.log("Displaying users:", users);
            const resultsDiv = document.getElementById('userResults');
            
            if (users.length === 0) {
                resultsDiv.innerHTML = '<p>No users found</p>';
                return;
            }

            let html = '<table class="table"><thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Action</th></tr></thead><tbody>';
            users.forEach(function(user) {
                html += '<tr>' +
                    '<td>' + user.name + '</td>' +
                    '<td>' + user.email + '</td>' +
                    '<td><span class="badge badge-' + user.role + '">' + user.role + '</span></td>' +
                    '<td><button class="btn" style="padding: 5px 10px;" onclick="selectUser(' + user.id + ')">Select</button></td>' +
                    '</tr>';
            });
            html += '</tbody></table>';
            resultsDiv.innerHTML = html;
        }

        function searchBooks() {
            const searchTerm = document.getElementById('bookSearch').value.toLowerCase();
            const availableBooks = allBooks.filter(function(book) {
                return book.status === 'available';
            });
            const filtered = availableBooks.filter(function(book) {
                return book.title.toLowerCase().includes(searchTerm) ||
                       book.author.toLowerCase().includes(searchTerm);
            });
            displayBooks(filtered);
        }

        function displayBooks(books) {
            console.log("Displaying books:", books);
            const resultsDiv = document.getElementById('bookResults');
            
            if (!books || books.length === 0) {
                resultsDiv.innerHTML = '<p>No available books found</p>';
                return;
            }

            let html = '<table class="table"><thead><tr><th>Title</th><th>Author</th><th>ID</th><th>Action</th></tr></thead><tbody>';
            books.forEach(function(book) {
                html += '<tr>' +
                    '<td>' + book.title + '</td>' +
                    '<td>' + book.author + '</td>' +
                    '<td>' + book.id + '</td>' +
                    '<td><button class="btn" style="padding: 5px 10px;" onclick="selectBook(' + book.id + ')">Select</button></td>' +
                    '</tr>';
            });
            html += '</tbody></table>';
            resultsDiv.innerHTML = html;
        }

        function selectUser(userId) {
            console.log("Selecting user:", userId);
            const user = allUsers.find(function(u) { return u.id === userId; });
            if (user) {
                selectedUserId = userId;
                document.getElementById('selectedUserId').value = userId;
                document.getElementById('selectedUser').style.display = 'block';
                document.getElementById('selectedUserDetails').innerHTML = 
                    '<p><strong>Name:</strong> ' + user.name + '</p>' +
                    '<p><strong>Email:</strong> ' + user.email + '</p>' +
                    '<p><strong>Role:</strong> ' + user.role + '</p>' +
                    '<p><strong>Department:</strong> ' + (user.department || 'N/A') + '</p>';
                updateSummary();
                checkFormReady();
            }
        }

        function selectBook(bookId) {
            console.log("Selecting book:", bookId);
            const book = allBooks.find(function(b) { return b.id === bookId; });
            if (book) {
                selectedBookId = bookId;
                document.getElementById('selectedBookId').value = bookId;
                document.getElementById('selectedBook').style.display = 'block';
                document.getElementById('selectedBookDetails').innerHTML = 
                    '<p><strong>Title:</strong> ' + book.title + '</p>' +
                    '<p><strong>Author:</strong> ' + book.author + '</p>' +
                    '<p><strong>ID:</strong> ' + book.id + '</p>' +
                    '<p><strong>Status:</strong> <span class="badge badge-available">Available</span></p>';
                updateSummary();
                checkFormReady();
            }
        }

        function checkFormReady() {
            if (selectedUserId && selectedBookId) {
                document.getElementById('borrowingForm').style.display = 'block';
            }
        }

        function updateSummary() {
            if (selectedUserId && selectedBookId) {
                const user = allUsers.find(function(u) { return u.id === selectedUserId; });
                const book = allBooks.find(function(b) { return b.id === selectedBookId; });
                const borrowDays = parseInt(document.getElementById('borrowDays').value);
                
                const today = new Date();
                const dueDate = new Date(today);
                dueDate.setDate(today.getDate() + borrowDays);
                
                document.getElementById('summaryUser').textContent = user.name;
                document.getElementById('summaryBook').textContent = book.title;
                document.getElementById('summaryBorrowDate').textContent = today.toLocaleDateString();
                document.getElementById('summaryDueDate').textContent = dueDate.toLocaleDateString();
            }
        }

        function resetForm() {
            selectedUserId = null;
            selectedBookId = null;
            document.getElementById('selectedUser').style.display = 'none';
            document.getElementById('selectedBook').style.display = 'none';
            document.getElementById('borrowingForm').style.display = 'none';
            document.getElementById('userSearch').value = '';
            document.getElementById('bookSearch').value = '';
            document.getElementById('userResults').innerHTML = '';
            document.getElementById('bookResults').innerHTML = '';
        }

        document.getElementById('borrowBookForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            
            const userId = selectedUserId;
            const bookId = selectedBookId;
            const borrowDays = parseInt(document.getElementById('borrowDays').value);

            try {
                const response = await fetch('${pageContext.request.contextPath}/api/borrowed-books/borrow?userId=' + userId + '&bookId=' + bookId + '&borrowDays=' + borrowDays, {
                    method: 'POST'
                });

                if (response.ok) {
                    alert('Book borrowed successfully!');
                    window.location.href = '${pageContext.request.contextPath}/borrowed-books';
                } else {
                    alert('Error borrowing book');
                }
            } catch (error) {
                alert('Book would be borrowed when backend is connected');
                console.log('Borrowing: User ' + userId + ', Book ' + bookId + ', Days ' + borrowDays);
            }
        });

        // Auto-search on input
        document.getElementById('userSearch').addEventListener('input', function() {
            if (this.value.length >= 2) {
                searchUsers();
            }
        });

        document.getElementById('bookSearch').addEventListener('input', function() {
            if (this.value.length >= 2) {
                searchBooks();
            }
        });
    </script>
</body>
</html>