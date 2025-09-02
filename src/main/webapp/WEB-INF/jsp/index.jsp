<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>School Library Management System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .user-info {
            margin-left: auto;
            display: flex;
            align-items: center;
            color: #333; /* Changed from white to dark color */
            padding: 0 1rem;
        }
        
        .user-info .user-name {
            margin-right: 1rem;
            font-weight: 500;
            color: #333; /* Ensure name is visible */
        }
        
        .user-info .user-role {
            background-color: #667eea; /* Changed to match theme color */
            color: white;
            padding: 0.2rem 0.5rem;
            border-radius: 4px;
            font-size: 0.8rem;
            margin-right: 1rem;
        }
        
        .logout-btn {
            background-color: #667eea; /* Changed to theme color */
            color: white !important;
            border: none;
            padding: 0.4rem 0.8rem;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.9rem;
            text-decoration: none;
            transition: background-color 0.3s;
        }
        
        .logout-btn:hover {
            background-color: #5a67d8; /* Darker shade on hover */
            color: white !important;
        }
        
        .nav-links {
            margin-left: 2rem; /* Add space between logo and navigation links */
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <!-- Main Container -->
    <div class="container">
        <!-- Hero Section -->
        <section class="hero fade-in">
            <h1><i class="fas fa-graduation-cap"></i> School Library Management</h1>
            <p>Manage your library efficiently with our modern and intuitive system</p>
            <div style="margin-top: 1rem; font-size: 1.1rem;">
                Welcome, <strong>${sessionScope.userName}</strong>! You are logged in as a <strong>${sessionScope.userRole}</strong>.
            </div>
        </section>

        <!-- Statistics Cards -->
        <div class="stats-grid fade-in">
            <div class="stat-card">
                <div class="stat-number" id="totalBooks">0</div>
                <div class="stat-label">Total Books</div>
            </div>
            <div class="stat-card">
                <div class="stat-number" id="availableBooks">0</div>
                <div class="stat-label">Available Books</div>
            </div>
            <div class="stat-card">
                <div class="stat-number" id="borrowedBooks">0</div>
                <div class="stat-label">Borrowed Books</div>
            </div>
            <div class="stat-card">
                <div class="stat-number" id="totalUsers">0</div>
                <div class="stat-label">Total Users</div>
            </div>
        </div>

        <!-- Feature Cards -->
        <div class="card-grid">
            <div class="card slide-in-left">
                <div class="card-icon">
                    <i class="fas fa-book-open"></i>
                </div>
                <h3>Book Management</h3>
                <p>Add, update, and manage your library's book collection with ease. Track availability and organize by categories.</p>
                <a href="${pageContext.request.contextPath}/books" class="btn">Manage Books</a>
            </div>

            <div class="card slide-in-left">
                <div class="card-icon">
                    <i class="fas fa-users"></i>
                </div>
                <h3>User Management</h3>
                <p>Register students and staff. Manage user profiles and track their borrowing history.</p>
                <a href="${pageContext.request.contextPath}/users" class="btn btn-secondary">Manage Users</a>
            </div>

            <div class="card slide-in-left">
                <div class="card-icon">
                    <i class="fas fa-exchange-alt"></i>
                </div>
                <h3>Borrowing System</h3>
                <p>Handle book checkouts and returns. Track due dates and manage overdue notifications efficiently.</p>
                <a href="${pageContext.request.contextPath}/borrowed-books" class="btn">Borrowing System</a>
            </div>

            <div class="card slide-in-left">
                <div class="card-icon">
                    <i class="fas fa-chart-line"></i>
                </div>
                <h3>Reports & Analytics</h3>
                <p>Generate comprehensive reports on book usage, user activity, and library statistics.</p>
                <a href="${pageContext.request.contextPath}/reports" class="btn btn-secondary">View Reports</a>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="card">
            <h3><i class="fas fa-bolt"></i> Quick Actions</h3>
            <div style="display: flex; gap: 1rem; flex-wrap: wrap; margin-top: 1rem;">
                <a href="${pageContext.request.contextPath}/add-book" class="btn">
                    <i class="fas fa-plus"></i> Add New Book
                </a>
                <a href="${pageContext.request.contextPath}/add-user" class="btn">
                    <i class="fas fa-user-plus"></i> Register User
                </a>
                <a href="${pageContext.request.contextPath}/borrow-book" class="btn">
                    <i class="fas fa-hand-holding"></i> Borrow Book
                </a>
                <!-- Removed obsolete Return Book button -->
            </div>
        </div>
    </div>

    <!-- Footer -->
    <footer class="footer">
        <p>&copy; 2025 School Library Management System. All rights reserved.</p>
    </footer>

    <script>
        // Ensure API calls work even if deployed under a context path
        const APP_CTX = '${pageContext.request.contextPath}';
        // Load statistics on page load
        document.addEventListener('DOMContentLoaded', function() {
            loadStatistics();
        });

        async function loadStatistics() {
            try {
                // Fetch books data (context-aware)
                const booksResponse = await fetch(APP_CTX + '/api/books');
                if (booksResponse.ok) {
                    const books = await booksResponse.json();
                    document.getElementById('totalBooks').textContent = books.length;
                    const availableBooks = books.filter(book => book.status === 'available');
                    document.getElementById('availableBooks').textContent = availableBooks.length;
                }

                // Fetch borrowed books data
                const borrowedResponse = await fetch(APP_CTX + '/api/borrowed-books/active');
                if (borrowedResponse.ok) {
                    const borrowedBooks = await borrowedResponse.json();
                    document.getElementById('borrowedBooks').textContent = borrowedBooks.length;
                }

                // Fetch users data
                const usersResponse = await fetch(APP_CTX + '/api/users');
                if (usersResponse.ok) {
                    const users = await usersResponse.json();
                    document.getElementById('totalUsers').textContent = users.length;
                }
            } catch (error) {
                console.log('Statistics will be loaded when the backend is running');
            }
        }
    </script>
</body>
</html>